# Tests for the functions in src/Lab2.jl.  Each one uses a small input whose
# correct answer can be worked out by hand, so no downloads are needed.
using DataFrames
using KernelDensity
using Lab2
using Test

@testset "Selecting columns by type" begin
    df = DataFrame(; x=[1.0, missing], name=["a", "b"], n=[1, 2])
    # A column that contains some missing values still counts.
    @test get_cols_containing_real(df) == ["x", "n"]
    @test get_cols_containing_string(df) == ["name"]
end

@testset "Building a TAP query URL" begin
    base = "https://example.org/sync?query="
    @test make_tap_query_url(base, "ps") == base * "select+*+from+ps&format=tsv"
    url = make_tap_query_url(base, "ps"; max_rows=5, where="a=1")
    @test url == base * "select+top+5+*+from+ps+where+a=1&format=tsv"
end

@testset "Finding points outside a density contour" begin
    # Samples cluster at the origin, so a distant point lies outside the contour.
    density = kde(([0.0, 0.1, -0.1, 0.05, -0.05], [0.0, -0.1, 0.1, 0.05, -0.05]))
    mask = calc_mask_points_outside_kde_contour(density, [0.0, 10.0], [0.0, 10.0], 0.1)
    @test mask == [false, true]
end

# A stand-in for a plot: anything that can be shown as SVG will do.
struct FakePlot end
Base.show(io::IO, ::MIME"image/svg+xml", ::FakePlot) = print(io, "<svg ></svg>")

@testset "Adding alt text to a figure" begin
    html = repr(MIME("text/html"), figure_with_alt(FakePlot(), "a \"quoted\" <label>"))
    # Quotes and angle brackets must be escaped, or they would break the HTML.
    @test occursin("aria-label=\"a &quot;quoted&quot; &lt;label&gt;\"", html)
    @test occursin("max-width:100%", html)
end
