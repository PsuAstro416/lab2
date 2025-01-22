using Test
using Pluto
import Pkg

@testset "Testing responces to Exercise 1" begin
   Pluto.activate_notebook_environment("../ex1.jl")
   Pkg.instantiate() 

@testset "Running ex1.jl" begin
   include("../ex1.jl")
end;

@testset "Checking that responses exist" begin
   @test !ismissing(response_1a)
   @test !ismissing(response_1b)
   @test !ismissing(response_1c)
   @test !ismissing(response_1d)
   @test !ismissing(response_1e)
   @test !ismissing(response_1f)
   @test !ismissing(response_1g)

end;

end; # Exercise 1

