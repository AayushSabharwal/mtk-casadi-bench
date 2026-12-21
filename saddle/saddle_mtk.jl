# The saddle form of saddle/mesh.jl in ModelingToolkit, as mtk/chain_mtk.jl does for the chain:
# mtkcompile, then Rodas5P or FBDF from OrdinaryDiffEq with KLU, or the same system as a DAE
# (MTK's DAEProblem, residual du - f(u)) with DNordsieckBDF and KLU.
#
#     julia --project=saddle -e 'using Pkg; Pkg.instantiate()'
#     julia --project=saddle saddle/saddle_mtk.jl [gridsize] [rodas5p|fbdf|dnordsieck]
#
# MTK generates no Jacobian (jac = false): the solver computes it by sparse finite differences of
# the generated right-hand side, on MTK's sparsity pattern, as the mtk_fbdf_fd variant of the chain
# does. For the DAE the pattern of MTK's DAEProblem covers dF/du only; the diagonal of dF/d(du) is
# added to it, as DNordsieckBDF's matrix is dF/du + gamma dF/d(du). With the generated Jacobian (jac = true) the compile time grows much faster: 52 s against
# 5.6 s for build and first solve at grid size 10, with FBDF. The block LU of common/block_lu.jl
# does not apply: the Jacobian of a 2D mesh is not block tridiagonal.

using ModelingToolkit, SparseArrays, OrdinaryDiffEqRosenbrock, OrdinaryDiffEqBDF, LinearSolve, KLU
using ModelingToolkit: t_nounits as t, D_nounits as D
using ADTypes: AutoSparse, AutoFiniteDiff, KnownJacobianSparsityDetector
using SparseMatrixColorings: GreedyColoringAlgorithm
import FiniteDiff  # the backend of AutoFiniteDiff
include(joinpath(@__DIR__, "mesh.jl"))

"""The saddle as a System: states x, y, z and vx, vy, vz of the free nodes; the fixed nodes are
constants."""
function saddle_system(saddle, m)
    nfree = count(>(0), m.free)
    @variables x(t)[1:nfree] y(t)[1:nfree] z(t)[1:nfree] vx(t)[1:nfree] vy(t)[1:nfree] vz(t)[1:nfree]
    pos(i) = (f = m.free[i]; f == 0 ? Tuple(m.start[i]) : (x[f], y[f], z[f]))
    vel(i) = (f = m.free[i]; f == 0 ? (0.0, 0.0, 0.0) : (vx[f], vy[f], vz[f]))
    # the force on each free node, from the world-frame damping and then the springs
    force = [(-saddle.drag) .* vel(i) for i in eachindex(m.start) if m.free[i] > 0]
    for (s, (a, b)) in enumerate(m.springs)
        delta = pos(b) .- pos(a)
        len = sqrt(sum(abs2, delta))
        unit = delta ./ len
        rate = sum((vel(b) .- vel(a)) .* unit)
        pull = (m.stiffness[s] * (len - m.rest[s]) + m.damping[s] * rate) .* unit
        m.free[a] > 0 && (force[m.free[a]] = force[m.free[a]] .+ pull)
        m.free[b] > 0 && (force[m.free[b]] = force[m.free[b]] .- pull)
    end
    eqs = Equation[]
    for f in 1:nfree
        acc = force[f] ./ saddle.mass
        push!(eqs, D(x[f]) ~ vx[f], D(y[f]) ~ vy[f], D(z[f]) ~ vz[f])
        push!(eqs, D(vx[f]) ~ acc[1], D(vy[f]) ~ acc[2], D(vz[f]) ~ acc[3])
    end
    @named saddle_form = System(eqs, t)
    return saddle_form, (x, y, z, vx, vy, vz)
end

g = isempty(ARGS) ? 4 : parse(Int, ARGS[1])
solver_name = length(ARGS) > 1 ? ARGS[2] : "fbdf"
solver_name in ("rodas5p", "fbdf", "dnordsieck") || error("solver must be rodas5p, fbdf or dnordsieck")

build_seconds = @elapsed begin
    saddle = Saddle()
    m = mesh(g, saddle)
    sys, (x, y, z, vx, vy, vz) = saddle_system(saddle, m)
    sys = mtkcompile(sys)
    u0 = [v[m.free[i]] => (k <= 3 ? m.start[i][k] : 0.0)
          for (k, v) in enumerate((x, y, z, vx, vy, vz)) for i in eachindex(m.start) if m.free[i] > 0]
    if solver_name == "dnordsieck"
        # MTK's DAEProblem computes a consistent du0; its pattern gets the diagonal of dF/d(du)
        prob = DAEProblem(sys, u0, (0.0, DURATION); jac = false, sparse = true)
        rows, cols, _ = findnz(prob.f.jac_prototype)
        n = length(prob.u0)
        pattern = sparse([rows; 1:n], [cols; 1:n], 0.0, n, n)
        prob = remake(prob; f = DAEFunction{true}(prob.f.f; jac_prototype = pattern,
                                                  sys = prob.f.sys, observed = prob.f.observed))
    else
        prob = ODEProblem(sys, u0, (0.0, DURATION); jac = false, tgrad = true, sparse = true)
    end
    # tgrad: the generated time gradient (zero, the system is autonomous), which Rodas5P needs, as it
    # would otherwise take it by ForwardDiff. The Jacobian: sparse finite differences on MTK's
    # pattern (prob.f.jac_prototype, as sparse = true)
    autodiff = AutoSparse(AutoFiniteDiff(); coloring_algorithm = GreedyColoringAlgorithm(),
                          sparsity_detector = KnownJacobianSparsityDetector(prob.f.jac_prototype))
    linsolve = KLUFactorization()
    algorithm = solver_name == "fbdf" ? FBDF(; linsolve, autodiff) :
                solver_name == "dnordsieck" ? DNordsieckBDF(; linsolve, autodiff) :
                Rodas5P(; linsolve, autodiff)
end

first_seconds = @elapsed sol = fly(prob, algorithm)
report_compile(build_seconds, first_seconds)
seconds = minimum(@elapsed(fly(prob, algorithm)) for _ in 1:REPEATS)
final_position(i) = m.free[i] == 0 ? m.start[i] :
    SVector((sol[v][end][m.free[i]] for v in (x, y, z))...)
report(m, "mtk_$solver_name", g, sol, seconds, final_position)
