# The block LU as a linear solver for LinearSolve, in place of KLU, shared by
# casadi_jl/chain_julia_casadi.jl and mtk/chain_mtk.jl. The factorization itself is in
# common/block_factors.jl.

using LinearSolve
import LinearSolve: SciMLBase, LinearVerbosity

include(joinpath(@__DIR__, "block_factors.jl"))

"""Block LU of a matrix that is block tridiagonal with 6 × 6 blocks in the nodes, for LinearSolve.
`nodes[r, j]` is the state index of entry r of node j, in the order of the chain."""
struct BlockLU <: LinearSolve.AbstractFactorization
    nodes::Matrix{Int}
end

mutable struct BlockLUCache
    factors::BlockFactors
    colptr::Vector{Int}
    rowval::Vector{Int}
end

BlockLUCache(A::SparseMatrixCSC, nodes) =
    BlockLUCache(BlockFactors(A, nodes), copy(A.colptr), copy(rowvals(A)))

LinearSolve.init_cacheval(alg::BlockLU, A::SparseMatrixCSC, b, u, Pl, Pr, maxiters::Int, abstol,
                          reltol, verbose::Union{Bool, LinearVerbosity},
                          assumptions::OperatorAssumptions) = BlockLUCache(A, alg.nodes)

function SciMLBase.solve!(cache::LinearSolve.LinearCache, alg::BlockLU; kwargs...)
    plan = cache.cacheval
    if cache.isfresh  # a new matrix: factor it once, then solve with the factors until the next
        A = cache.A
        # Sparse DAE iteration-matrix assembly can drop stored zeros.
        if plan.colptr != A.colptr || plan.rowval != rowvals(A)
            plan = cache.cacheval = BlockLUCache(A, alg.nodes)
        end
        factor!(plan.factors, A)
        cache.isfresh = false
    end
    solve_factored!(cache.u, plan.factors, cache.b)
    return SciMLBase.build_linear_solution(alg, cache.u, nothing, cache)
end
