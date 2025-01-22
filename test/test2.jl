using Test
import Pkg
using Pluto

@testset "Testing solution to Exercise 2" begin
   Pluto.activate_notebook_environment("../ex2.jl")
   Pkg.instantiate() 

@testset "Running ex2.jl" begin
   include("../ex2.jl")
end;

@testset "Checking that responses exist" begin
   @test !ismissing(response_1a)
   @test !ismissing(response_1b)
   @test !any(ismissing.(response_1b))
   @test !ismissing(response_1c)
   @test !ismissing(response_1d)
   @test !ismissing(response_1e)
   @test !any(ismissing.(response_1e))

   @test !ismissing(response_2a)
   @test !ismissing(response_2b)
   @test !ismissing(response_2c)
   @test !ismissing(response_2d)
   @test !ismissing(response_2e)
   @test !ismissing(response_2f)

   @test !ismissing(response_3a)
   #@test !ismissing(response_3b)
   @test !ismissing(response_3c)
   
   @test !ismissing(response_4a)
   @test !ismissing(response_4b)
   @test !ismissing(response_4c)
   @test !ismissing(response_4d)
   @test !ismissing(response_4e)
   @test !ismissing(response_4f)

   @test !ismissing(response_5a)
   @test !ismissing(response_5b)
   @test !ismissing(response_5c)
   #@test !ismissing(response_5d)
   @test !ismissing(response_5e)

   @test !ismissing(response_6a)
   @test !ismissing(response_6b)
   #@test !ismissing(response_6c)
   @test !ismissing(response_6d)

end;

end; # Exercise 2

