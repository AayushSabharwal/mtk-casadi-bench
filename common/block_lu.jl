# The block LU, shared by casadi_jl/chain_julia_casadi.jl and mtk/chain_mtk.jl: a linear solver for
# LinearSolve, in place of KLU. Each point's 6 states (position and velocity) form a node, and each
# link only couples neighbouring points, so the solvers' matrix (W = I/(γh) - J for Rodas5P) is
# block tridiagonal with dense 6 × 6 blocks. It is factored by block Gaussian elimination along the
# chain, from the anchor to the tip, without pivoting between nodes, as the PR's driver.c
# (vendor/symawe-casadi) does: the diagonal blocks of these damped mechanical systems dominate.
# Which stored entry of the sparse matrix goes into which block is planned once.

using LinearSolve, SparseArrays, StaticArrays
import LinearSolve: SciMLBase, LinearVerbosity

const Block = SMatrix{6, 6, Float64, 36}
const Node = SVector{6, Float64}

"""Block LU of a matrix that is block tridiagonal with 6 × 6 blocks in the nodes, for LinearSolve.
`nodes[r, j]` is the state index of entry r of node j, in the order of the chain."""
struct BlockLU <: LinearSolve.AbstractFactorization
    nodes::Matrix{Int}
end

"""The plan and the factors: for node j, `D` its diagonal block, `L` and `U` its blocks to the
nodes before and after it; after factoring, `inverse[j]` the inverse of the Schur complement of
node j and `lower[j]` = L_j inverse[j - 1]."""
struct BlockFactors
    nodes::Matrix{Int}          # 6 × n: the state indices of each node
    places::Array{Int, 3}       # 36 × 3 × n: place in nonzeros(A) of each entry of L, D, U (0: not stored)
    inverse::Vector{Block}
    lower::Vector{Block}
    upper::Vector{Block}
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
                        zeros(Node, n))
end

@inline gather(values, places, b, j) =
    Block(ntuple(i -> (p = @inbounds places[i, b, j]; p == 0 ? 0.0 : @inbounds values[p]), Val(36)))

function factor!(F::BlockFactors, A::SparseMatrixCSC)
    values = nonzeros(A)
    n = length(F.inverse)
    F.inverse[1] = inv(gather(values, F.places, 2, 1))
    @inbounds for j in 2:n
        F.upper[j - 1] = gather(values, F.places, 3, j - 1)
        F.lower[j] = gather(values, F.places, 1, j) * F.inverse[j - 1]
        F.inverse[j] = inv(gather(values, F.places, 2, j) - F.lower[j] * F.upper[j - 1])
    end
    return F
end

function solve_factored!(x, F::BlockFactors, b)
    n, nodes = length(F.inverse), F.nodes
    node(v, j) = Node(ntuple(r -> @inbounds(v[nodes[r, j]]), Val(6)))
    @inbounds begin
        F.forward[1] = node(b, 1)
        for j in 2:n
            F.forward[j] = node(b, j) - F.lower[j] * F.forward[j - 1]
        end
        next = F.inverse[n] * F.forward[n]
        for r in 1:6; x[nodes[r, n]] = next[r]; end
        for j in n-1:-1:1
            next = F.inverse[j] * (F.forward[j] - F.upper[j] * next)
            for r in 1:6; x[nodes[r, j]] = next[r]; end
        end
    end
    return x
end

LinearSolve.init_cacheval(alg::BlockLU, A::SparseMatrixCSC, b, u, Pl, Pr, maxiters::Int, abstol,
                          reltol, verbose::Union{Bool, LinearVerbosity},
                          assumptions::OperatorAssumptions) = BlockFactors(A, alg.nodes)

function SciMLBase.solve!(cache::LinearSolve.LinearCache, alg::BlockLU; kwargs...)
    if cache.isfresh  # a new matrix: factor it once, then solve with the factors until the next
        factor!(cache.cacheval, cache.A)
        cache.isfresh = false
    end
    solve_factored!(cache.u, cache.cacheval, cache.b)
    return SciMLBase.build_linear_solution(alg, cache.u, nothing, cache)
end
