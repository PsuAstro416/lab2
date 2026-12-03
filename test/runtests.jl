# Unit tests for the shared module.  Run from lab2/ with
#   julia --project=. -e 'using Pkg; Pkg.test()'
using Test

@testset "Lab2" begin
    include("Lab2.jl")
end
