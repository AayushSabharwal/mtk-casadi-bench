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
