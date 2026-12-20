# The saddle form of saddle/mesh.jl with a hand-written kernel, as julia_kernel/chain_julia_kernel.jl
# does for the chain: one spring written as a plain function of a static vector, its Jacobian from
# ForwardDiff, the spring Jacobians added into a sparse pattern planned once, and Rodas5P or FBDF
# from OrdinaryDiffEq with KLU, on the whole matrix or (_schur) on its Schur complement, half its
# size (saddle/schur_klu.jl). The block LU of common/block_lu.jl does not apply: the Jacobian of a
# 2D mesh is not block tridiagonal.
#
#     julia --project=saddle -e 'using Pkg; Pkg.instantiate()'
#     julia --project=saddle saddle/saddle_kernel.jl [gridsize] [rodas5p|fbdf][_schur]

using ForwardDiff, LinearAlgebra, SparseArrays, StaticArrays
using OrdinaryDiffEqRosenbrock, OrdinaryDiffEqBDF, LinearSolve, KLU
include(joinpath(@__DIR__, "mesh.jl"))
include(joinpath(@__DIR__, "schur_klu.jl"))

"""The kernel: the pull of spring s of mesh m on its first node, from pos_a, pos_b, vel_a, vel_b."""
Base.@propagate_inbounds function spring(inputs, m, s)
    pos_a, pos_b, vel_a, vel_b = (inputs[SVector(3k + 1, 3k + 2, 3k + 3)] for k in 0:3)
    delta = pos_b - pos_a
    len = norm(delta)
    unit = delta / len
    extension_rate = dot(vel_b - vel_a, unit)
    tension = m.stiffness[s] * (len - m.rest[s]) + m.damping[s] * extension_rate
    return tension * unit
end

# The state is the positions of the free nodes, three each, then their velocities.
"""What the right-hand side and the Jacobian need, passed to them as the ODE's parameters: the
saddle, the mesh, the place in the Jacobian's pattern of entry (i, j) of side 1 or 2 of spring s
(0 for a fixed node's), the places of the identity block that makes positions move at the
velocities and those of the diagonal of the velocity block, for the world-frame damping."""
struct Model
    saddle::Saddle
    mesh::Mesh
    slots::Array{Int, 4}
    kinematic::Vector{Int}
    diagonal::Vector{Int}
end

"""State indices of node `i`'s three components after `offset`, zeros for a fixed node."""
index(m, i, offset) = m.free[i] == 0 ? SVector(0, 0, 0) : SVector(1, 2, 3) .+ (offset + 3m.free[i] - 3)
Base.@propagate_inbounds function node(x, m, i, offset, fixed)
    m.free[i] == 0 && return fixed
    j = offset + 3m.free[i] - 3
    return SVector(x[j + 1], x[j + 2], x[j + 3])
end
Base.@propagate_inbounds function inputs(x, m, (a, b), nfree)
    zero3 = zero(SVector{3, Float64})
    return [node(x, m, a, 0, m.start[a]); node(x, m, b, 0, m.start[b])
            node(x, m, a, 3nfree, zero3); node(x, m, b, 3nfree, zero3)]
end
columns(m, (a, b), nfree) = [index(m, a, 0); index(m, b, 0); index(m, a, 3nfree); index(m, b, 3nfree)]
rows(m, (a, b), nfree) = ((index(m, a, 3nfree), 1), (index(m, b, 3nfree), -1))

function rate!(rate, x, model, t)
    saddle, m = model.saddle, model.mesh
    nfree = length(x) ÷ 6
    rate[1:3nfree] .= @view x[3nfree+1:6nfree]
    rate[3nfree+1:6nfree] .= (-saddle.drag / saddle.mass) .* @view x[3nfree+1:6nfree]
    @inbounds for (s, ends) in enumerate(m.springs)
        pull = spring(inputs(x, m, ends, nfree), m, s) / saddle.mass
        # add it component by component: indexing with an SVector of indices keeps its bounds
        # checks under @inbounds
        for (i, sign) in zip(ends, (1, -1))
            f = m.free[i]
            f == 0 && continue
            j = 3nfree + 3f - 3
            rate[j + 1] += sign * pull[1]
            rate[j + 2] += sign * pull[2]
            rate[j + 3] += sign * pull[3]
        end
    end
    return nothing
end

function jacobian!(J, x, model, t)
    saddle, m, values = model.saddle, model.mesh, nonzeros(J)
    nfree = length(x) ÷ 6
    fill!(values, 0)
    values[model.kinematic] .= 1
    values[model.diagonal] .= -saddle.drag / saddle.mass
    for (s, ends) in enumerate(m.springs)
        jacobian = ForwardDiff.jacobian(spring_inputs -> spring(spring_inputs, m, s),
                                        @inbounds inputs(x, m, ends, nfree))
        for (side, block) in enumerate((jacobian, -jacobian) ./ saddle.mass)
            @inbounds for j in 1:12, i in 1:3
                slot = model.slots[i, j, side, s]
                slot > 0 && (values[slot] += block[i, j])
            end
        end
    end
    return nothing
end

time_gradient!(dT, x, model, t) = (fill!(dT, 0.0); nothing)  # the system is autonomous

"""The model and the Jacobian's sparse pattern, with its diagonal, so that the solvers'
W = I/(γh) - J shares it."""
function plan(saddle, m)
    nfree = count(>(0), m.free)
    entries = [(s, side, i, j, row, col) for (s, ends) in enumerate(m.springs)
               for (side, (at, _)) in enumerate(rows(m, ends, nfree)) for (i, row) in enumerate(at)
               for (j, col) in enumerate(columns(m, ends, nfree)) if row > 0 && col > 0]
    pattern = sparse([1:6nfree; 1:3nfree; getindex.(entries, 5)],
                     [1:6nfree; 3nfree+1:6nfree; getindex.(entries, 6)], 0.0)
    slot(row, col) = pattern.colptr[col] - 1 + searchsortedfirst(
        view(rowvals(pattern), nzrange(pattern, col)), row)
    slots = zeros(Int, 3, 12, 2, length(m.springs))
    for (s, side, i, j, row, col) in entries
        slots[i, j, side, s] = slot(row, col)
    end
    velocities = 3nfree+1:6nfree
    return Model(saddle, m, slots, slot.(1:3nfree, velocities), slot.(velocities, velocities)), pattern
end

g = isempty(ARGS) ? 4 : parse(Int, ARGS[1])
solver_name = length(ARGS) > 1 ? ARGS[2] : "fbdf"
# rodas5p or fbdf with KLU; rodas5p_schur or fbdf_schur with KLU on the Schur complement of
# saddle/schur_klu.jl
method, linear = split(solver_name * "_klu", "_")[1:2]
linsolve = linear == "klu" ? KLUFactorization() : linear == "schur" ? SchurKLU() :
           error("unknown linear solver $linear")
algorithm = method == "fbdf" ? FBDF(; linsolve) : method == "rodas5p" ? Rodas5P(; linsolve) :
            error("solver must be rodas5p, fbdf, rodas5p_schur or fbdf_schur")

build_seconds = @elapsed begin
    saddle = Saddle()
    m = mesh(g, saddle)
    model, pattern = plan(saddle, m)
    nfree = count(>(0), m.free)
    u0 = zeros(6nfree)
    for i in eachindex(m.start)
        m.free[i] > 0 && (u0[index(m, i, 0)] = m.start[i])
    end
    prob = ODEProblem(ODEFunction(rate!; jac = jacobian!, tgrad = time_gradient!,
                                  jac_prototype = pattern), u0, (0.0, DURATION), model)
end

first_seconds = @elapsed sol = fly(prob, algorithm)
report_compile(build_seconds, first_seconds)
seconds = minimum(@elapsed(fly(prob, algorithm)) for _ in 1:REPEATS)
final_position(i) = m.free[i] == 0 ? m.start[i] : sol.u[end][index(m, i, 0)]
report(m, "kernel_$solver_name", g, sol, seconds, final_position)
