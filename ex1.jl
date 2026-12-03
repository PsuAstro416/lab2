### A Pluto.jl notebook ###
# v1.1.0

#> [frontmatter]
#> language = "en"
#> title = "Astro 416 Lab 2, Exercise 1: Exploratory Data Analysis with Gaia"
#> author = "Eric Ford"

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound variables a default value (instead of an error).
macro bind(def, element)
    #! format: off
    return quote
        local iv = try Base.loaded_modules[Base.PkgId(Base.UUID("6e696c72-6542-2067-7265-42206c756150"), "AbstractPlutoDingetjes")].Bonds.initial_value catch; b -> missing; end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
    #! format: on
end

# ╔═╡ c7361c25-5fd3-4cef-ba8f-497d98bcfd1f
# hideall
begin
	import Pkg
	Pkg.activate(@__DIR__)
	Pkg.instantiate()
	using Lab2
	using CSV, DataFrames
	#using VOTables # If want to parse query outputs stored as VOTable
	using PlutoUI, PlutoTeachingTools
	
	using Plots, LaTeXStrings
	default(markersize=1, markerstrokewidth=0, size=(800,600))
end

# ╔═╡ aa38ba15-78cc-4978-b256-70fa6b35115f
md"""
**Astro 416 Week 2, Exercise 1:**

# Exploratory Data Analysis
## Gaia Color-Magnitude Diagram
"""

# ╔═╡ 051ed584-8424-4963-8de7-dc9f25cdea61
TableOfContents()

# ╔═╡ 65f1bee4-ef56-11f1-aa2d-99c939a43649
html"<style>
pluto-tree p-k { color: var(--pluto-output-color) !important; }
.markdown .admonition.tip .admonition-title { background: #2e6b30; color: white; }
.plutoui-toc .toc-row > a { display: block; min-height: 24px; line-height: 24px; }
bond { opacity: 1 !important; }
</style>"

# ╔═╡ 39800c06-8d76-4a7d-a0cf-cc3e2bfc941f
md"""
## Step 1: Ingest data
Before we can explore data, we need to:
1. identify a data source, 
1. construct a *query*, a command that specifies what data we want to access,
1. download the results of that query, 
1. store the data locally, and
1. read the data into memory.  

For this lab exercise, I've selected the [Gaia DR3 archive](https://gea.esac.esa.int/archive/).
They provide extensive [documentation](https://www.cosmos.esa.int/web/gaia/data-release-3) about the data release including the meaning of each entry.
We'll discuss querying databases later in the class.  
For now, I submitted a query and saved the results into a file in this repository, so that you can jump right in without being distracted by the implementation details.  
"""

# ╔═╡ 5146b801-cfcb-4b46-bb7c-2bb4b3c951f0
md"""
First, we'll load the results of my query into RAM (the computer's active memory).  Julia has a fast and flexible [`CSV` reader](https://github.com/JuliaData/CSV.jl).  
And we'll specify that the data is to be stored in a [`DataFrame`](https://dataframes.juliadata.org/stable/#What-is-DataFrames.jl?).  
Pluto will display some of the resulting `DataFrame`, so we make sure it's what we expect.
"""

# ╔═╡ 6f36e135-f3b2-4088-8b68-7c6e353bfff5
md"""
## Step 2: Validate & clean the data
Before we start trying to analyze the data, we need to make sure that the file wasn't corrupted, that there wasn't a problem reading in the data, and that there isn't low-quality data that would invalidate our analysis.  
One of the most basic checks we can do is to look at some summary statistics for each column.  
The `describe` function automates this for us.
"""

# ╔═╡ 5da86323-177e-4aed-9409-c925aac901bc
md"""
The first column (labeled `variable`) in the table above is the column name and the later columns contain summary statistics for that column's data.  
By default, `describe` computes the mean, minimum, median, maximum, and the number of missing entries.  It also reports the [type](https://benlauwens.github.io/ThinkJulia.jl/latest/book.html#_values_and_types) of variables stored in that column.  
"""

# ╔═╡ f9aad218-c0d9-4635-8ad1-12e2ef5eabf8
md"""
**Q1a:**  Inspect the results of `describe` above.  Identify at least one column that you have some concerns about.  Explain why you are suspicious of some of the values.  Enter your response by replacing the missing variable below with a string.
"""

# ╔═╡ ad9cbacf-6144-4e73-a267-7a1a217326d8
# ╠═╡ placeholder = "response_1a = missing"
# ╠═╡ solution = false
response_1a = missing

# ╔═╡ e3641071-6249-4f8c-921a-daf0eaf1512f
md"""
One classical way to visualize photometric measurements of stars is a color-magnitude (or Hertzsprung–Russell) diagram.
Let's try to compute $M_G$, the absolute magnitude in Gaia's g band, based on the apparent magnitude ($g$, stored in `phot_g_mean_mag`) and `parallax` ($\varpi$).  Since $\varpi$ is stored in milliarcseconds, we'll use the equation 
$M_G = g + 5 + 5 \times \log_{10}(\varpi/1000)$.
"""

# ╔═╡ faef6d1f-f3cf-4f93-a7fd-fb414819b03a
md"""
**Q1b:**  What do you think will happen?
"""

# ╔═╡ aeb7a3d4-6320-4b13-ba38-6461b862045b
# ╠═╡ placeholder = "response_1b = missing"
# ╠═╡ solution = false
response_1b = missing

# ╔═╡ 1897f023-518d-428f-bf50-4006b63a0d33
tip(md"""
Often in labs, you'll be asked to *predict* what you expect will happen.  
In these cases, the thought counts more than getting it "right".
Usually, a later portion of the lab will include a calculation or plot that will provide additional information or can test your prediction. 
Then, you'll be asked to reassess your prediction.
At that point, you may realize your original prediction was wrong.  
That's ok!  
In that case, please explain your new understanding and how that compares to your original prediction. 
But please don't go back and change your original prediction.  
I want to understand better how you're thinking through these issues.
You'll get full credit if you make a plausible but incorrect prediction and later correct yourself.  """)


# ╔═╡ cd2236cf-ed47-4d62-b773-fdbc5f29f769
md"""
**Q1c:**  Read the warning message above.  Explain what property of the data set is causing the problem.
"""

# ╔═╡ 015d51e9-5304-487d-8e18-b6f8dfbc68e1
# ╠═╡ placeholder = "response_1c = missing"
# ╠═╡ solution = false
response_1c = missing

# ╔═╡ 0226458f-c8c6-422e-a7bd-070970f3bcb7
md"""
Let's pick a subset of the dataset which won't have such problems.  
"""

# ╔═╡ b9d0abc9-df79-490f-ba96-da14905f7aee
md"""
The code above creates an [*anonymous function*](https://docs.julialang.org/en/v1/manual/functions/#man-anonymous-functions) that returns true if neither `parallax` nor `parallax_over_error` is missing and if `parallax` is positive.  
`filter` applies that function to each row of `df_0` and returns a new `DataFrame` with only the rows we want and stores that in `df_1`.
"""

# ╔═╡ 54a9f381-9a00-4aea-9bb0-b87f23e798fd
protip(md"""
The syntax isn't important for now, but you might be curious about the following.
- The `filter` function returns a `DataFrame` with only rows which satisfy some criterion.  Its first argument is a function that returns true or false for each row.
- The function `ismissing(x)` function tests if the value of `x` is `missing`.  
- The `!` operator should be read as a logical "NOT".
- The `&&` operator should be read as a logical "AND".
- The syntax `x->x+1` creates a function that takes a single argument `x` and returns `x` plus 1.  
- The final `;` tells Julia to suppress the output, so we don't clutter up the notebook.""", "Curious about the syntax above?")

# ╔═╡ 5a8aea3a-8f3a-4a06-84db-ef06db55772d
md"""
Inspect the properties of the new dataframe and check if the previous concerns have been addressed.
"""

# ╔═╡ 4310291c-c723-4631-b198-06f12729a7af
md"""
## Step 3: Visualize data
"""

# ╔═╡ b8772e4a-317a-416c-aae8-d6f91d7b6bdd
md"""
Next, we can make plots inspecting the distribution for each of the key variables. 
"""

# ╔═╡ 7dc83ec0-9fbf-4b2e-8e9e-7c15c21c8e16
md"""
Since we've already filtered the data to select for stars with high quality measurements, we don't see any more surprises in the above distributions.
"""

# ╔═╡ 32a02ab9-9e62-45e3-a1a6-aa65a7c09c6b
md"""
## Step 4:  Identify potential relationships in data

Often, there are interesting relationships between the different columns of data.
In a statistics class, you would learn about statistics (e.g., correlation coefficient) that can be computed from the data and tests to evaluate their significance.  
For now, we'll just perform a visual inspection.
"""

# ╔═╡ fdb576bd-6713-4474-add4-ea9abe1cc177
md"""
Sometimes plotting everything versus everything turns up something interesting.  
However, often it's more enlightening if we can bring our astrophysical intuition to help design a plot.  
Therefore, next we'll make a color-magnitude diagram from the filtered data in `df_1`, plotting $M_G$.  Before proceeding, pause and think about what you expect to see.
"""

# ╔═╡ 67d8b20d-7d1f-416f-bcc6-568f89c8de12
md"""
**Q1d**:  How does this compare to what you would have expected (or a prototypical color magnitude diagram for a stellar population in a textbook)?  
What might be causing the difference?  
How could we further filter the data to address this issue?
"""

# ╔═╡ 4dfcdc81-71d5-44fa-a813-c128946a006b
# ╠═╡ placeholder = "response_1d = missing"
# ╠═╡ solution = false
response_1d = missing

# ╔═╡ 56b19f1c-c143-4f5c-a054-b38b55dc6352
md"""
Store your response in `response_1d` before continuing with this exercise.
"""

# ╔═╡ 772ebb3b-7020-4d41-9b4d-c7f153bf6a20
if !ismissing(response_1d)
md"""
One complication in interpreting the data above is that some measurements have large uncertainties.  Below we'll plot the log of the signal-to-noise ratio for the parallax as a function of the measured parallax.
"""
end

# ╔═╡ d91e025a-3a46-4ec2-b20f-65548f586f79
if !ismissing(response_1d)
md"""
Because many targets have a signal-to-noise ratio (SNR) of ⪅1, there are many low-quality measurements.  Further complicating things, the targets with small measured values of the parallax are more likely to have a low SNR.  

Next, we'll select only rows that have a high signal-to-noise ratio for the parallax, and each of the three apparent magnitudes ($g$, $b_p$ and $r_p$).  I've chosen thresholds based on recommendation from a [paper](https://doi.org/10.1051/0004-6361/201832843) that accompanied the Gaia DR2 data release.
"""
end

# ╔═╡ ddd26b53-31f0-4ada-b62c-c8d26be823ea
md"""
**Q1e**:  How does the updated color magnitude diagram compare to what you would have expected?  
What astrophysical features can you recognize in this version of the figure?
"""

# ╔═╡ f7ff532b-7fc7-452d-8c8d-5b9b6891a247
# ╠═╡ placeholder = "response_1e = missing"
# ╠═╡ solution = false
response_1e = missing

# ╔═╡ f2ed8e0e-9a7b-48ea-9074-d7187c99645b
md"""
**Q1f:**  There are some points in the bottom left and upper right of the figure.  Do you expect that those are outliers due to poor measurements or real astrophysical objects?
"""

# ╔═╡ 6b751c77-2f68-43e0-8de5-c941d1cf2c4c
# ╠═╡ placeholder = "response_1f = missing"
# ╠═╡ solution = false
response_1f = missing

# ╔═╡ b7ba730a-83c3-4565-bad0-fd4bdb476753
md"""
**Q1g:** Imagine that we wanted to fit a model to predict the luminosity of a star on the main sequence for a given color.  What do you expect would happen if we fit the model to all of the data points in the figure above?   What would you need to do in order for our best-fit values to provide good predictions?
"""

# ╔═╡ c363efce-f576-43e5-b8b2-56dd9db9b2e4
# ╠═╡ placeholder = "response_1g = missing"
# ╠═╡ solution = false
response_1g = missing

# ╔═╡ f8227b3b-6bab-4524-b597-37e0452e76d0
# hideall
md"""
## Setup & Helper Code
"""

# ╔═╡ dce46acd-5c65-4d34-b163-93eb19f5fc69
WidthOverDocs()

# ╔═╡ c177e59d-2e3c-42d0-9fdb-00db5a0c3554
md"""
### Load packages to be used for main analysis and visualization.
"""

# ╔═╡ 8999db70-ef3f-11f1-a9b4-ef9ce14949eb
md"""
Both notebooks in this lab activate the environment in this directory, which is also a small unregistered Julia package, `Lab2` (see `Project.toml` and `src/Lab2.jl`).
`using Lab2` loads the functions the notebooks share, and Julia precompiles them once.
Because the notebook calls `Pkg.activate`, Pluto's built-in package manager is turned off: add packages to `Project.toml`.
"""

# ╔═╡ f227a2fa-7446-4d88-8046-32dc1fff1762
md"""
### Read Gaia DR3 data from files in the `data` directory.
"""

# ╔═╡ c2b7668e-bd57-4863-bf58-a9108d44458a
begin
    gaia1_filename = "data/gaia1.csv"
    gaia2_filename = "data/gaia2.csv"
    if split(pwd(),'/')[end] == "test"
       gaia1_filename = "../" * gaia1_filename
       gaia2_filename = "../" * gaia2_filename
    end
end;

# ╔═╡ 8139b75e-eaa0-48fc-875c-e7eccc3acb50
df_0 = CSV.read(gaia1_filename,DataFrame)

# ╔═╡ 0563e562-fa5e-4fd4-8de5-ad535d1d2519
md"""
In the two outputs above, you can see that there are $(nrow(df_0)) rows and $(ncol(df_0)) columns of data in our table.  We can also call the functions `nrow` and `ncol` to report these for the dataframe `df_0`.
"""

# ╔═╡ bcc17ac8-b565-4a91-9680-dee275bfc03b
(;nrow=nrow(df_0), ncol=ncol(df_0))

# ╔═╡ 5ad8a38f-0e1b-4fcc-a28b-cd2712dfd113
describe(df_0, :mean, :min, :median, :max, :nmissing)

# ╔═╡ d0303b08-a84a-4b29-9f98-d403a5801d74
begin
	df_1 = filter( r->  !ismissing(r.parallax) && 
						!ismissing(r.parallax_over_error) && 
						r.parallax>0, 	df_0)
	df_1.abs_g_mag = df_1.phot_g_mean_mag .+ 5 .+ 5 .* log10.(df_1.parallax./1000)
end;

# ╔═╡ 2b31c19e-533f-4e15-92e7-be6a7997c94d
describe(df_1, :mean, :min, :median, :max, :nmissing)

# ╔═╡ bd9d4594-8188-448c-8c06-ff5bc39c300a
# ╠═╡ name = "fig_mag_parallax_histograms"
let
	bands = [("b", df_1.phot_bp_mean_mag), ("g", df_1.phot_g_mean_mag), ("r", df_1.phot_rp_mean_mag)]
	panels = map(bands) do (band, mag)
		histogram(mag; bins=7.5:0.5:23.5, xlims=(7.5, 23.5), ylims=(0, 1250), label=:none,
			title="$band band", xlabel="Apparent magnitude", ylabel="Number of targets")
	end
	plt_ϖ = histogram(log10.(df_1.parallax); label=:none, xlims=(-2.5, 1.5),
		title="Parallax", xlabel=L"\log_{10} \varpi", ylabel="Number of targets")
	alt = "Four histograms of Gaia stars, stacked vertically. The first three show apparent magnitude in the b, g and r bands on the same axes, from 7.5 to 23.5, with number of targets from 0 to 1250. In each, counts rise steadily to a peak of about 1100 to 1200 and then fall off sharply. The peak is near magnitude 20.7 for b, 19.7 for g and 18.7 for r. The fourth shows the base-10 logarithm of parallax, from -2.5 to 1.5: it is roughly bell-shaped with a longer tail toward small values and a peak of about 800 targets near -0.3."
	figure_with_alt(plot(panels..., plt_ϖ; layout=(4, 1), size=(800, 1000)), alt)
end

# ╔═╡ 44c84ed2-a123-4d11-a72a-bd368dc6714a
# ╠═╡ name = "fig_pairwise_scatter"
let
	plt1 = scatter(df_1.phot_g_mean_mag, df_1.parallax, label=:none, xlabel=L"g", ylabel=L"\varpi\; (\mathrm{mas})")
	plt2 = scatter(df_1.phot_bp_mean_mag, df_1.phot_g_mean_mag, label=:none, xlabel=L"b", ylabel=L"g")
	plt4 = scatter(df_1.phot_bp_mean_mag, df_1.phot_rp_mean_mag, label=:none, xlabel=L"b", ylabel=L"r")
	plt3 = scatter(df_1.phot_g_mean_mag, df_1.phot_rp_mean_mag, label=:none, xlabel=L"g", ylabel=L"r")
	plt = plot(plt1,plt2,plt3,plt4,layout=(2,2))
	figure_with_alt(plt, "Four scatter plots in a 2 by 2 grid, each with thousands of small points. Top left: parallax against g magnitude. Most points lie below a parallax of 5 at all magnitudes, with a few scattered up to 15 and one outlier near 50. Top right, bottom left, bottom right: g against b, r against g, and r against b magnitudes, from about 8 to 21. Each forms a narrow, nearly straight diagonal band. The band is widest for r against b at faint magnitudes.")
end

# ╔═╡ f9f016b6-ec32-468c-a797-849da8f086da
# ╠═╡ name = "fig_cmd_all_stars"
let
	plt = scatter(df_1.bp_rp, df_1.abs_g_mag, label=:none)
	title!(plt,"Color-Magnitude Diagram from Gaia DR3")
	xlabel!(plt, L"G_{BP} - G_{RP}")
	ylabel!(plt, L"M_{G}")
	yflip!(plt,true)
	figure_with_alt(plt, "Scatter plot titled 'Color-Magnitude Diagram from Gaia DR3' with thousands of points. Horizontal axis: BP minus RP color, from about -0.3 to 4. Vertical axis: absolute G magnitude from about -12 at the top to 16 at the bottom, so brighter stars are higher. Most points follow a broad diagonal band from the upper left (color 0.7, magnitude 4) to the lower right (color 3, magnitude 11.5). The band is wide, and many points scatter well above it, with a few up to magnitude -10.")
end

# ╔═╡ 35aad592-a0f8-47a7-828e-75daaa5ea5b9
# ╠═╡ name = "fig_parallax_snr"
if !ismissing(response_1d)
let
	plt1 = scatter( log10.(df_1.parallax), log10.(df_1.parallax_over_error), label=:none, xlabel=L"\log_{10} \varpi", ylabel=L"\log_{10} \left(\frac{\varpi}{\sigma_{\varpi}}\right)")
	figure_with_alt(plt1, "Scatter plot with thousands of points of the base-10 logarithm of parallax signal-to-noise (vertical, -3.7 to 3.3) against the base-10 logarithm of parallax (horizontal, -4 to 1.7). The points form a cloud rising from lower left to upper right: stars with small parallaxes have low signal-to-noise. The densest region is near a horizontal value of -0.3 and a vertical value of 0.5.")
end
end

# ╔═╡ 4327bd3a-0723-4911-b7b7-fd8d5d2c509b
df_2 = filter(r->(r.parallax_over_error>10) && (r.phot_g_mean_flux_over_error>50) && (r.phot_rp_mean_flux_over_error>20) && (r.phot_bp_mean_flux_over_error>20) ,df_1);

# ╔═╡ 5bcd3d77-d97c-4ed8-ac4b-64ade5da32d9
# ╠═╡ name = "fig_cmd_snr_cuts"
if !ismissing(response_1d)
let
	plt = scatter(df_2.bp_rp, df_2.abs_g_mag, label=:none, markersize=2)
	title!(plt,"Color-Magnitude Diagram from Gaia DR3")
	xlabel!(plt, L"G_{BP} - G_{RP}")
	ylabel!(plt, L"M_{G}")
	yflip!(plt,true)
	figure_with_alt(plt, "Scatter plot titled 'Color-Magnitude Diagram from Gaia DR3' for stars that pass the signal-to-noise cuts, about a thousand points. Horizontal axis: BP minus RP color, 0.2 to 3.3. Vertical axis: absolute G magnitude, with brighter stars at the top. The points form a narrow diagonal band from the upper left (color 0.7, magnitude 3.5) to the lower right (color 3, magnitude 11.5). A smaller group of points sits above the band at magnitudes 0 to 2 and colors 1 to 2.5, and a few isolated points lie elsewhere, for example near color 0.2 and magnitude 13.")
end
end

# ╔═╡ 35bf441c-4c4e-425d-8f93-ad38a0933e45
begin
	df_3 = CSV.read(gaia2_filename,DataFrame)
	df_3.abs_g_mag = df_3.phot_g_mean_mag .+ 5 .+ 5 .* log10.(df_3.parallax./1000)
end;

# ╔═╡ d60a83fd-c5bf-4ea2-ba50-a1441f763992
md"""
Our filters have resulted in rejecting most of the original datapoints. Even though we started with $(nrow(df_0)) targets, now we're only plotting data for $(nrow(df_2)) targets.  I've run a second query of the Gaia archive that returned $(nrow(df_3)) entries, making sure that they all satisfy the above criteria.  Here's the resulting color magnitude diagram.
"""

# ╔═╡ 9d50d934-abc7-4463-bb58-ae4edbf546c5
# ╠═╡ name = "fig_cmd_second_query"
if !ismissing(response_1d)
let
	plt = scatter(df_3.bp_rp, df_3.abs_g_mag, label=:none)
	title!(plt,"Color-Magnitude Diagram from Gaia DR3")
	xlabel!(plt, L"G_{BP} - G_{RP}")
	ylabel!(plt, L"M_{G}")
	yflip!(plt,true)
	figure_with_alt(plt, "Scatter plot titled 'Color-Magnitude Diagram from Gaia DR3' for the second query, several thousand points. Horizontal axis: BP minus RP color, -0.5 to 5. Vertical axis: absolute G magnitude, brighter stars at the top. Points form a diagonal band from the upper left (color 0.8, magnitude 3.5) to the lower right (color 2.8, magnitude 10.5), densest at the upper left. A diffuse group of points lies above and right of the band at magnitudes -2 to 3 and colors 1 to 3.5.")
end
end

# ╔═╡ 402cb3ea-c48d-11f1-b489-9336efe1fce2
# ╠═╡ name = "helper-labeled-checkbox"
begin
	# PlutoUI's CheckBox has no label option, so a screen reader announces it as
	# an unnamed checkbox. The <label for=...> names it and makes the text
	# clickable. The <input> must come first (not be wrapped by the label), since
	# @bind reads the value of the first element.
	# color:inherit keeps Pluto's gray label color from failing contrast.
	struct LabeledCheckBox
		label::String
	end
	function Base.show(io::IO, ::MIME"text/html", box::LabeledCheckBox)
		id = string("labeled-checkbox-", rand(UInt32))
		print(io, "<input type=\"checkbox\" id=\"", id, "\">")
		print(io, "<label for=\"", id, "\" style=\"color:inherit\"> ", box.label, "</label>")
	end
	Base.get(::LabeledCheckBox) = false
end

# ╔═╡ 6453a9d9-5f89-48a6-a0ff-c28b174a687f
md"""
Once you've made your prediction, click the following checkbox:

$(@bind ready_to_try_abs_g LabeledCheckBox("I have made my prediction."))
"""

# ╔═╡ 43988dc4-d52d-47b5-8a2b-9f9680975c4d
if ready_to_try_abs_g
	try
		abs_g_mag = df_0.phot_g_mean_mag .+ 5 .+5 .* log10.(df_0.parallax./1000)
	catch e
		warning_box(e.msg)
	end
end

# ╔═╡ Cell order:
# ╟─aa38ba15-78cc-4978-b256-70fa6b35115f
# ╟─051ed584-8424-4963-8de7-dc9f25cdea61
# ╟─65f1bee4-ef56-11f1-aa2d-99c939a43649
# ╟─39800c06-8d76-4a7d-a0cf-cc3e2bfc941f
# ╟─5146b801-cfcb-4b46-bb7c-2bb4b3c951f0
# ╠═8139b75e-eaa0-48fc-875c-e7eccc3acb50
# ╟─0563e562-fa5e-4fd4-8de5-ad535d1d2519
# ╠═bcc17ac8-b565-4a91-9680-dee275bfc03b
# ╟─6f36e135-f3b2-4088-8b68-7c6e353bfff5
# ╠═5ad8a38f-0e1b-4fcc-a28b-cd2712dfd113
# ╟─5da86323-177e-4aed-9409-c925aac901bc
# ╟─f9aad218-c0d9-4635-8ad1-12e2ef5eabf8
# ╠═ad9cbacf-6144-4e73-a267-7a1a217326d8
# ╟─e3641071-6249-4f8c-921a-daf0eaf1512f
# ╟─faef6d1f-f3cf-4f93-a7fd-fb414819b03a
# ╠═aeb7a3d4-6320-4b13-ba38-6461b862045b
# ╟─1897f023-518d-428f-bf50-4006b63a0d33
# ╟─6453a9d9-5f89-48a6-a0ff-c28b174a687f
# ╠═43988dc4-d52d-47b5-8a2b-9f9680975c4d
# ╟─cd2236cf-ed47-4d62-b773-fdbc5f29f769
# ╠═015d51e9-5304-487d-8e18-b6f8dfbc68e1
# ╟─0226458f-c8c6-422e-a7bd-070970f3bcb7
# ╠═d0303b08-a84a-4b29-9f98-d403a5801d74
# ╟─b9d0abc9-df79-490f-ba96-da14905f7aee
# ╟─54a9f381-9a00-4aea-9bb0-b87f23e798fd
# ╟─5a8aea3a-8f3a-4a06-84db-ef06db55772d
# ╠═2b31c19e-533f-4e15-92e7-be6a7997c94d
# ╟─4310291c-c723-4631-b198-06f12729a7af
# ╟─b8772e4a-317a-416c-aae8-d6f91d7b6bdd
# ╟─bd9d4594-8188-448c-8c06-ff5bc39c300a
# ╟─7dc83ec0-9fbf-4b2e-8e9e-7c15c21c8e16
# ╟─32a02ab9-9e62-45e3-a1a6-aa65a7c09c6b
# ╟─44c84ed2-a123-4d11-a72a-bd368dc6714a
# ╟─fdb576bd-6713-4474-add4-ea9abe1cc177
# ╟─f9f016b6-ec32-468c-a797-849da8f086da
# ╟─67d8b20d-7d1f-416f-bcc6-568f89c8de12
# ╠═4dfcdc81-71d5-44fa-a813-c128946a006b
# ╟─56b19f1c-c143-4f5c-a054-b38b55dc6352
# ╟─772ebb3b-7020-4d41-9b4d-c7f153bf6a20
# ╟─35aad592-a0f8-47a7-828e-75daaa5ea5b9
# ╟─d91e025a-3a46-4ec2-b20f-65548f586f79
# ╟─4327bd3a-0723-4911-b7b7-fd8d5d2c509b
# ╟─5bcd3d77-d97c-4ed8-ac4b-64ade5da32d9
# ╟─d60a83fd-c5bf-4ea2-ba50-a1441f763992
# ╠═35bf441c-4c4e-425d-8f93-ad38a0933e45
# ╟─9d50d934-abc7-4463-bb58-ae4edbf546c5
# ╟─ddd26b53-31f0-4ada-b62c-c8d26be823ea
# ╠═f7ff532b-7fc7-452d-8c8d-5b9b6891a247
# ╟─f2ed8e0e-9a7b-48ea-9074-d7187c99645b
# ╠═6b751c77-2f68-43e0-8de5-c941d1cf2c4c
# ╟─b7ba730a-83c3-4565-bad0-fd4bdb476753
# ╠═c363efce-f576-43e5-b8b2-56dd9db9b2e4
# ╟─f8227b3b-6bab-4524-b597-37e0452e76d0
# ╟─dce46acd-5c65-4d34-b163-93eb19f5fc69
# ╟─c177e59d-2e3c-42d0-9fdb-00db5a0c3554
# ╟─8999db70-ef3f-11f1-a9b4-ef9ce14949eb
# ╠═c7361c25-5fd3-4cef-ba8f-497d98bcfd1f
# ╟─f227a2fa-7446-4d88-8046-32dc1fff1762
# ╠═c2b7668e-bd57-4863-bf58-a9108d44458a
# ╟─402cb3ea-c48d-11f1-b489-9336efe1fce2
