using MaybeInplace, Test

conditional_copy(y, x) = x

macro forwarded_assignment(y, x)
    return esc(:($y .= $x))
end

@testset "Macro expansion" begin
    x = [1.0, 2.0]
    y = zeros(2)
    @bb begin
        begin
            y = copyto!(
                begin
                    x
                end
            )
        end
    end
    @test y == x
    @test y !== x

    @bb @forwarded_assignment y reverse(x)
    @test y == [2.0, 1.0]

    iip = false
    @bb iip begin
        conditional_copy(y, x)
    end
    @test y === x
    iip = true
    y = zeros(2)
    @test (@bb iip copyto!(y, x)) === y
    @test y == x

    invalid = "cannot be handled. Check the documentation for allowed expressions."
    @test_throws ErrorException("`x` $invalid") macroexpand(@__MODULE__, :(@bb x))
    @test_throws ErrorException("`iip x` $invalid") macroexpand(@__MODULE__, :(@bb iip x))
    empty = :(begin end)
    @test_throws ErrorException("`$empty` $invalid") macroexpand(@__MODULE__, :(@bb $empty))
    @test_throws ErrorException("Expected `a = b × c` got `$(:(y = ×(x)))`") macroexpand(@__MODULE__, :(@bb y = ×(x)))
end
