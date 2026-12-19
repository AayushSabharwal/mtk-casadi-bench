# The block factorization used by common/block_lu.jl (for LinearSolve) and by the julia_kernel_block
# variant (bin/bench.py, which calls it from the Julia kernel's own Rodas5P in place of KLU). Each
# point's 6 states (position and velocity) form a node, and each link only couples neighbouring
# points, so the matrix (W = I/(γh) - J) is block tridiagonal with dense 6 × 6 blocks. It is
# factored by block Gaussian elimination along the chain, from the anchor to the tip, without
# pivoting between nodes, as the PR's driver.c (vendor/symawe-casadi) does: the diagonal blocks of
# these damped mechanical systems dominate. Which stored entry of the sparse matrix goes into which
# block is planned once.

using SparseArrays, StaticArrays

const Block = SMatrix{6, 6, Float64, 36}
const Node = SVector{6, Float64}

"""The plan and the factors: for node j, `D` its diagonal block, `L` and `U` its blocks to the
nodes before and after it; after factoring, `inverse[j]` the inverse of the Schur complement of
node j, `lower[j]` = L_j inverse[j - 1] and `inverse_upper[j]` = inverse[j] U_j, so that each
step of the back substitution has one block product on its critical path, not two."""
struct BlockFactors
    nodes::Matrix{Int}          # 6 × n: the state indices of each node
    places::Array{Int, 3}       # 36 × 3 × n: place in nonzeros(A) of each entry of L, D, U (0: not stored)
    inverse::Vector{Block}
    lower::Vector{Block}
    upper::Vector{Block}
    inverse_upper::Vector{Block}
    forward::Vector{Node}
end

function BlockFactors(A::SparseMatrixCSC, nodes::Matrix{Int})
    n = size(nodes, 2)
    @assert size(nodes, 1) == 6 && sort(vec(nodes)) == 1:size(A, 1)
    function place(row, col)
        range = nzrange(A, col)
        k = searchsortedfirst(view(rowvals(A), range), row)
        return k <= length(range) && rowvals(A)[range[k]] == row ? range[k] : 0
    end
    places = zeros(Int, 36, 3, n)
    for j in 1:n, (b, other) in enumerate((j - 1, j, j + 1))
        1 <= other <= n || continue
        for c in 1:6, r in 1:6
            places[r + 6(c - 1), b, j] = place(nodes[r, j], nodes[c, other])
        end
    end
    # every stored entry must land in a block, or the matrix is not block tridiagonal in the nodes
    @assert count(>(0), places) == nnz(A)
    return BlockFactors(nodes, places, zeros(Block, n), zeros(Block, n), zeros(Block, n),
                        zeros(Block, n), zeros(Node, n))
end

"""Inverse of a node's 6 × 6 block by its 3 × 3 blocks [P Q; R S], without pivoting: P couples
the positions to themselves and is a multiple of the identity in the solvers' matrix (the
positions' rates are the velocities), and the elimination along the chain only changes the
velocity rows, so P stays well conditioned. About 8 times as fast as `inv` of the 6 × 6 block,
which pivots (25 against 200 ns)."""
@inline function inv6(M::Block)
    top, bottom = SVector(1, 2, 3), SVector(4, 5, 6)
    P, Q, R, S = M[top, top], M[top, bottom], M[bottom, top], M[bottom, bottom]
    Pi = inv(P)
    PiQ, RPi = Pi * Q, R * Pi
    Ti = inv(S - R * PiQ)
    upper = -PiQ * Ti
    return vcat(hcat(Pi - upper * RPi, upper), hcat(-Ti * RPi, Ti))
end

@inline gather(values, places, b, j) =
    Block(ntuple(i -> (p = @inbounds places[i, b, j]; p == 0 ? 0.0 : @inbounds values[p]), Val(36)))

function factor!(F::BlockFactors, A::SparseMatrixCSC)
    values = nonzeros(A)
    n = length(F.inverse)
    F.inverse[1] = inv6(gather(values, F.places, 2, 1))
    @inbounds for j in 2:n
        F.upper[j - 1] = gather(values, F.places, 3, j - 1)
        F.lower[j] = gather(values, F.places, 1, j) * F.inverse[j - 1]
        F.inverse[j] = inv6(gather(values, F.places, 2, j) - F.lower[j] * F.upper[j - 1])
        F.inverse_upper[j - 1] = F.inverse[j - 1] * F.upper[j - 1]
    end
    return F
end

"""M v as a sum of M's columns, added in a tree: the solves are bound by the chain of products
along the nodes, and this makes each product 4 operations deep, not 6 (25 % less time per solve)."""
@inline function mul6(M::Block, v::Node)
    column(k) = M[:, k] * v[k]
    return (muladd(M[:, 1], v[1], column(2)) + muladd(M[:, 3], v[3], column(4))) +
           muladd(M[:, 5], v[5], column(6))
end

"""x = A \\ b with the factors of A; `x` may be `b`: all of b is read before x is written."""
function solve_factored!(x, F::BlockFactors, b)
    n, nodes = length(F.inverse), F.nodes
    node(v, j) = Node(ntuple(r -> @inbounds(v[nodes[r, j]]), Val(6)))
    @inbounds begin
        F.forward[1] = node(b, 1)
        for j in 2:n
            F.forward[j] = node(b, j) - mul6(F.lower[j], F.forward[j - 1])
        end
        next = mul6(F.inverse[n], F.forward[n])
        for r in 1:6; x[nodes[r, n]] = next[r]; end
        for j in n-1:-1:1
            next = mul6(F.inverse[j], F.forward[j]) - mul6(F.inverse_upper[j], next)
            for r in 1:6; x[nodes[r, j]] = next[r]; end
        end
    end
    return x
end
