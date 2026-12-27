using MaybeInplace, StaticArrays, SparseArrays, Test
include("shared/basictests_setup.jl")

@testset "matmul" begin
    y = [0.0, 0.0]
    x = [1.0 1.0; 1.0 1.0]
    z = [1.0, 1.0]
    @test matmul!!(y, x, z) == [2.0, 2.0]
    @test y == [2.0, 2.0]

    y = @SVector[0.0, 0.0]
    x = @SMatrix[1.0 1.0; 1.0 1.0]
    z = @SVector[1.0, 1.0]
    @test matmul!!(y, x, z) == @SVector[2.0, 2.0]
    @test y == @SVector[0.0, 0.0]

    x = sprand(100, 100, 0.01)
    z = sprand(100, 100, 0.01)
    y = x * z
    @test matmul!!(y, x, z) == x * z
end

@testset "vec multiplication forms" begin
    A = [1 2; 3 4]
    x = reshape([2, 3], 2, 1)
    y = zeros(Int, 2, 1)
    @bb y = A × vec(x)
    @test y == reshape([8, 18], 2, 1)
    @bb y += A × vec(x)
    @test y == reshape([16, 36], 2, 1)

    z = zeros(Int, 2)
    @bb z = vec(x) × 2
    @test z == [4, 6]
    @bb z += vec(x) × 2
    @test z == [8, 12]

    rejected = :(z = vec(x) × vec(x))
    @test_throws ErrorException("`$rejected` cannot be handled. Check the documentation for allowed expressions.") macroexpand(@__MODULE__, :(@bb $rejected))
end

@testset "__mul! developer interface" begin
    C = zeros(2)
    A = [1.0 2.0; 3.0 4.0]
    B = [1.0, 1.0]
    @test MaybeInplace.__mul!(C, A, B) === C
    @test C == [3.0, 7.0]

    previous_C = copy(C)
    @test MaybeInplace.__mul!(C, A, B, 2.0, 0.5) === C
    @test C == 2 .* (A * B) .+ 0.5 .* previous_C
end
