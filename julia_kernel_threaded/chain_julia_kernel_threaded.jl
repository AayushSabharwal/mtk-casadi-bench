# julia_kernel/chain_julia_kernel.jl with a multithreaded right-hand side and block LU (see
# "Multithreading" in the README). With THREADED_RHS=1 the right-hand side runs as two Polyester
# @batch loops: the first writes each link's pull into a buffer, the second sets each point's rates
# from its own two links, so no two threads write the same entry. MINBATCH (default 32) is the
# fewest links or points per task. The solvers with _pblock use the multithreaded block LU of
# common/parallel_block_lu.jl, one segment of the chain per thread, in place of the serial one.
# The Jacobian and the integrator's own vector operations stay serial.
# After the flight it also times one call of the right-hand side.
#
# Its own environment, because adding Polyester to julia_kernel/ would move SciMLBase,
# NonlinearSolve and a few other packages to newer versions.
#
#     julia --project=julia_kernel_threaded -e 'using Pkg; Pkg.instantiate()'
#     THREADED_RHS=1 julia -t 4 --project=julia_kernel_threaded \
#         julia_kernel_threaded/chain_julia_kernel_threaded.jl [masses] [rodas5p|fbdf][_block|_pblock]

using ForwardDiff, LinearAlgebra, SparseArrays, StaticArrays
using OrdinaryDiffEqRosenbrock, OrdinaryDiffEqBDF, LinearSolve, KLU
using Polyester
include(joinpath(@__DIR__, "..", "common", "parallel_block_lu.jl"))  # with block_lu.jl

const DURATION, REPEATS = 5.0, 20
const TOLERANCE = parse(Float64, get(ENV, "TOL", "1e-6"))

"""The chain: `n` links of rest length [m], stiffness [N/m] and damping [Ns/m] between point
masses [kg]."""
Base.@kwdef struct Chain
    n::Int = 20
    rest::Float64 = 1.0
    stiffness::Float64 = 1e4
    damping::Float64 = 50.0
    mass::Float64 = 0.1
    gravity::SVector{3, Float64} = SA[0.0, 0.0, -9.81]
end

"""The kernel: the pull of one link on its first point, from pos_a, pos_b, vel_a, vel_b."""
function link(inputs, chain)
    pos_a, pos_b, vel_a, vel_b = (inputs[SVector(3k + 1, 3k + 2, 3k + 3)] for k in 0:3)
    delta = pos_b - pos_a
    len = norm(delta)
    unit = delta / len
    extension_rate = dot(vel_b - vel_a, unit)
    tension = chain.stiffness * (len - chain.rest) + chain.damping * extension_rate
    return tension * unit
end

# Link k joins point k - 1 to point k; point 0 is the anchor. The state is the positions of points
# 1..n, three each, then their velocities.
"""State indices of point `i`'s three components after `offset`, zeros for the anchor."""
index(i, offset) = i == 0 ? SVector(0, 0, 0) : SVector(1, 2, 3) .+ (offset + 3i - 3)
Base.@propagate_inbounds point(x, i, offset) = i == 0 ? zero(SVector{3, Float64}) :
    (j = offset + 3i - 3; SVector(x[j + 1], x[j + 2], x[j + 3]))
Base.@propagate_inbounds inputs(x, k, n) =
    [point(x, k - 1, 0); point(x, k, 0); point(x, k - 1, 3n); point(x, k, 3n)]
columns(k, n) = [index(k - 1, 0); index(k, 0); index(k - 1, 3n); index(k, 3n)]
rows(k, n) = ((index(k - 1, 3n), 1), (index(k, 3n), -1))

"""What the right-hand side and the Jacobian need, passed to them as the ODE's parameters: the
chain, the place in the Jacobian's pattern of entry (i, j) of side 1 or 2 of link k (0 for the
anchor's), and the places of the identity block that makes positions move at the velocities."""
struct Model
    chain::Chain
    slots::Array{Int, 4}
    kinematic::Vector{Int}
    pulls::Vector{SVector{3, Float64}}  # per-link pull / mass, for the threaded right-hand side
end

const THREADED = get(ENV, "THREADED_RHS", "0") == "1"
const MINBATCH = parse(Int, get(ENV, "MINBATCH", "32"))

function rate!(rate, x, model, t)
    THREADED && return rate_threaded!(rate, x, model)
    chain = model.chain
    n = chain.n
    rate[1:3n] .= @view x[3n+1:6n]
    foreach(i -> rate[index(i, 3n)] = chain.gravity, 1:n)
    @inbounds for k in 1:n
        pull = link(inputs(x, k, n), chain) / chain.mass
        for (at, sign) in rows(k, n)
            at[1] > 0 && (rate[at] += sign * pull)
        end
    end
    return nothing
end

# Two passes, no write races: the links' pulls into a buffer, then each point's rates from its own
# two links (point i: gravity - pull_i + pull_{i+1}).
function rate_threaded!(rate, x, model)
    chain, pulls = model.chain, model.pulls
    n, inv_mass, g = chain.n, 1 / model.chain.mass, model.chain.gravity
    @batch minbatch=MINBATCH for k in 1:n
        @inbounds pulls[k] = link(inputs(x, k, n), chain) * inv_mass
    end
    @batch minbatch=MINBATCH for i in 1:n
        @inbounds begin
            acc = g - pulls[i] + (i < n ? pulls[i + 1] : zero(SVector{3, Float64}))
            j = 3i - 3
            for c in 1:3
                rate[j + c] = x[3n + j + c]
                rate[3n + j + c] = acc[c]
            end
        end
    end
    return nothing
end

function jacobian!(J, x, model, t)
    chain, values = model.chain, nonzeros(J)
    fill!(values, 0)
    values[model.kinematic] .= 1
    for k in 1:chain.n
        jacobian = ForwardDiff.jacobian(link_inputs -> link(link_inputs, chain),
                                        @inbounds inputs(x, k, chain.n))
        for (side, block) in enumerate((jacobian, -jacobian) ./ chain.mass)
            @inbounds for j in 1:12, i in 1:3
                slot = model.slots[i, j, side, k]
                slot > 0 && (values[slot] += block[i, j])
            end
        end
    end
    return nothing
end

time_gradient!(dT, x, model, t) = (fill!(dT, 0.0); nothing)  # the system is autonomous

"""The model and the Jacobian's sparse pattern, with its diagonal, so that the solvers'
W = I/(γh) - J shares it; planned as in chain.jl's `Solver`."""
function plan(chain)
    n = chain.n
    entries = [(k, side, i, j, row, col) for k in 1:n
               for (side, (at, _)) in enumerate(rows(k, n)) for (i, row) in enumerate(at)
               for (j, col) in enumerate(columns(k, n)) if row > 0 && col > 0]
    pattern = sparse([1:6n; 1:3n; getindex.(entries, 5)],
                     [1:6n; 3n+1:6n; getindex.(entries, 6)], 0.0)
    slot(row, col) = pattern.colptr[col] - 1 + searchsortedfirst(
        view(rowvals(pattern), nzrange(pattern, col)), row)
    slots = zeros(Int, 3, 12, 2, n)
    for (k, side, i, j, row, col) in entries
        slots[i, j, side, k] = slot(row, col)
    end
    return Model(chain, slots, slot.(1:3n, 3n+1:6n), zeros(SVector{3, Float64}, n)), pattern
end

n = isempty(ARGS) ? 20 : parse(Int, ARGS[1])
solver_name = length(ARGS) > 1 ? ARGS[2] : "fbdf_block"
# rodas5p or fbdf with KLU; rodas5p_block or fbdf_block with the block LU
method, linear = split(solver_name * "_klu", "_")[1:2]
# the nodes of the block LU: point j's position (3j-2:3j) and velocity (3n+3j-2:3n+3j)
nodes = [r <= 3 ? 3j - 3 + r : 3n + 3j - 6 + r for r in 1:6, j in 1:n]
linsolve = linear == "klu" ? KLUFactorization() : linear == "block" ? BlockLU(nodes) :
           linear == "pblock" ? ParallelBlockLU(nodes) : error("unknown linear solver $linear")
algorithm = method == "fbdf" ? FBDF(; linsolve) : method == "rodas5p" ? Rodas5P(; linsolve) :
            error("solver must be rodas5p or fbdf, alone or with _block or _pblock")

build_seconds = @elapsed begin
    chain = Chain(; n)
    model, pattern = plan(chain)
    u0 = zeros(6n)
    u0[1:3:3n] .= chain.rest .* (1:n)
    prob = ODEProblem(ODEFunction(rate!; jac = jacobian!, tgrad = time_gradient!,
                                  jac_prototype = pattern), u0, (0.0, DURATION), model)
end

# Workaround for https://github.com/SciML/LinearSolve.jl/issues/1596, as in
# casadi_jl/chain_julia_casadi.jl: LinearSolve's default NonstructuralZeros.Auto drops the stored
# zeros of W and redoes the KLU symbolic analysis each time one of them turns nonzero. It is
# switched off on the solver's linear cache after `init`. Set LINSOLVE_REDUCTION=auto to keep
# LinearSolve's default.
const REDUCTION_OFF = get(ENV, "LINSOLVE_REDUCTION", "off") == "off"

function fly()
    integrator = init(prob, algorithm; abstol = TOLERANCE, reltol = TOLERANCE, dt = 1e-4,
                      save_everystep = false)
    cache = integrator.cache
    reduction = (hasproperty(cache, :linsolve) ? cache.linsolve :
                 cache.nlsolver.cache.linsolve).sparse_reduction
    if REDUCTION_OFF && reduction !== nothing  # the block LU has no reduction
        reduction.pending = false
        reduction.active = false
    end
    return solve!(integrator)
end
first_seconds = @elapsed sol = fly()
steps, rejected = sol.stats.naccept, sol.stats.nreject
tip = sol.u[end][3n-2:3n]
seconds = minimum(@elapsed(fly()) for _ in 1:REPEATS)

println("$n masses ($solver_name): $steps steps, $rejected rejected")
println("tip at t = 5 s: ", round.(tip; digits = 9))
println("build ", round(build_seconds; digits = 2), " s, first solve ", round(first_seconds; digits = 2), " s")
println(round(1e6seconds / steps; digits = 1), " us per step")
# one call of the right-hand side, at the final state
let r = similar(u0), x = sol.u[end]
    rhs = minimum(@elapsed(for _ in 1:100; rate!(r, x, model, 0.0); end) for _ in 1:50) / 100
    println("rhs ", round(1e6rhs; digits = 2), " us")
end
