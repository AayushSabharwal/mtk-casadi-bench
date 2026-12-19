# A multithreaded version of the block LU of common/block_lu.jl, for LinearSolve: the chain of
# nodes is cut into P segments by P - 1 separator nodes, and the matrix is factored and solved as
# in the SPIKE algorithm. Each segment is block tridiagonal and couples only to the separators at
# its two ends, so the segments are factored and solved at the same time, one per thread; the
# separators then form a small block tridiagonal system of P - 1 nodes (their Schur complement),
# solved serially; and each segment's solution is corrected for its separators' values, again in
# parallel. It does about twice the arithmetic of the serial block LU: each segment also computes
# its two spikes, the columns of its inverse times its couplings to the separators.
#
# Needs Polyester; used by julia_kernel_threaded/chain_julia_kernel_threaded.jl.

using Polyester

include(joinpath(@__DIR__, "block_lu.jl"))

"""The factors of the partitioned block LU. Within segment p (nodes `first[p]:last[p]`) the
fields of `base` hold that segment's block LU as in `BlockFactors`, with `base.upper[last[p]]` its
coupling to its right separator. `spike_left[j]` and `spike_right[j]` are, for node j of a
segment, its rows of the segment's inverse times the segment's coupling to its left and right
separator. `reduced` is the block LU of the separators' Schur complement."""
struct ParallelBlockFactors
    base::BlockFactors
    first::Vector{Int}
    last::Vector{Int}
    separators::Vector{Int}
    spike_left::Vector{Block}
    spike_right::Vector{Block}
    separator_lower::Vector{Block}   # L_s and U_s of each separator s, its couplings to the
    separator_upper::Vector{Block}   # segments' nodes s - 1 and s + 1
    reduced::BlockFactors            # the separators' block tridiagonal system
    reduced_diagonal::Vector{Block}  # its blocks, before it is factored
    reduced_lower::Vector{Block}
    reduced_upper::Vector{Block}
    local_solution::Vector{Node}     # each segment's solution with its separators at zero
    separator_solution::Vector{Node}
end

function ParallelBlockFactors(A::SparseMatrixCSC, nodes::Matrix{Int}, partitions::Int)
    n = size(nodes, 2)
    # each segment needs at least one node; fewer partitions on short chains
    P = clamp(partitions, 1, (n + 1) ÷ 2)
    separators = [round(Int, p * (n + 1) / P) for p in 1:P-1]
    first = [1; separators .+ 1]
    last = [separators .- 1; n]
    @assert all(first .<= last)
    m = P - 1
    reduced = BlockFactors(zeros(Int, 6, 0), zeros(Int, 0, 0, 0), zeros(Block, m), zeros(Block, m),
                           zeros(Block, m), zeros(Block, m), zeros(Node, m))
    return ParallelBlockFactors(BlockFactors(A, nodes), first, last, separators,
                                zeros(Block, n), zeros(Block, n), zeros(Block, m), zeros(Block, m),
                                reduced, zeros(Block, m), zeros(Block, m), zeros(Block, m),
                                zeros(Node, n), zeros(Node, m))
end

"""Block LU of nodes a:b given by their blocks `diagonal(j)`, `lower(j)` (to j - 1) and `upper(j)`
(to j + 1), into the vectors of `F`, as `factor!` does."""
@inline function factor_range!(F::BlockFactors, a, b, diagonal, lower, upper)
    @inbounds begin
        F.inverse[a] = inv6(diagonal(a))
        for j in a+1:b
            F.upper[j - 1] = upper(j - 1)
            F.lower[j] = lower(j) * F.inverse[j - 1]
            F.inverse[j] = inv6(diagonal(j) - F.lower[j] * F.upper[j - 1])
            F.inverse_upper[j - 1] = F.inverse[j - 1] * F.upper[j - 1]
        end
    end
    return F
end

"""x[a:b] = (block LU of nodes a:b) \\ b[a:b], node by node, with `F.forward` as work space."""
@inline function solve_range!(x, F::BlockFactors, a, b, rhs)
    @inbounds begin
        F.forward[a] = rhs(a)
        for j in a+1:b
            F.forward[j] = rhs(j) - mul6(F.lower[j], F.forward[j - 1])
        end
        x[b] = mul6(F.inverse[b], F.forward[b])
        for j in b-1:-1:a
            x[j] = mul6(F.inverse[j], F.forward[j]) - mul6(F.inverse_upper[j], x[j + 1])
        end
    end
    return x
end

function factor_segment!(F::ParallelBlockFactors, values, p)
    G, n = F.base, length(F.base.inverse)
    a, b = F.first[p], F.last[p]
    block(k, j) = gather(values, G.places, k, j)
    factor_range!(G, a, b, j -> block(2, j), j -> block(1, j), j -> block(3, j))
    @inbounds begin
        if a > 1  # the left spike: the segment's inverse times L_a, nonzero in node a only
            Y = F.spike_left
            Y[a] = block(1, a)
            for j in a+1:b
                Y[j] = -G.lower[j] * Y[j - 1]
            end
            Y[b] = G.inverse[b] * Y[b]
            for j in b-1:-1:a
                Y[j] = G.inverse[j] * Y[j] - G.inverse_upper[j] * Y[j + 1]
            end
        end
        if b < n  # the right spike: the segment's inverse times U_b, nonzero in node b only
            Y = F.spike_right
            G.upper[b] = block(3, b)
            Y[b] = G.inverse[b] * G.upper[b]
            for j in b-1:-1:a
                Y[j] = -G.inverse_upper[j] * Y[j + 1]
            end
        end
    end
    return nothing
end

function factor!(F::ParallelBlockFactors, A::SparseMatrixCSC)
    values, G = nonzeros(A), F.base
    P = length(F.first)
    @batch per=core for p in 1:P
        factor_segment!(F, values, p)
    end
    # the separators' Schur complement: S = D_s - L_s Y_R[s - 1] - U_s Y_L[s + 1] on the diagonal,
    # -U_s Y_R[s + 1] and -L_s' Y_L[s' - 1] between neighbouring separators s and s'
    @inbounds for (k, s) in enumerate(F.separators)
        F.separator_lower[k] = gather(values, G.places, 1, s)
        F.separator_upper[k] = gather(values, G.places, 3, s)
        F.reduced_diagonal[k] = gather(values, G.places, 2, s) -
            F.separator_lower[k] * F.spike_right[s - 1] - F.separator_upper[k] * F.spike_left[s + 1]
        if k > 1
            F.reduced_lower[k] = -F.separator_lower[k] * F.spike_left[s - 1]
            F.reduced_upper[k - 1] = -F.separator_upper[k - 1] * F.spike_right[F.separators[k - 1] + 1]
        end
    end
    m = length(F.separators)
    m > 0 && factor_range!(F.reduced, 1, m, k -> F.reduced_diagonal[k], k -> F.reduced_lower[k],
                           k -> F.reduced_upper[k])
    return F
end

@inline read_node(v, nodes, j) = Node(ntuple(r -> @inbounds(v[nodes[r, j]]), Val(6)))

"""Segment p's solution with its separators at zero, into `F.local_solution`."""
function solve_segment!(F::ParallelBlockFactors, b, p)
    nodes = F.base.nodes
    solve_range!(F.local_solution, F.base, F.first[p], F.last[p], j -> read_node(b, nodes, j))
    return nothing
end

"""Segment p's solution, corrected for its separators' values, into x."""
function correct_segment!(x, F::ParallelBlockFactors, p)
    nodes, z, xs, P = F.base.nodes, F.local_solution, F.separator_solution, length(F.first)
    left = p > 1 ? xs[p - 1] : zero(Node)
    right = p < P ? xs[p] : zero(Node)
    @inbounds for j in F.first[p]:F.last[p]
        v = z[j]
        p > 1 && (v -= mul6(F.spike_left[j], left))
        p < P && (v -= mul6(F.spike_right[j], right))
        for r in 1:6; x[nodes[r, j]] = v[r]; end
    end
    return nothing
end

"""The separators' solution from their Schur complement, into `F.separator_solution` and x."""
function solve_separators!(x, F::ParallelBlockFactors, b)
    nodes, z, xs, seps = F.base.nodes, F.local_solution, F.separator_solution, F.separators
    m = length(seps)
    m == 0 && return nothing
    rhs(k) = @inbounds (s = seps[k]; read_node(b, nodes, s) -
        mul6(F.separator_lower[k], z[s - 1]) - mul6(F.separator_upper[k], z[s + 1]))
    solve_range!(xs, F.reduced, 1, m, rhs)
    @inbounds for k in 1:m, r in 1:6
        x[nodes[r, seps[k]]] = xs[k][r]
    end
    return nothing
end

"""x = A \\ b with the factors of A; `x` may be `b`: each entry of b is read before x is written
(a segment's in step 1, a separator's in step 2)."""
function solve_factored!(x, F::ParallelBlockFactors, b)
    P = length(F.first)
    @batch per=core for p in 1:P  # 1. each segment on its own, with its separators at zero
        solve_segment!(F, b, p)
    end
    solve_separators!(x, F, b)    # 2. the separators, from their Schur complement
    @batch per=core for p in 1:P  # 3. each segment corrected for its separators' values
        correct_segment!(x, F, p)
    end
    return x
end

"""The partitioned block LU as a linear solver for LinearSolve: `nodes` as for `BlockLU`, and the
number of segments (by default one per thread)."""
struct ParallelBlockLU <: LinearSolve.AbstractFactorization
    nodes::Matrix{Int}
    partitions::Int
end
ParallelBlockLU(nodes) = ParallelBlockLU(nodes, Threads.nthreads())

LinearSolve.init_cacheval(alg::ParallelBlockLU, A::SparseMatrixCSC, b, u, Pl, Pr, maxiters::Int,
                          abstol, reltol, verbose::Union{Bool, LinearVerbosity},
                          assumptions::OperatorAssumptions) =
    ParallelBlockFactors(A, alg.nodes, alg.partitions)

function SciMLBase.solve!(cache::LinearSolve.LinearCache, alg::ParallelBlockLU; kwargs...)
    if cache.isfresh
        factor!(cache.cacheval, cache.A)
        cache.isfresh = false
    end
    solve_factored!(cache.u, cache.cacheval, cache.b)
    return SciMLBase.build_linear_solution(alg, cache.u, nothing, cache)
end
