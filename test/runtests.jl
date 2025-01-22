using Test

module ModuleTestEx1
using Test
@testset "Testing Ex1" begin
   include("test1.jl")
end;
end;

module ModuleTestEx2
using Test
   @testset "Testing Ex2" begin
   include("test2.jl")
end;
end;
