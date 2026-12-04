### A Pluto.jl notebook ###
# v1.1.0

#> [frontmatter]
#> title = "Astro 416 Lab 2, Exercise 2: Exploratory Data Analysis with the NASA Exoplanet Archive"
#> language = "en"
#> author = "Eric Ford"

using Markdown
using InteractiveUtils

# ╔═╡ 934edba8-f75e-11ec-3a51-c9cea77ac88e
#hideall 
begin
	import Pkg
	Pkg.activate(@__DIR__)
	Pkg.instantiate()
	using Lab2
	using Downloads
	using CSV, DataFrames
	using Plots, Plots.PlotMeasures, LaTeXStrings, StatsPlots 
	using PlutoUI, PlutoTeachingTools, PlutoTest, HypertextLiteral
	using StatsBase, Statistics, KernelDensity
end

# ╔═╡ be1b6155-27ae-4d76-8be4-f24f7acb4c6c
md"""
**Astro 416 Week 2, Exercise 2:**

# Exploratory Data Analysis
"""

# ╔═╡ 18c61599-5661-42b4-91e3-57e3e138c344
TableOfContents()

# ╔═╡ 2ace4a7a-ef5a-11f1-8c59-274a25398449
html"<style>
pluto-tree p-k { color: var(--pluto-output-color) !important; }
.markdown .admonition.tip .admonition-title { background: #2e6b30; color: white; }
.plutoui-toc .toc-row > a { display: block; min-height: 24px; line-height: 24px; }
bond { opacity: 1 !important; }
.pluto-test.pass { color: rgba(0, 0, 0, 0.65) !important; }
table.pluto-table td pre, pluto-output[mime='text/plain'] pre { white-space: pre-wrap !important; overflow-wrap: anywhere; }
pluto-output[mime='text/plain'] > div { min-width: 0; max-width: 100%; }
</style>"

# ╔═╡ 3824b927-bab7-4499-8ec8-7bfc2ac51a20
md"""
## Step 1: Ingest data
Before we can explore data, we need to:
1. identify a data source, 
1. construct a *query*, a command that specifies what data we want to access,
1. download the results of that query, 
1. store the data locally, and
1. read the data into memory.  

For this lab, I've chosen the "Planetary Systems table" (abbreviated "ps") from 
the [NASA Exoplanet Archive](https://exoplanetarchive.ipac.caltech.edu/).  
They provide [documentation](https://exoplanetarchive.ipac.caltech.edu/docs/API_PS_columns.html) about the meaning of each entry.
We'll discuss querying databases later in the class.  
For now, I've included code to download the dataset.  
But I encourage you not to get distracted by the details this week.  
"""

# ╔═╡ dfd5870a-d3fd-43cf-afef-a46972093e30
md"""
The Exoplanet Archive (and many other astronomical databases) can be queried using the *Table Access Protocol (TAP)* which is maintained by the International Virtual Observatory Alliance (IVOA).  
If we just wanted to download every column and every row from the *table* named `ps`, we could request that using the url
`https://exoplanetarchive.ipac.caltech.edu/TAP/sync?query=select+*+from+ps&format=tsv`.  
I've provided a simple function, `make_tap_query_url` in `src/Lab2.jl` that makes it a little easier to build queries by specifying a base url and the table name (with the option to add a few commands that you'll see soon). 
"""

# ╔═╡ 4be2fe02-bc08-47bd-a852-9c0d64a23c95
begin 
	query_base_url = "https://exoplanetarchive.ipac.caltech.edu/TAP/sync?query="
	query_table = "ps"
	url_to_download_all_data = make_tap_query_url(query_base_url,query_table)
end

# ╔═╡ 0d45aa80-de74-4805-b38f-571007a31e0f
md"""
TAP allows you to perform complex queries that restrict which data is downloaded.
The Exoplanet archive provides a [quick summary of how to build TAP query commands](https://exoplanetarchive.ipac.caltech.edu/docs/TAP/usingTAP.html#sync).
In this case, we'll ask for only rows for which the variable `default_flag` equals 1.
And to make sure we don't accidentally download more than I intend, we'll specify a maximum number of rows.
"""

# ╔═╡ 1d05aba8-d1e4-40d9-91d0-10a1fbdf4e75
begin
	query_where = "default_flag=1"
	query_max_rows = 10_000
	url_to_use = make_tap_query_url(query_base_url, query_table, where=query_where, max_rows=query_max_rows)
end

# ╔═╡ df4df681-4a70-4880-a476-600aa5a0c3ba
md"""
Since querying a database and downloading data over the internet is slow (relative to the computations we'll be performing), we only want to download the data once.  
Therefore, we'll check if the data file already exists and only query the database if the file is missing.

The download command also requires that we specify a path and file name for where downloaded data is to be stored.
"""

# ╔═╡ d09ba598-cd6d-40a5-9052-a7b44429ddb5
begin
	datadir = joinpath(pwd(),"data")
	mkpath(datadir)
	filename = "nexsci_ps3.tsv"
	datapath = joinpath(datadir,filename)
end

# ╔═╡ 5388ed2b-0ada-46a5-aa3f-9da522a747c2
begin
	if !isfile(datapath) || filesize(datapath)==0
		Downloads.download(url_to_use, datapath)
		fresh_data = true
	else
		fresh_data = false
	end
	@test filesize(datapath) >0	
end

# ╔═╡ 2f6ae7d3-5ba7-4afe-8c95-c29b14bca422
md"""
Since internet queries might not succeed (e.g., what if your internet connection is down), we included a `@test` to give us a green light if the test passes or a red light if the test fails.
That way if something fails, we'll know it right away, rather than having to debug more complicated code later.

Once we confirm that we have the results of the query stored on disk, now we can load it into RAM (active memory).  Julia has a fast and flexible `CSV` reader.  
We'll specify that the data is to be stored in a [`DataFrame`](https://juliadatascience.io/dataframes).  
Pluto will display some of the resulting DataFrame, so we make sure it's what we expect.
"""

# ╔═╡ 5dbf2319-668f-460d-8bf6-f66a5c0c64eb
begin
	fresh_data
	df_raw = CSV.read(datapath,DataFrame; stringtype=String) # plain `String` columns
end

# ╔═╡ fd759f39-08be-4a95-b866-affc94229e83
md"""
## Step 2: Validate & clean the data
Before we start trying to analyze the data, we need to make sure that the file wasn't corrupted, that there wasn't a problem reading in the data, and that there isn't low-quality data that would invalidate our analysis.  
One of the most basic checks we can do is to look at some summary statistics for each column.  
The `describe` function automates this for us.
"""

# ╔═╡ 5a5fed8b-84b1-46ea-8e6c-cb18e0c40a8b
describe(df_raw)

# ╔═╡ 3d1862fe-0fa5-4814-aa12-aeb4a345c97c
md"""
The first column (labeled `variable`) in the table above is the column name and the later columns contain summary statistics for that column's data.  
By default, `describe` computes the mean, minimum, median, maximum, the number of missing entries, and the type of variables in that column.  
"""

# ╔═╡ 601b235c-9979-4a63-b2bb-8fcf332ad773
md"""
This query returned $(nrow(df_raw)) rows.  It's a little harder to see how many columns there are.  We can use the `ncol` command to check.
"""

# ╔═╡ de7a6cf0-a096-45ca-b11d-da38dd6ffe34
ncol(df_raw)

# ╔═╡ bc8103e9-70e9-4700-8f8c-bca154b909dd
md"""
Wow, that's a lot of columns.
Some statistics (e.g., mean) don't make sense if the variable is a string (e.g., the planet's name).  
So it's often useful to separate out those columns that contain some kind of strings and those that contain some kind of value.  
I've provided some helper functions (`get_cols_containing_real` and `get_cols_containing_string`) to make that easy.  
(You can refer to that code later if it would be helpful, but you don't need to be distracted by the syntax now.)
Then, we can call `describe` specifying which columns we'd like it to focus on and which summary statistics we'd like it to compute for each subset of columns.
"""

# ╔═╡ 927a5200-0e40-4bab-b868-c0da64ca9f30
describe(df_raw, cols=get_cols_containing_real(df_raw) )

# ╔═╡ 5f0cee0f-c407-4a22-8585-536246eb064d
md"""
**Q1a:**  How many columns of the `df_raw` table contain a value stored as some kind of a real number?  Enter your response by replacing the `missing` variable below.
"""

# ╔═╡ 623d0ab8-5cc5-4c92-bb6f-d452397e6c96
# ╠═╡ placeholder = "response_1a = missing"
# ╠═╡ solution = false
response_1a = missing

# ╔═╡ 050f2c0f-4c71-4251-8c33-307d1446cb51
md"""
**Q1b:** Notice that `:default_flag` only takes on the value of `1`.  
That's because our original query specified that we should only download rows for which that is the case.  Identify a few more columns that use a number to store [categorical data](https://en.wikipedia.org/wiki/Categorical_variable), rather than an actual measurement.
"""

# ╔═╡ 72dd28be-abe5-4a79-9cbe-3210d28b2d3c
# ╠═╡ placeholder = "response_1b = [:default_flag, missing, missing, missing]"
# ╠═╡ solution = false
response_1b = [:default_flag, missing, missing, missing]

# ╔═╡ 02440c11-3343-4270-ad4c-e317449ceabc
md"""
**Q1c:** Identify a few columns that contain suspicious values.  Explain why you are suspicious of those values.
"""

# ╔═╡ 1f0ac640-0e2c-4570-a5ba-199c4c756153
# ╠═╡ placeholder = "response_1c = missing # Replace missing with a string containing one or two sentences."
# ╠═╡ solution = false
response_1c = missing # Replace missing with a string containing one or two sentences.

# ╔═╡ 9c90339a-bef9-4d0e-8cf3-e735fd2e793b
md"""
Now, we'll check out the columns containing some kind of string.
"""

# ╔═╡ 95883e0a-7a7e-4171-a4bf-ac86619d5abe
describe(df_raw, :first, :last, :nmissing, :nunique, cols=get_cols_containing_string(df_raw) )

# ╔═╡ 31164c4b-4e2d-4f51-aca1-b2bf8b62c573
md"""
**Q1d:**  How many columns of the `df_raw` table contain some kind of string?
"""

# ╔═╡ 699b904a-7477-49cf-a6d5-a1fbdd823df4
# ╠═╡ placeholder = "response_1d = missing"
# ╠═╡ solution = false
response_1d = missing

# ╔═╡ b40eef32-8488-4f67-9e96-dc37079fcc48
md"""
Some columns contain a simple string that is some type of label (e.g., a planet name or star identifier).  
Some labels are intended to be unique (e.g., a planet name), while others contain a [categorical variable](https://en.wikipedia.org/wiki/Categorical_variable) (e.g., discovery method).
"""

# ╔═╡ 7fb56993-6486-4907-9c30-5c7f07168b5e
md"""
**Q1e:** The column `:nunique` shows the number of unique values in a given column of data.  Identify a few columns that use a string to store categorical data.
"""

# ╔═╡ 76582e98-4ecf-4a44-904f-be3d4cd382a8
# ╠═╡ placeholder = "response_1e = [missing, missing, missing]"
# ╠═╡ solution = false
response_1e = [missing, missing, missing]

# ╔═╡ e9f657c3-745f-4c41-8147-57c363532092
md"""
Other columns contain HTML code for links to references (e.g., `pl_refname`).
In those cases, we might want to convert them into an HTML type, so they display more nicely.
"""

# ╔═╡ d41cfb05-4c36-4fd6-8b79-9fd8b4ea3d6d
md"""
Some columns contain numeric data with formatting information (e.g., right ascension in `rastr` or a number and errorbar in `pl_trandepstr`).  
In this case, those strings are merely intended to be helpful for displaying the values, as the actual numeric data is contained in other columns.  
So we could eliminate those columns.

Other columns contain dates.
If we wanted to analyze the date in these columns, then we'd want to parse those strings and convert the data into an appropriate type (e.g., Julia's `Date` or something fancier from [AstroTime](https://github.com/JuliaAstro/AstroTime.jl)).
However, often a small fraction of the data has annoying properties. 
For example, if we were to try to convert the data in `pl_pubdate` into proper `Date` types, we'd get an error.
The following cell finds the problematic entry.
"""

# ╔═╡ 37b74f19-b8e1-441e-bd4f-703a446103ee
begin 
	valid_year(x) = 1900 <= x <= 2100
	valid_month(x) = 1 <= x <= 12
	rows_with_invalid_month = findall(map(d->!valid_year(parse(Int,d[1:4])) || !valid_month(parse(Int,d[6:7])),df_raw.pl_pubdate))
	df_raw.pl_pubdate[rows_with_invalid_month]
end;

# ╔═╡ d073394c-1f53-4301-860e-7161889952f8
md"""
Cleaning up a dataset in a scientifically responsible way can require a significant amount of time from a domain expert.
For now, we'll just skip that time-consuming step and focus on columns with numeric data or simple strings.  
But I'll demonstrate a few conversions and remove some of the columns (those containing strings that duplicate information in numeric fields), so you can refer to that in the future.
"""

# ╔═╡ ffdb5655-d778-4d71-9ec5-8805edcb0c55
begin 
	# Create new DataFrame that eliminates columns that have names ending in "str" 
	colnames_ending_in_str = filter(x->contains(x,r"str$"), names(df_raw) )
	df = select(df_raw,Not(Symbol.(colnames_ending_in_str)))
	
	# Convert columns containing HTML into HTML
	df.sy_refname = HTML.(df.sy_refname)
	df.disc_refname = HTML.(df.disc_refname)
	df.pl_refname = HTML.(df.pl_refname)
	df
end

# ╔═╡ d6eeb880-db23-4412-a2fd-232627088ea2
HTML(df.pl_refname[1])

# ╔═╡ d15c2f55-3bf4-4360-b116-3e0eda3e6e33
md"""
## Step 3: Visualize 1 column of data 
Next, we'll pick a few variables to inspect a little more carefully.
Let's start with the year of discovery, orbital period (in days), eccentricity, planet mass (in Earth masses), radius (in Earth radii), and density (in g/cm$^3$).
"""

# ╔═╡ 0589b771-04b3-4b1a-949f-8daf99c9d616
begin
	cols_to_summarize = [:disc_year,:pl_orbper,:pl_rvamp, :pl_orbeccen,:pl_masse,:pl_rade,:pl_dens]
	describe(df,cols=cols_to_summarize)
end

# ╔═╡ 9dc0c691-a8aa-4291-8df7-37402ed56e7d
md"""
**Q2a:** Consider the number of missing entries for each column.  What is the main reason for such dramatic differences between the orbital period, mass, radius, and density?
"""

# ╔═╡ 4d312b47-904c-4a34-9477-c7266a7b2494
# ╠═╡ placeholder = "response_2a = missing  # TODO: Replace missing with a string with your response."
# ╠═╡ solution = false
response_2a = missing  # TODO: Replace missing with a string with your response.

# ╔═╡ 4fce988d-c822-448e-83a9-e60caafb7026
md"""
Now, we'll make histograms to help visualize the data in some of the columns.
For example, we could look at the histogram of the year each planet was discovered.
"""

# ╔═╡ 8f9c3263-3baf-4ee9-a9e1-1c00b0b3450e
# ╠═╡ name = "fig_discovery_year_histogram"
figure_with_alt(histogram(df.disc_year, xlabel="Year", ylabel="Number", legend=:none), "Histogram of the number of known exoplanets by discovery year, 1990 to 2027. Counts stay under 200 per bin until 2013. Two tall bars follow: about 870 around 2014 and more than 1500 around 2016. Counts then drop to about 150, and later bins range from about 200 to 560, with a modest peak near 2021.")

# ╔═╡ aa2ec80c-5170-43f3-947b-0732d2f27445
md"""
**Q2b:** What do you think could explain the big spikes in 2014 and 2016?
"""

# ╔═╡ 4b906e4d-4685-4e74-9659-9f4aa621df56
# ╠═╡ placeholder = "response_2b = missing"
# ╠═╡ solution = false
response_2b = missing

# ╔═╡ 1933369e-a441-4ccd-8ae2-114224fce43d
md"""
As another example, we could plot a histogram of the mass of the planet times the sine of the inclination of its orbit relative to the sky plane.  
The values vary over a large range ($(extrema(skipmissing(df.pl_msinie)))), so it's useful to take their logarithm before plotting.
"""

# ╔═╡ bd7ad17d-4f7e-4ced-a4ba-c82d50b69b7f
md"""
**Q2c:** Before looking, what do you predict this histogram will look like?
What will be the range of values?
Where will the center be?
Will the distribution be nearly Gaussian?
"""

# ╔═╡ 922fc8e1-d8c8-4cae-91f1-98616e1b515f
# ╠═╡ placeholder = "response_2c = missing"
# ╠═╡ solution = false
response_2c = missing

# ╔═╡ 8bd90bb3-80ca-41c5-851e-0586e6f12878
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


# ╔═╡ de649735-71ef-4088-b49b-b77b309302cd
number_of_bins = 5

# ╔═╡ 2f4b3656-066f-466f-a8ba-c6f2d20d2d32
# ╠═╡ name = "fig_msini_histogram_5_bins"
if !ismissing(response_2c)
	let
		vals = collect(skipmissing(log10.(df.pl_msinie)))
		plt = plot(xlabel=L"\log_{10} (m\, \sin i / M_{\oplus})", ylabel="Count", legend=:none)
		histogram!(plt, vals, nbins=number_of_bins)
		xlims!(-1,5)
		s = plt.series_list[1]
		counts = filter(isfinite, s[:y])
		alt = "Histogram of the base-10 logarithm of m sin i in Earth masses, from -1 to 5, drawn with number_of_bins = $number_of_bins. The tallest bin holds about $(round(Int, maximum(counts))) planets."
		figure_with_alt(plt, alt)
	end
end

# ╔═╡ ed15f972-aa39-4f55-82df-bec3e909c41b
md"""
As originally coded, the plot probably isn't particularly informative because there are so few bins.  
Try several values for `number_of_bins` to see what happens as you increase the number of bins (e.g., 10, 20, 40, 80, 400).

**Q2d:** What is the risk of using too few bins?  What is the risk of using too many bins?  
"""

# ╔═╡ 6f698f9d-b2da-4127-9975-6d74a7ef9265
# ╠═╡ placeholder = "response_2d = missing"
# ╠═╡ solution = false
response_2d = missing

# ╔═╡ 5b9bc8eb-377a-4074-8feb-f4a5cfc65b0f
md"""
When one has lots of points, sometimes it's useful to plot an estimate of the  density of points (using a [kernel density estimator](https://en.wikipedia.org/wiki/Kernel_density_estimation) that you'll learn about in a statistics class) or to plot the [empirical cumulative distribution function](https://juliastats.org/StatsBase.jl/stable/empirical/#StatsBase.ecdf).
"""

# ╔═╡ 68ee5d0c-613b-4cb1-923b-98aba36e26df
# ╠═╡ name = "fig_msini_density"
let
	vals = collect(skipmissing(log10.(df.pl_msinie)))
	plt = plot(xlabel=L"\log (m\, sin(i) / M_{\oplus})", ylabel="Density", legend=:none)
	density!(plt, vals)
	xlims!(-1,5)
	figure_with_alt(plt, "Smooth density curve of the base-10 logarithm of m sin i in Earth masses, from -1 to 5. It has two peaks: a lower one near 1 (density 0.33), a dip near 1.65 (0.15), and a higher, broader peak near 2.7 (0.45). The curve falls to nearly zero above 4.5.")
end

# ╔═╡ b0dfadf6-eba5-447d-b5f6-1e8966d6835a
# ╠═╡ name = "fig_msini_ecdf"
let
	plt = plot(xlabel=L"\log(m\, sin(i) / M_{\oplus})", ylabel="CDF" )
	plot!(plt,ecdf(log10.(skipmissing(df.pl_msinie))), label=:none)
	xlims!(-1,5)
	figure_with_alt(plt, "Empirical cumulative distribution of the base-10 logarithm of m sin i in Earth masses, rising from 0 at about -0.7 to 1 at about 4. About 20% of planets lie below 1, the curve flattens near 0.35 between 1.3 and 1.8, then climbs steeply to about 0.9 by 3.3.")
end

# ╔═╡ bb0ef326-23f6-462b-a1ad-808f7d08caed
md"""
**Q2e:** What is one advantage and disadvantage of each of these ways of visualizing the distribution of measured $m \sin i$'s?
"""

# ╔═╡ eaf15a79-6ca9-4b0f-bded-3e37cff728ed
# ╠═╡ placeholder = "response_2e = missing"
# ╠═╡ solution = false
response_2e = missing

# ╔═╡ 55ad5939-9237-4285-822c-a159b0320476
md"""
**Q2f:** How does your current understanding of the distribution of $m \sin i$ compare to your original predictions for its distribution from Q2c?  
"""

# ╔═╡ 44c77065-6f84-4803-bb1c-fed4b887be3e
# ╠═╡ placeholder = "response_2f = missing"
# ╠═╡ solution = false
response_2f = missing

# ╔═╡ 1e4f2c95-c505-4c7b-a58d-a33c9e4187e5
md"""
## Step 4:  Identify potential relationships in data

Often, there are interesting relationships between the different columns of data.
In a statistics class, you would learn about statistics (e.g., correlation coefficient) that can be computed from the data and tests to evaluate their significance.  
Here we'll focus on performing a visual inspection of possible correlations.

For example, we could plot the year of discovery and the mass (times the sine of the orbital inclination) for known exoplanets.
"""

# ╔═╡ aaeff910-09a4-47ad-97b9-b8c9e5311449
# ╠═╡ name = "fig_msini_vs_year_scatter"
let
	mask = .!(ismissing.(df.disc_year) .|| ismissing.(df.pl_msinie))
	plt = plot(xlabel="Discovery Year", ylabel="m sin i (M_⊕)", yscale=:log10, legend=:none)
	scatter!(plt,df[mask,:disc_year],df[mask,:pl_msinie])
	figure_with_alt(plt, "Scatter plot of m sin i in Earth masses (logarithmic axis, 0.2 to 10,000) against discovery year, 1996 to 2026. Planets with m sin i above about 100 appear in every year. Planets below about 30 Earth masses appear mostly after 2005, and the lowest masses reach about 1 Earth mass after 2015. Relatively few points lie between 30 and 100.  In later years, many points overlap making it hard to compare the number of planets discovered in two years.")
end

# ╔═╡ 8934a700-e7d0-455d-9b3a-5f506e6ebaad
md"""
One common source of confusion is overlapping points.  Again, it can be useful to look at an estimate for the density in 2-dimensions.  For that, we'll explicitly compute a kernel density estimate in 2-d and then plot it.
"""

# ╔═╡ 9cd61d5a-0432-4d7d-b87b-df23ea7ae376
begin
	number_of_contour_levels = 10
	bandwidth_x = 1
	bandwidth_y = 0.3
end;

# ╔═╡ 673effd7-03e5-4bca-af5e-49e39aec14f4
# ╠═╡ name = "fig_msini_vs_year_kde"
let
	plot_low_density_points = true
	threshold_for_plotting_points = 2/number_of_contour_levels
	
	mask = .!(ismissing.(df.disc_year) .|| ismissing.(df.pl_msinie))
	x = collect(skipmissing(df[mask,:disc_year]))
	y = log10.(collect(skipmissing(df[mask,:pl_msinie])))
	kde_to_plt = kde((x,y), bandwidth=(bandwidth_x, bandwidth_y) )
	plt = plot(kde_to_plt, levels=number_of_contour_levels)
	xlabel!(plt,"Discovery Year")
	ylabel!(plt,L"\log_{10} (m \, \sin\, i / M_⊕)")
	
	if plot_low_density_points
		mask_outside_contours = calc_mask_points_outside_kde_contour(kde_to_plt, x, y, threshold_for_plotting_points )
		
		scatter!(plt, x[mask_outside_contours], y[mask_outside_contours], markersize=2, label=:none)
	end
	figure_with_alt(plt, "With the default settings, a contour plot of the 2-d kernel density estimate of the base-10 logarithm of m sin i against discovery year, with a color bar from 0 to 0.03. There are three density peaks: near log m sin i of 2.7 around 2009, near 2.8 around 2016, and near 1 around 2020, the last being the highest. Individual orange points are drawn where the density is low, along the outer edges.")
end

# ╔═╡ d4fda974-6856-4cd6-9367-fea74d7dbc1a
md"""
**Q3a:** What's one advantage and one disadvantage of using a 2-d kernel density estimator rather than a simple scatter plot?  Feel free to experiment changing someof the plotting parameters in the cell above.
"""

# ╔═╡ ecf2fd37-f911-4057-98d8-4c12321e2b52
# ╠═╡ placeholder = "response_3a = missing"
# ╠═╡ solution = false
response_3a = missing

# ╔═╡ d7b7d7b2-4320-4494-b523-59f1ce0c9a7f
md"""
**Q3b:**  Using the code for the above two examples as a starting point, make a plot that shows the relationship of the orbital period and orbital eccentricity (column name `pl_orbeccen`) of known exoplanets.  
Once you have a basic working plot, make sure that the axis labels match what you're plotting.
Then think about how you could improve its effectiveness at visualizing the information.  
For example, think about:
- Which axis (if any) should be on a log scale?
- Does a scatter plot or density estimate work better in this case?
- If you use a scatter plot, how large should each point be?
- If you use contours, how many levels should you include and what bandwidths give a useful density estimate?  
Update your plot so it more effectively communicates the relationship between orbital period and eccentricity.
"""

# ╔═╡ 7230cce0-be6b-47b5-be8d-24ce39e338ff
# ╠═╡ placeholder = """let  \n\t# TODO: INSERT YOUR CODE FOR Q3B INTO THIS CELL\n\t\nend"""
# ╠═╡ solution = false
let  
	# TODO: INSERT YOUR CODE FOR Q3B INTO THIS CELL
	
end

# ╔═╡ 8cad78a1-757a-4722-ab92-a11c6affa27c
md"""
**Q3c:**  
What problem arises if you use a scatter plot above?
What problem arises if you use contours from a kernel density estimator for the plot above?
"""

# ╔═╡ 82f2de9f-0a3b-41cf-9d56-47b6e7070a3d
# ╠═╡ placeholder = "response_3c = missing"
# ╠═╡ solution = false
response_3c = missing

# ╔═╡ f8b4c5fb-9411-4048-b2ee-53ba14c3485e
md"""## Disaggregating Data"""

# ╔═╡ e3d55763-f881-41ba-9059-2b0f35b0bd52
md"""
Often it can be useful to **disaggregate** data by one (or more) important characteristics.
For example, we could inspect exoplanets based on their discovery method.
Let's check what values are present in the column `:discoverymethod`.
"""

# ╔═╡ a1a3964e-83ed-4f6b-a9ca-f022f8f9d4af
unique(df.discoverymethod)

# ╔═╡ 1f982cd3-538f-493e-be96-1f62c3d52991
md"""
Now, we'll use the `groupby` function to return a `GroupedDataFrame`, a collection of sub-tables that each share one value of `:discoverymethod`.
"""

# ╔═╡ 6035647d-fd40-4b37-84c7-99fd34ec6be7
df_by_method = groupby(df,:discoverymethod)

# ╔═╡ acd0cfbc-ed48-4ac4-9bd9-614c4ed97d9a
summary(df_by_method)

# ╔═╡ 84008323-c232-404f-91b9-71363ec67b0e
md"""
We can access the resulting `GroupedDataFrame`s using many different notations, e.g. `df_by_method[1]` or `df_by_method[(discoverymethod="Transit",)]`.

We could check how many rows are in the GroupedDataFrame for a given method using
"""

# ╔═╡ 7aafc9fc-86cf-4fef-8bdc-0b11c2ffc865
nrow( df_by_method[(discoverymethod="Radial Velocity",)] )

# ╔═╡ 45ae40c7-ca5d-42c5-a99c-46ae63e84f9b
md"""
Or we could create another DataFrame containing the number of rows for each discovery method using `combine`.
"""

# ╔═╡ 64b9680a-09d7-4c76-916f-4a9c524149bf
begin
	df_by_method_summary = combine(df_by_method,nrow)
	sort!(df_by_method_summary,:nrow, rev=true)
end

# ╔═╡ 8eeec8fd-230b-4d72-9731-117f5c556483
md"""
We can use this DataFrame to make a bar chart of the number of detections by discovery method.
"""

# ╔═╡ 144d4b20-cf13-43c3-aa82-21e7491d61b3
# ╠═╡ name = "fig_discovery_method_bars"
let
	plt = plot(xrotation = 60, legend=:none, bottommargin=10mm)
	bar!(plt, df_by_method_summary.discoverymethod,df_by_method_summary.nrow, xrotation=60)
	ylabel!(plt,"Number of Planets")
	title!(plt,"Detections by Discovery method")
	figure_with_alt(plt, "Bar chart of the number of known planets by discovery method, sorted from most to fewest. Transit is far largest at about 4800 (the bar runs off the top of the axis), then Radial Velocity at about 1200, Microlensing at about 300, and Imaging at about 100. Seven other methods, including Transit Timing Variations, Pulsar Timing and Astrometry, have bars too small to see.")
end

# ╔═╡ 467749be-51fa-4db7-85d2-896ae9d9f344
md"""
**Q4a:** What two methods account for most of the exoplanet discoveries to date?
"""

# ╔═╡ 038fe0b5-98d8-4924-9baa-344a7fada2f9
# ╠═╡ placeholder = "response_4a = missing"
# ╠═╡ solution = false
response_4a = missing

# ╔═╡ 00de2811-1b99-4e2f-9590-654c04292435
md"""
We'll create a few convenience variables to use as a shorthand for accessing the grouped tables for planets discovered by a few of the discovery methods.
"""

# ╔═╡ dfa9bcaf-3222-499b-82be-8fd4eab0983e
begin
	df_imaging = get(df_by_method,(discoverymethod="Imaging",),nothing)
	df_microlens = get(df_by_method,(discoverymethod="Microlensing",),nothing)
	df_rv = get(df_by_method,(discoverymethod="Radial Velocity",),nothing)
	df_transit = get(df_by_method,(discoverymethod="Transit",),nothing)
end;

# ╔═╡ 624625ac-777a-40b0-9ceb-db09912debbd
md"""
Inspect the summary tables below, paying attention to what fraction of the time there is missing data for each of the selected columns for planets discovered via each method.
"""

# ╔═╡ 2e84d947-38ab-43e3-82c8-35c2b79c7591
describe(df_rv, cols=cols_to_summarize)

# ╔═╡ 5e9819be-9386-493d-b5c1-287e45b1d301
describe(df_transit, cols=cols_to_summarize)

# ╔═╡ 3f0d5f46-cc91-40ad-875f-df8109d0c1cd
describe(df_imaging, cols=cols_to_summarize)

# ╔═╡ 8a0e8891-376b-4175-91ee-f23c28897384
md"""
**Q4b:** Which discovery method(s) typically result in a measurement of the orbital period?
"""

# ╔═╡ 5819aaa0-bf5b-411b-b8a5-ef122422d75a
# ╠═╡ placeholder = "response_4b = missing"
# ╠═╡ solution = false
response_4b = missing

# ╔═╡ e4506410-1a1f-4b57-8d21-1b7a15307a0b
md"""
**Q4c:** Which discovery method(s) typically result in a measurement of the planet mass?
"""

# ╔═╡ 3c436392-651d-4e20-b0be-7e2326d0a087
# ╠═╡ placeholder = "response_4c = missing"
# ╠═╡ solution = false
response_4c = missing

# ╔═╡ 69881857-6744-4c7d-89b9-a210129722c5
md"""
**Q4d:** Which discovery method(s) typically result in a measurement of the planet radius?
"""

# ╔═╡ 3fa47ea7-3c9c-4841-b774-08d1ff5f9d6e
# ╠═╡ placeholder = "response_4d = missing"
# ╠═╡ solution = false
response_4d = missing

# ╔═╡ 1fde99c7-02be-4440-8d01-97fea4277c6f
md"""
**Q4e:** Which discovery method(s) typically result in a measurement of the orbital eccentricity?
"""

# ╔═╡ df59d30f-96e9-45b0-bc27-79a2199903e3
# ╠═╡ placeholder = "response_4e = missing"
# ╠═╡ solution = false
response_4e = missing

# ╔═╡ 68f4b053-3f4d-4f57-9694-2f2c3f388d80
md"""
**Q4f:** Based on your responses above, propose a strategy for measuring planet densities.
"""

# ╔═╡ c156425f-2e77-4629-97ae-01691c9a9f4c
# ╠═╡ placeholder = "response_4f = missing"
# ╠═╡ solution = false
response_4f = missing

# ╔═╡ f54e8fe1-65a3-4f22-be18-fc6f3e1bbfa4
md"""
## Visualizing disaggregated data
### Histograms of disaggregated data
"""

# ╔═╡ 9f56aea9-15e3-4d20-adef-991770c83a9e
md"""
Now, let's compare the histograms of a few variables, disaggregated by discovery method.  First, we'll look at the orbital period.
"""

# ╔═╡ 1757e21f-f909-4511-9705-53accf544734
# ╠═╡ name = "fig_period_histograms_by_method"
let
	plt1 = plot(xlabel=L"\log_{10}(P/d)", ylabel="Density", legend=:none)
	histogram!(plt1,collect(skipmissing(log10.(df_rv.pl_orbper))), nbins=30, alpha=0.8, normalize=true, title="RV")
	plt2 = plot(xlabel=L"\log_{10}(P/d)", ylabel="", legend=:none)
	histogram!(plt2,collect(skipmissing(log10.(df_transit.pl_orbper))), nbins=30, alpha=0.8, normalize=true, title="Transit")
	plt3 = plot(xlabel=L"\log_{10}(P/d)", ylabel="Density", legend=:none)
	histogram!(plt3,collect(skipmissing(log10.(df_imaging.pl_orbper))), nbins=8, alpha=0.8, normalize=true, title="Imaging")
	plt4 = plot(xlabel=L"\log_{10}(P/d)", ylabel="", legend=:none)
	histogram!(plt4,collect(skipmissing(log10.(df_microlens.pl_orbper))), nbins=8, alpha=0.8, normalize=true, title="Microlensing")
	plt = plot(plt1,plt2,plt3,plt4, layout=(2,2))
	figure_with_alt(plt, "Four histograms of the base-10 logarithm of orbital period in days.  Panels show  RV (top left), Transit (top right), Imaging (bottom left) and Microlensing (bottom right). Transiting planets are narrowly concentrated between -0.5 and 2, peaking near 0.7. RV planets spread from about 0 to 5, peaking near 2.5 to 3. Direct imaging planets use wide bins from 3 to 7. Microlensing planets lie between 3 and 4.2, with the tallest bar near 3.7.")
end

# ╔═╡ bc7a254f-fbee-42f1-aaa2-680dbebbec0f
md"""
**Q5a:**  What explains why the observed distribution of orbital periods differs depending on the discovery method?
"""

# ╔═╡ 51b13600-a4f2-49c3-ad3f-58adbe12bd98
# ╠═╡ placeholder = "response_5a = missing"
# ╠═╡ solution = false
response_5a = missing

# ╔═╡ 2dac13bf-2820-4e54-81df-c5a370105de1
md"""
**Q5b:**  Describe a potential danger in interpreting the data if one had analyzed only the period distribution lumping all the planets together, rather than disaggregating by discovery type.
"""

# ╔═╡ e684ed62-2680-4543-9921-c36ab6d44a5e
# ╠═╡ placeholder = "response_5b = missing"
# ╠═╡ solution = false
response_5b = missing

# ╔═╡ 8af7267e-11e2-4159-bbe6-7e21599dec3e
md"""
**Q5c:**  What additional information would we need in order to make an accurate inference about the intrinsic distribution of orbital periods of exoplanets?
"""

# ╔═╡ 61dc8439-7a2d-4c2f-9e36-7338e02a50c5
# ╠═╡ placeholder = "response_5c = missing"
# ╠═╡ solution = false
response_5c = missing

# ╔═╡ e8f7175d-1840-44ce-8139-5e785d0bedd7
md"""
**Q5d:** Using the code from the figure above as a starting point, make a similar plot comparing the histograms for the eccentricity distribution of planets discovered by the radial velocity and transit methods.
"""

# ╔═╡ c27a75d1-54da-401c-b12a-eba0ca77e4a4
# ╠═╡ placeholder = """let\n\tplt = plot(xlabel=\"Eccentricity\", ylabel=\"Count\")\n\t# TODO: INSERT YOUR CODE HERE\n\tfigure_with_alt(plt, \"Empty plot with axes labeled 'Eccentricity' and 'Count'. TODO: after adding your histograms, replace this text with a description of your figure.\")\nend"""
# ╠═╡ name = "fig_eccentricity_histograms_exercise"
# ╠═╡ solution = false
let
	plt = plot(xlabel="Eccentricity", ylabel="Count")
	# TODO: INSERT YOUR CODE HERE
	figure_with_alt(plt, "Empty plot with axes labeled 'Eccentricity' and 'Count'. TODO: after adding your histograms, replace this text with a description of your figure.")
end

# ╔═╡ 3a20c961-6744-40c1-a5f8-319d8d68ee98
md"""
**Q5e:** Make a prediction for what you think is likely responsible for the main differences in the two eccentricity distributions?
"""

# ╔═╡ 8115f42c-17f7-46f5-879b-f501b943b2b0
# ╠═╡ placeholder = "response_5e = missing"
# ╠═╡ solution = false
response_5e = missing

# ╔═╡ d80692a2-7482-4d94-af6a-6fe8e12e168a
md"""
### Disaggregated 2-D plots
Now, consider a plot of orbital period versus eccentricity for planets discovered by transits or radial velocities, separately.
"""

# ╔═╡ 02c4bcd0-fd14-41ed-81ea-5b537055eb7c
# ╠═╡ name = "fig_period_eccentricity_by_method"
let
	plt = plot(xlabel="Period (d)", ylabel = "Eccentricity", xscale=:log10, legend=:topleft)
	scatter!(plt,df_transit.pl_orbper,df_transit.pl_orbeccen, markersize=2, markerstrokewidth=0.1, label="Transit")
	scatter!(plt,df_rv.pl_orbper,df_rv.pl_orbeccen, markersize=2, markerstrokewidth=0.1, markershape=:utriangle, label="RV")
	ylims!(plt,0,1)
	figure_with_alt(plt, "Scatter plot of orbital eccentricity (0 to 1) against orbital period in days on a logarithmic axis.  Transit planets are blue circles and radial velocity planets are orange triangles. Transiting planets lie mostly below 100 days and below an eccentricity of 0.3, with many at exactly 0. Radial velocity planets spread from about 1 day to 10,000 days, with a wide range of eccentricity that grows toward longer periods. The two groups overlap between about 10 and 300 days.")
end

# ╔═╡ 4de3e1f0-c67f-4915-883e-7854715c244d
md"""
**Q6a:**  Does this plot provide any additional insights into the likely cause for differences in the eccentricity distribution seen above?  If so, explain your updated thinking based on this plot.
"""

# ╔═╡ 706797ca-7da1-48a8-b628-d8cb0ed36c04
# ╠═╡ placeholder = "response_6a = missing"
# ╠═╡ solution = false
response_6a = missing

# ╔═╡ 0808bb8e-3e43-4219-a5a0-bc9cf30d73c1
md"### Your turn to explore!"

# ╔═╡ 4975a0eb-f33c-4256-b708-bb7b491f80b0
md"""
**Q6b:** Identify another pair of columns in the database we're using for which you might expect a significant difference in the distribution depending on the discovery method.  Predict how you think they may differ across methods.
"""

# ╔═╡ 42da293d-58a5-4b98-91ca-b185355e44c6
# ╠═╡ placeholder = "response_6b = missing"
# ╠═╡ solution = false
response_6b = missing

# ╔═╡ c3410354-e5a2-4956-9ca2-bbde1f80b3ca
md"""
**Q6c:** Drawing from the examples above (or in the previous exercise), make one or two plots that explores the relationship between the two variables you identified.
"""

# ╔═╡ b5261c99-bb71-4384-89d6-9d7bd4e9127c
tip(md"""
Before you start working on this, check the time.  If you're still working after 20 minutes, then stop, and save the best plot you have to date (even if it's not perfect).  If you're far enough along to respond to Q6d, then please do.  If not, then that's ok, too.
""")

# ╔═╡ 202d314d-1547-44f0-8362-c8c575d65788
# ╠═╡ placeholder = "# TODO: INSERT YOUR CODE HERE"
# ╠═╡ solution = false
# TODO: INSERT YOUR CODE HERE

# ╔═╡ 9f5e3ff7-243c-404f-b20c-a704ccfc7c5e
md"""
**Q6d:**  Based on your plot(s), reevaluate your prediction for the relationship between the two variables you selected and how they depend on the discovery method.
Explain your improved understanding.
"""

# ╔═╡ dae7f96e-db77-4f51-b466-6c4ae915aa96
# ╠═╡ placeholder = "response_6d = missing"
# ╠═╡ solution = false
response_6d = missing

# ╔═╡ 9d11daed-54ec-41a7-8814-483189b9d93a
md"## Setup, Helper & UI Code"

# ╔═╡ 0ca4a72e-fb40-4c85-b0fc-9b1f2a255851
#hideall 
WidthOverDocs()

# ╔═╡ c9b03ce0-257e-4ab6-9839-29c317477599
md"""
Both notebooks in this lab activate the environment in this directory, which is also a small unregistered Julia package, `Lab2` (see `Project.toml` and `src/Lab2.jl`).
`using Lab2` loads the functions the notebooks share, and Julia precompiles them once.
Because the notebook calls `Pkg.activate`, Pluto's built-in package manager is turned off: add packages to `Project.toml`.
"""

# ╔═╡ Cell order:
# ╟─be1b6155-27ae-4d76-8be4-f24f7acb4c6c
# ╟─18c61599-5661-42b4-91e3-57e3e138c344
# ╟─2ace4a7a-ef5a-11f1-8c59-274a25398449
# ╟─3824b927-bab7-4499-8ec8-7bfc2ac51a20
# ╟─dfd5870a-d3fd-43cf-afef-a46972093e30
# ╠═4be2fe02-bc08-47bd-a852-9c0d64a23c95
# ╟─0d45aa80-de74-4805-b38f-571007a31e0f
# ╠═1d05aba8-d1e4-40d9-91d0-10a1fbdf4e75
# ╟─df4df681-4a70-4880-a476-600aa5a0c3ba
# ╠═d09ba598-cd6d-40a5-9052-a7b44429ddb5
# ╠═5388ed2b-0ada-46a5-aa3f-9da522a747c2
# ╟─2f6ae7d3-5ba7-4afe-8c95-c29b14bca422
# ╠═5dbf2319-668f-460d-8bf6-f66a5c0c64eb
# ╟─fd759f39-08be-4a95-b866-affc94229e83
# ╠═5a5fed8b-84b1-46ea-8e6c-cb18e0c40a8b
# ╟─3d1862fe-0fa5-4814-aa12-aeb4a345c97c
# ╟─601b235c-9979-4a63-b2bb-8fcf332ad773
# ╠═de7a6cf0-a096-45ca-b11d-da38dd6ffe34
# ╟─bc8103e9-70e9-4700-8f8c-bca154b909dd
# ╠═927a5200-0e40-4bab-b868-c0da64ca9f30
# ╟─5f0cee0f-c407-4a22-8585-536246eb064d
# ╠═623d0ab8-5cc5-4c92-bb6f-d452397e6c96
# ╟─050f2c0f-4c71-4251-8c33-307d1446cb51
# ╠═72dd28be-abe5-4a79-9cbe-3210d28b2d3c
# ╟─02440c11-3343-4270-ad4c-e317449ceabc
# ╠═1f0ac640-0e2c-4570-a5ba-199c4c756153
# ╟─9c90339a-bef9-4d0e-8cf3-e735fd2e793b
# ╠═95883e0a-7a7e-4171-a4bf-ac86619d5abe
# ╟─31164c4b-4e2d-4f51-aca1-b2bf8b62c573
# ╠═699b904a-7477-49cf-a6d5-a1fbdd823df4
# ╟─b40eef32-8488-4f67-9e96-dc37079fcc48
# ╟─7fb56993-6486-4907-9c30-5c7f07168b5e
# ╠═76582e98-4ecf-4a44-904f-be3d4cd382a8
# ╟─e9f657c3-745f-4c41-8147-57c363532092
# ╠═d6eeb880-db23-4412-a2fd-232627088ea2
# ╟─d41cfb05-4c36-4fd6-8b79-9fd8b4ea3d6d
# ╠═37b74f19-b8e1-441e-bd4f-703a446103ee
# ╟─d073394c-1f53-4301-860e-7161889952f8
# ╠═ffdb5655-d778-4d71-9ec5-8805edcb0c55
# ╟─d15c2f55-3bf4-4360-b116-3e0eda3e6e33
# ╠═0589b771-04b3-4b1a-949f-8daf99c9d616
# ╟─9dc0c691-a8aa-4291-8df7-37402ed56e7d
# ╠═4d312b47-904c-4a34-9477-c7266a7b2494
# ╟─4fce988d-c822-448e-83a9-e60caafb7026
# ╟─8f9c3263-3baf-4ee9-a9e1-1c00b0b3450e
# ╟─aa2ec80c-5170-43f3-947b-0732d2f27445
# ╠═4b906e4d-4685-4e74-9659-9f4aa621df56
# ╟─1933369e-a441-4ccd-8ae2-114224fce43d
# ╟─bd7ad17d-4f7e-4ced-a4ba-c82d50b69b7f
# ╠═922fc8e1-d8c8-4cae-91f1-98616e1b515f
# ╟─8bd90bb3-80ca-41c5-851e-0586e6f12878
# ╟─2f4b3656-066f-466f-a8ba-c6f2d20d2d32
# ╠═de649735-71ef-4088-b49b-b77b309302cd
# ╟─ed15f972-aa39-4f55-82df-bec3e909c41b
# ╠═6f698f9d-b2da-4127-9975-6d74a7ef9265
# ╟─5b9bc8eb-377a-4074-8feb-f4a5cfc65b0f
# ╟─68ee5d0c-613b-4cb1-923b-98aba36e26df
# ╟─b0dfadf6-eba5-447d-b5f6-1e8966d6835a
# ╟─bb0ef326-23f6-462b-a1ad-808f7d08caed
# ╠═eaf15a79-6ca9-4b0f-bded-3e37cff728ed
# ╟─55ad5939-9237-4285-822c-a159b0320476
# ╠═44c77065-6f84-4803-bb1c-fed4b887be3e
# ╟─1e4f2c95-c505-4c7b-a58d-a33c9e4187e5
# ╠═aaeff910-09a4-47ad-97b9-b8c9e5311449
# ╟─8934a700-e7d0-455d-9b3a-5f506e6ebaad
# ╟─673effd7-03e5-4bca-af5e-49e39aec14f4
# ╠═9cd61d5a-0432-4d7d-b87b-df23ea7ae376
# ╟─d4fda974-6856-4cd6-9367-fea74d7dbc1a
# ╠═ecf2fd37-f911-4057-98d8-4c12321e2b52
# ╟─d7b7d7b2-4320-4494-b523-59f1ce0c9a7f
# ╠═7230cce0-be6b-47b5-be8d-24ce39e338ff
# ╟─8cad78a1-757a-4722-ab92-a11c6affa27c
# ╠═82f2de9f-0a3b-41cf-9d56-47b6e7070a3d
# ╟─f8b4c5fb-9411-4048-b2ee-53ba14c3485e
# ╟─e3d55763-f881-41ba-9059-2b0f35b0bd52
# ╠═a1a3964e-83ed-4f6b-a9ca-f022f8f9d4af
# ╟─1f982cd3-538f-493e-be96-1f62c3d52991
# ╠═6035647d-fd40-4b37-84c7-99fd34ec6be7
# ╠═acd0cfbc-ed48-4ac4-9bd9-614c4ed97d9a
# ╟─84008323-c232-404f-91b9-71363ec67b0e
# ╠═7aafc9fc-86cf-4fef-8bdc-0b11c2ffc865
# ╟─45ae40c7-ca5d-42c5-a99c-46ae63e84f9b
# ╠═64b9680a-09d7-4c76-916f-4a9c524149bf
# ╟─8eeec8fd-230b-4d72-9731-117f5c556483
# ╟─144d4b20-cf13-43c3-aa82-21e7491d61b3
# ╟─467749be-51fa-4db7-85d2-896ae9d9f344
# ╠═038fe0b5-98d8-4924-9baa-344a7fada2f9
# ╟─00de2811-1b99-4e2f-9590-654c04292435
# ╠═dfa9bcaf-3222-499b-82be-8fd4eab0983e
# ╟─624625ac-777a-40b0-9ceb-db09912debbd
# ╠═2e84d947-38ab-43e3-82c8-35c2b79c7591
# ╠═5e9819be-9386-493d-b5c1-287e45b1d301
# ╠═3f0d5f46-cc91-40ad-875f-df8109d0c1cd
# ╟─8a0e8891-376b-4175-91ee-f23c28897384
# ╠═5819aaa0-bf5b-411b-b8a5-ef122422d75a
# ╟─e4506410-1a1f-4b57-8d21-1b7a15307a0b
# ╠═3c436392-651d-4e20-b0be-7e2326d0a087
# ╟─69881857-6744-4c7d-89b9-a210129722c5
# ╠═3fa47ea7-3c9c-4841-b774-08d1ff5f9d6e
# ╟─1fde99c7-02be-4440-8d01-97fea4277c6f
# ╠═df59d30f-96e9-45b0-bc27-79a2199903e3
# ╟─68f4b053-3f4d-4f57-9694-2f2c3f388d80
# ╠═c156425f-2e77-4629-97ae-01691c9a9f4c
# ╟─f54e8fe1-65a3-4f22-be18-fc6f3e1bbfa4
# ╟─9f56aea9-15e3-4d20-adef-991770c83a9e
# ╠═1757e21f-f909-4511-9705-53accf544734
# ╟─bc7a254f-fbee-42f1-aaa2-680dbebbec0f
# ╠═51b13600-a4f2-49c3-ad3f-58adbe12bd98
# ╟─2dac13bf-2820-4e54-81df-c5a370105de1
# ╠═e684ed62-2680-4543-9921-c36ab6d44a5e
# ╟─8af7267e-11e2-4159-bbe6-7e21599dec3e
# ╠═61dc8439-7a2d-4c2f-9e36-7338e02a50c5
# ╟─e8f7175d-1840-44ce-8139-5e785d0bedd7
# ╟─c27a75d1-54da-401c-b12a-eba0ca77e4a4
# ╟─3a20c961-6744-40c1-a5f8-319d8d68ee98
# ╠═8115f42c-17f7-46f5-879b-f501b943b2b0
# ╟─d80692a2-7482-4d94-af6a-6fe8e12e168a
# ╟─02c4bcd0-fd14-41ed-81ea-5b537055eb7c
# ╟─4de3e1f0-c67f-4915-883e-7854715c244d
# ╟─706797ca-7da1-48a8-b628-d8cb0ed36c04
# ╟─0808bb8e-3e43-4219-a5a0-bc9cf30d73c1
# ╟─4975a0eb-f33c-4256-b708-bb7b491f80b0
# ╠═42da293d-58a5-4b98-91ca-b185355e44c6
# ╟─c3410354-e5a2-4956-9ca2-bbde1f80b3ca
# ╟─b5261c99-bb71-4384-89d6-9d7bd4e9127c
# ╠═202d314d-1547-44f0-8362-c8c575d65788
# ╟─9f5e3ff7-243c-404f-b20c-a704ccfc7c5e
# ╠═dae7f96e-db77-4f51-b466-6c4ae915aa96
# ╟─9d11daed-54ec-41a7-8814-483189b9d93a
# ╟─0ca4a72e-fb40-4c85-b0fc-9b1f2a255851
# ╟─c9b03ce0-257e-4ab6-9839-29c317477599
# ╠═934edba8-f75e-11ec-3a51-c9cea77ac88e
