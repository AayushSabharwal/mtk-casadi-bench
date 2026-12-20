using Test, FiniteDiff, Random
include("chain_mtk_array.jl")

@testset "Array chain residual and Newton matrix" begin
    rng = MersenneTwister(29)
    for n in (1, 2, 4, 20)
        prob, _ = chain_array_problem(n)
        slices, _ = chain_array_problem(n; kernel = false)
        u = prob.u0 + rand(rng, 6n) / 5
        du = prob.du0 + rand(rng, 6n)
        F, Fslices = zeros(6n), zeros(6n)
        prob.f(F, prob.du0, prob.u0, prob.p, 0.0)
        @test iszero(F)
        prob.f(F, du, u, prob.p, 0.0)
        slices.f(Fslices, du, u, slices.p, 0.0)
        @test F ≈ Fslices rtol = 1.0e-12 atol = 1.0e-10
        J, Ju, Jdu = (copy(prob.f.jac_prototype) for _ in 1:3)
        gamma = 0.123
        prob.f.jac(J, du, u, prob.p, gamma, 0.0)
        prob.f.jac_u(Ju, du, u, prob.p, 0.0)
        prob.f.jac_du(Jdu, du, u, prob.p, 0.0)
        @test J ≈ Ju + gamma * Jdu
        reference = FiniteDiff.finite_difference_jacobian(u, Val(:central)) do w
            # Differentiate the original symbolic equations along the BDF Newton direction.
            slices.f(Fslices, du + gamma * (w - u), w, slices.p, 0.0)
            return copy(Fslices)
        end
        @test isapprox(J, reference; rtol = 1.0e-8)
        @test length(equations(prob.f.sys)) == 2
    end
end

@testset "Block LU handles changing Newton matrix sparsity" begin
    prob, nodes = chain_array_problem(4; kernel = true)
    W = copy(prob.f.jac_prototype)
    prob.f.jac(W, prob.du0, prob.u0, prob.p, 1.0e4, 0.0)
    rhs = collect(1.0:length(prob.u0))
    cache = init(LinearProblem(W, rhs), BlockLU(nodes))
    for matrix in (W, dropzeros(W), W)
        cache.A = matrix
        solution = solve!(cache)
        @test matrix * solution.u ≈ rhs
    end

    # A full DAE flight also exercises the layout change in the integrator itself.
    block = fly(prob, DNordsieckBDF(linsolve = BlockLU(nodes)))
    klu = fly(prob, DNordsieckBDF(linsolve = KLUFactorization()))
    @test SciMLBase.successful_retcode(block)
    @test SciMLBase.successful_retcode(klu)
    @test block.u[end] ≈ klu.u[end] rtol = 1.0e-5
end
