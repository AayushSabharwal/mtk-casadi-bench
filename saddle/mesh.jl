# The saddle form of SymbolicAWEModels.jl (examples/saddle_form.jl with
# data/saddle_form/saddle_gridsize<g>.yaml), generated for any grid size: a diamond mesh of point
# masses and springs whose boundary is held on a saddle, relaxed to equilibrium by flying it from a
# flat start. Shared by saddle/saddle_kernel.jl and saddle/saddle_mtk.jl.
#
# The mesh has g × g corner nodes on a square of side L and a centre node in each of the
# (g - 1) × (g - 1) cells; each centre is joined to the four corners of its cell by a spring, and
# the corners are not joined to each other. The corners on the boundary are fixed on the
# hyperbolic paraboloid z = L/2 (u + v - 2uv), with u = x/L and v = y/L; all other nodes are free
# and start at z = L/4. The nodes are numbered as in the YAML file: row by row in y, a row of
# corners followed by the row of centres above it. For g = 4 this is saddle_gridsize4.yaml: 25
# nodes, 13 free, 36 springs.
#
# The parameters are those of saddle_form.jl: no gravity and no wind, 1 kg per node, springs of
# rest length 0.01 m with unit stiffness 24 N and unit damping 1 Ns (so 2400 N/m and 100 Ns/m, the
# unit values divided by the rest length), the same in compression (compression_frac = 1), and a
# world-frame damping of 1 Ns/m on every free node. The mass of the springs is left out.

using StaticArrays

const DURATION, REPEATS = 5.0, 20
const TOLERANCE = parse(Float64, get(ENV, "TOL", "1e-6"))

"""The physical parameters: side [m], node mass [kg], spring rest length [m], stiffness [N/m] and
damping [Ns/m], and the world-frame damping [Ns/m] of the free nodes."""
Base.@kwdef struct Saddle
    side::Float64 = 10.0
    mass::Float64 = 1.0
    rest::Float64 = 0.01
    stiffness::Float64 = 24.0 / 0.01
    damping::Float64 = 1.0 / 0.01
    drag::Float64 = 1.0
end

"""The mesh: the start position of every node, the index of each node among the free nodes (0 for
a fixed node) and the springs as pairs of nodes."""
struct Mesh
    start::Vector{SVector{3, Float64}}
    free::Vector{Int}
    springs::Vector{Tuple{Int, Int}}
end

function mesh(g, saddle = Saddle())
    L, h = saddle.side, saddle.side / (g - 1)
    boundary_z(x, y) = (u = x / L; v = y / L; L / 2 * (u + v - 2u * v))
    start, fixed = SVector{3, Float64}[], Bool[]
    corner, centre = zeros(Int, g, g), zeros(Int, g - 1, g - 1)
    for j in 1:g
        for i in 1:g
            x, y = (i - 1) * h, (j - 1) * h
            on_boundary = i in (1, g) || j in (1, g)
            push!(start, SA[x, y, on_boundary ? boundary_z(x, y) : L / 4])
            push!(fixed, on_boundary)
            corner[i, j] = length(start)
        end
        j < g || break
        for i in 1:g-1
            push!(start, SA[(i - 0.5) * h, (j - 0.5) * h, L / 4])
            push!(fixed, false)
            centre[i, j] = length(start)
        end
    end
    springs = [(centre[i, j], corner[i + di, j + dj]) for j in 1:g-1 for i in 1:g-1
               for (di, dj) in ((0, 0), (1, 0), (0, 1), (1, 1))]
    free = zeros(Int, length(start))
    free[.!fixed] .= 1:count(.!fixed)
    return Mesh(start, free, springs)
end

"""The first free node (the centre of the first cell), to compare the final states. The node in
the middle of the square would not do: the saddle is symmetric about it and it does not move."""
probe(m::Mesh) = findfirst(>(0), m.free)

"""How far the free nodes moved from their start: the largest and the mean distance [m]."""
function displacement(m::Mesh, final_position)
    moved = [hypot((final_position(i) - m.start[i])...) for i in eachindex(m.start) if m.free[i] > 0]
    return maximum(moved), sum(moved) / length(moved)
end

"""Print the build and first solve times, and flush them, as soon as they are known, so that
bin/bench.py can stop a run whose build and first solve take too long."""
function report_compile(build_seconds, first_seconds)
    println("build ", round(build_seconds; digits = 2), " s, first solve ",
            round(first_seconds; digits = 2), " s")
    flush(stdout)
end

function report(m::Mesh, name, g, sol, seconds, final_position)
    steps, rejected = sol.stats.naccept, sol.stats.nreject
    largest, mean = displacement(m, final_position)
    nfree = count(>(0), m.free)
    println("grid $g: $(length(m.start)) nodes, $nfree free ($(6nfree) states), ",
            "$(length(m.springs)) springs ($name): $steps steps, $rejected rejected")
    println("node $(probe(m)) at t = 5 s: ", round.(final_position(probe(m)); digits = 9))
    println("displacement: max ", round(largest; digits = 4), " m, mean ", round(mean; digits = 4), " m")
    println(round(1e6seconds / steps; digits = 1), " us per step")
end

# Workaround for https://github.com/SciML/LinearSolve.jl/issues/1596, as in mtk/chain_mtk.jl:
# LinearSolve's default NonstructuralZeros.Auto drops the stored zeros of W and redoes the KLU
# symbolic analysis each time one of them turns nonzero. It is switched off on the solver's linear
# cache after `init`. Set LINSOLVE_REDUCTION=auto to keep LinearSolve's default.
const REDUCTION_OFF = get(ENV, "LINSOLVE_REDUCTION", "off") == "off"

function fly(prob, algorithm)
    integrator = init(prob, algorithm; abstol = TOLERANCE, reltol = TOLERANCE, dt = 1e-4,
                      save_everystep = false)
    cache = integrator.cache
    reduction = (hasproperty(cache, :linsolve) ? cache.linsolve :
                 cache.nlsolver.cache.linsolve).sparse_reduction
    if REDUCTION_OFF && reduction !== nothing
        reduction.pending = false
        reduction.active = false
    end
    return solve!(integrator)
end
