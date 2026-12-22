# Times the saddle form of SymbolicAWEModels.jl (its examples/saddle_form.jl) without GLMakie, for
# the comparison with saddle/saddle_from_yaml.jl in docs/saddle-yaml-vs-sam/. For each grid size g:
# the first build (SymbolicAWEModel and init!, which compiles the model or loads it from the model
# cache in the data directory) and the first flight of n_steps calls of next_step!, then the best
# of five builds and of five flights, each flight with a freshly built model.
#
# Runs in the project of SymbolicAWEModels.jl, whose examples/saddle_form.jl gives `load_saddle`
# and `PRESTRETCH`; the data directory holds system.yaml, settings.yaml and saddle_gridsize<g>.yaml:
#
#     julia +1.13 --project=<SymbolicAWEModels.jl> saddle/sam_saddle_bench.jl <data directory> 3 4 5

t_start = time()
using LinearAlgebra, YAML
using KiteUtils: init!, next_step!, structural_geometry_file, set_data_path, get_data_path
using SymbolicAWEModels
import SymbolicAWEModels: Point
println("using: ", round(time() - t_start; digits = 1), " s")

# PRESTRETCH and load_saddle from the example, which opens a GLMakie window at top level
let file = joinpath(pkgdir(SymbolicAWEModels), "examples", "saddle_form.jl")
    for ex in Meta.parseall(read(file, String)).args
        ex isa Expr || continue
        # a function with a docstring is a call of @doc
        ex.head == :macrocall && (ex = ex.args[end])
        ex isa Expr || continue
        if (ex.head == :const && ex.args[1].args[1] == :PRESTRETCH) ||
           (ex.head == :function && ex.args[1].args[1] == :load_saddle)
            Core.eval(Main, ex)
        end
    end
    isdefined(Main, :load_saddle) || error("$file has no load_saddle")
end

"""The model of `yaml_file`, built and initialised as by run_saddle of the example, its points and
its number of steps."""
function build(yaml_file)
    set = Settings("system.yaml")
    params = YAML.load_file(yaml_file)["params"]
    set.v_wind = Float64(params["v_wind"])
    set.g_earth = Float64(params["g_earth"])
    set.l_tether = Float64(params["l_tether"])
    points, segments, _ = load_saddle(yaml_file, set)
    sys = system_definition("saddle_form", set; points, segments)
    sam = SymbolicAWEModel(set, sys)
    init!(sam; remake = false, prn = false)
    return sam, points, Int(params["n_steps"])
end

function fly!(sam, n)
    for _ in 1:n
        next_step!(sam)
    end
end

function main(dir, grids)
    set_data_path(dir)
    for g in grids
        file = joinpath(dir, "saddle_gridsize$g.yaml")
        local sam, n
        first_build = @elapsed ((sam, _, n) = build(file))
        first_flight = @elapsed fly!(sam, n)
        probe = run_value(sam, :points, 5, :pos_w)
        stats = sam.integrator.stats
        best_build, best_flight = Inf, Inf
        for _ in 1:5
            seconds = @elapsed (model = first(build(file)))
            best_build = min(best_build, seconds)
            best_flight = min(best_flight, @elapsed fly!(model, n))
        end
        println("g = $g: first build $(round(first_build; digits = 2)) s, ",
                "first flight $(round(first_flight; digits = 3)) s, ",
                "build (best of 5) $(round(best_build; digits = 3)) s, ",
                "flight (best of 5) $(round(1e3best_flight; digits = 3)) ms, ",
                "$(stats.naccept) steps, $(stats.nreject) rejected, ",
                "node 5 at the end $(round.(probe; digits = 6))")
    end
end

main(ARGS[1], parse.(Int, ARGS[2:end]))
println("total: ", round(time() - t_start; digits = 1), " s")
