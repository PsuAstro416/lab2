### A Pluto.jl notebook ###
# v0.20.4

using Markdown
using InteractiveUtils

# ╔═╡ 934edba8-f75e-11ec-3a51-c9cea77ac88e
#hideall 
begin
	using Downloads
	using CSV, DataFrames
	using Plots, Plots.PlotMeasures, LaTeXStrings, StatsPlots, ColorSchemes
	using PlutoUI, PlutoTeachingTools, PlutoTest, HypertextLiteral
	using StatsBase, Statistics, KernelDensity
end

# ╔═╡ be1b6155-27ae-4d76-8be4-f24f7acb4c6c
md"""
#### Astro 416 Week 2, Exercise 2:
# Exploratory Data Analysis
"""

# ╔═╡ 18c61599-5661-42b4-91e3-57e3e138c344
TableOfContents()

# ╔═╡ 3824b927-bab7-4499-8ec8-7bfc2ac51a20
md"""
# Step 1: Ingest data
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
But I encourage you not to get distracted by the details of that this week.  
"""

# ╔═╡ dfd5870a-d3fd-43cf-afef-a46972093e30
md"""
The Exoplanet Archive (and many other astronomical databases) can be queried using the *Table Access Protocol (TAP)* which is maintained by the International Virtual Observatory Alliance (IVOA).  
If we just wanted to download every column and every row from the *table* named `ps`, we could request that using the url
`https://exoplanetarchive.ipac.caltech.edu/TAP/sync?query=select+*+from+ps&format=tsv`.  
I've provided a simple function, `make_tap_query_url` in `src/Lab2.jl` that makes it a little easier to build queries by specifying a base url and the table name (with the option to add a few commands that you'll see soon). 
"""

# ╔═╡ 0d45aa80-de74-4805-b38f-571007a31e0f
md"""
TAP allows you to perform complex queries that restrict which data is downloaded.
The Exoplanet archive provides a [quick summary of how to build TAP query commands](https://exoplanetarchive.ipac.caltech.edu/docs/TAP/usingTAP.html#sync).
In this case, we'll ask for only rows for which the variable `default_flag` equals 1.
And to make sure we don't accidentally download more than I intend, we'll specify a maximum number of rows.
"""

# ╔═╡ df4df681-4a70-4880-a476-600aa5a0c3ba
md"""
Since querying a database and downloading data over the internet is slow (relative to the computations we'll be performing), we only want to download the data once.  
Therefore, we'll check if the data file already exists and only query the database if the file is missing.

The download command, also requires that we specify a path and file name for where downloaded data is to be stored.
"""

# ╔═╡ d09ba598-cd6d-40a5-9052-a7b44429ddb5
begin
	datadir = joinpath(pwd(),"data")
	mkpath(datadir)
	filename = "nexsci_ps3.tsv"
	datapath = joinpath(datadir,filename)
end

# ╔═╡ 2f6ae7d3-5ba7-4afe-8c95-c29b14bca422
md"""
Since internet queries might not succeed (e.g., what if your internet connection is down), we included a `@test` to give us a green light if the test passes or a red light if the test fails.
That way if something fails, we'll know it right away, rather than having to debug more complicated code later.

Once we confirm that we have the results of the query stored on disk, now we can load it into RAM (active memory).  Julia has a fast and flexible `CSV` reader.  
We'll specify that the data is to be stored in a [`DataFrame`](https://juliadatascience.io/dataframes).  
Pluto will display some of the resulting DataFrame, so we make sure it's what we expect.
"""

# ╔═╡ fd759f39-08be-4a95-b866-affc94229e83
md"""
# Step 2: Validate & clean the data
Before we start trying to analyze the data, we need to make sure that the file wasn't corrupted, that there wasn't a problem reading in the data, and that there isn't low-quality data that would invalidate our analysis.  
One of the most basic checks we can do is to look at some summary statistics for each column.  
The `describe` function makes automates this for us.
"""

# ╔═╡ 3d1862fe-0fa5-4814-aa12-aeb4a345c97c
md"""
The first column (labeled `variable`) in the table above is the column name and the later columns contain summary statistics for that column's data.  
By default, describe computes the mean, minimum, median, maximum, the number of missing entries, and the the type of variables in that column.  
"""

# ╔═╡ 601b235c-9979-4a63-b2bb-8fcf332ad773
md"""
When this lab was creatd, the query resulted in 5069 rows.  It's a little harder to see how many columns there are.  We can use the `ncol` command to check.
"""

# ╔═╡ bc8103e9-70e9-4700-8f8c-bca154b909dd
md"""
Wow, that's a lot of columns.
Some statistics (e.g., mean) don't make sense if the variable is a string (e.g., the planet's name).  
So it's often useful to separate out those columns that contain some kind of strings and those that contain some kind of value.  
I've provided some helper functions (`get_cols_containing_real` and `get_cols_containing_string`) to make that easy.  
(You can refer to that code later if it would be helpful, but you don't need to be distracted by the syntax now.)
Then, we can call `describe` specifying which columns we'd like it to focus on and which summary statistics we'd like it to compute for each subset of columns.
"""

# ╔═╡ 5f0cee0f-c407-4a22-8585-536246eb064d
md"""
**Q1a:**  How many columns of the `df_raw` table contain a value stored as some kind of a real number?  Enter your responce by replacing the `missing` variable below.
"""

# ╔═╡ 623d0ab8-5cc5-4c92-bb6f-d452397e6c96
response_1a = missing

# ╔═╡ 050f2c0f-4c71-4251-8c33-307d1446cb51
md"""
**Q2b:** Notice that `:default_flag` only takes on the value of `1`.  
That's because our original query specified that we should only download rows for which that is the case.  Identify a few more columns that use a number to store [categorical data](https://en.wikipedia.org/wiki/Categorical_variable), rather than an actual measurement.
"""

# ╔═╡ 72dd28be-abe5-4a79-9cbe-3210d28b2d3c
response_1b = [:default_flag, missing, missing, missing]

# ╔═╡ 02440c11-3343-4270-ad4c-e317449ceabc
md"""
**Q2c:** Identify a few columns that contain suspicious values.  Explain why you are suspicious of those values.
"""

# ╔═╡ 1f0ac640-0e2c-4570-a5ba-199c4c756153
response_1c = missing # Replace missing with a string containing one or two sentances.

# ╔═╡ 9c90339a-bef9-4d0e-8cf3-e735fd2e793b
md"""
Now, we'll check out the columns containing some kind of string.
"""

# ╔═╡ 31164c4b-4e2d-4f51-aca1-b2bf8b62c573
md"""
**Q2d:**  How many columns of the `df_raw` table contain some kind of string?
"""

# ╔═╡ 699b904a-7477-49cf-a6d5-a1fbdd823df4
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
# ╠═╡ disabled = true
#=╠═╡
response_1e = [missing, missing, missing]
  ╠═╡ =#

# ╔═╡ e9f657c3-745f-4c41-8147-57c363532092
md"""
Others columns contain HTML code for links to references (e.g., `pl_refname`).
In those cases, we might want to convert them into an HTML type, so they display more nicely.
"""

# ╔═╡ d41cfb05-4c36-4fd6-8b79-9fd8b4ea3d6d
md"""
Some columns contain numeric data with formatting information (e.g., right ascension in `rastr` or a number and errorbar in `pl_trandepstr`).  
In this case, those strings are merely intended to be helpful for displaying the values, as the actual numeric data is contained in other columns.  
So we could eliminate those columns.

Other columns contain dates.
If we wanted to analyze the date in these columns, then we'd want to parse those strings and convert the data into an appropriate type (e.g., julia's `Date` or something fancier from [AstroTime](https://github.com/JuliaAstro/AstroTime.jl)).
However, often a small fraction of the data has annoying properties. 
For example, if we were to try to convert the data in `pl_pubdate` into proper `Date` types, we'd get an error.
The following cell finds the problematic entry.
"""

# ╔═╡ d073394c-1f53-4301-860e-7161889952f8
md"""
Cleaning up a dataset in a scientifically responsible way can require a significant amount of time from a domain expert.
For now, we'll just skip that time-consuming step and focus on columns with numeric data or simple strings.  
But I'll demonstrate a few conversions and remove some of the columns (those containing strings that duplicate information in numeric fields), so you can refer to that in the future.
"""

# ╔═╡ d15c2f55-3bf4-4360-b116-3e0eda3e6e33
md"""
# Step 3: Visualize 1 column of data 
Next, we'll pick a few variables to inspect a little more carefully.
Let's start with the year of discovery, orbital period (in days), eccentricity, planet mass (in Earth masses), radius (in Earth radii), and density (in g/cm$^3$).
"""

# ╔═╡ 9dc0c691-a8aa-4291-8df7-37402ed56e7d
md"""
**Q2a:** Consider the number of missing entries for each column.  What is the main reason for such dramatic differences between the orbital period, mass, radius, and density?
"""

# ╔═╡ 4d312b47-904c-4a34-9477-c7266a7b2494
response_2a = missing  # TODO: Replace missing with a string with your response.

# ╔═╡ 4fce988d-c822-448e-83a9-e60caafb7026
md"""
Now, we'll make histograms to help visualize the data in some of the columns.
For example, we could look at the histogram of the year each planet was discovered.
"""

# ╔═╡ aa2ec80c-5170-43f3-947b-0732d2f27445
md"""
**Q2b:** What do you think could explain the big spikes in 2015 and 2017?
"""

# ╔═╡ 4b906e4d-4685-4e74-9659-9f4aa621df56
response_2b = missing

# ╔═╡ bd7ad17d-4f7e-4ced-a4ba-c82d50b69b7f
md"""
**Q2c:** Before looking, what do you predict this histogram will look like?
What will be the range of values?
Where will the center bed?
Will the distribution be nearly Gaussian?
"""

# ╔═╡ 922fc8e1-d8c8-4cae-91f1-98616e1b515f
response_2c =  missing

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


# ╔═╡ ed15f972-aa39-4f55-82df-bec3e909c41b
md"""
As originally coded, the plot probably isn't particularly informative because there are so few bins.  
Try several values for `number_of_bins` (on line two of the above block) to see what happens as you increase the number of bins (e.g., 10, 20, 40, 80, 400).

**Q2c:** What is the risk of using too few bins?  What is the risk of using too many bins?  
"""

# ╔═╡ 6f698f9d-b2da-4127-9975-6d74a7ef9265
response_2d = missing

# ╔═╡ 5b9bc8eb-377a-4074-8feb-f4a5cfc65b0f
md"""
When one has lots of points, sometimes it's useful to plot an estimate of the  density of points (using a [kernel density estimator](https://en.wikipedia.org/wiki/Kernel_density_estimation) that you'll learn about in a statistics class) or to plot the [empirical cumulative distribution function](https://juliastats.org/StatsBase.jl/stable/empirical/#StatsBase.ecdf).
"""

# ╔═╡ bb0ef326-23f6-462b-a1ad-808f7d08caed
md"""
**Q2e:** What is one advantage and disadvantage of each of these ways of visualizing the distribution of measured $m \sin i$'s?
"""

# ╔═╡ eaf15a79-6ca9-4b0f-bded-3e37cff728ed
response_2e = missing

# ╔═╡ 55ad5939-9237-4285-822c-a159b0320476
md"""
**Q2f:** How does your current understanding of the distribution of $m \sin i$ compare to your original predictions for its distribution from Q2c?  
"""

# ╔═╡ 44c77065-6f84-4803-bb1c-fed4b887be3e
response_2f = missing

# ╔═╡ 1e4f2c95-c505-4c7b-a58d-a33c9e4187e5
md"""
# Step 4:  Identify potential relationships in data

Often, there are interesting relationships between the different columns of data.
In a statistics class, you would learn about statistics (e.g., correlation coefficient) that can be computed from the data and tests to evaluate their significance.  
Here we'll focus on performing a visual inspection of possible correlations.

For example, we could plot the year of discovery and the mass (times the sine of the orbital inclination) for known exoplanets.
"""

# ╔═╡ 8934a700-e7d0-455d-9b3a-5f506e6ebaad
md"""
One common source of confusion is overlapping points.  Again, it can be useful to look at an estimate for the density in 2-dimensions.  For that, we'll explicitly compute a kernel density estimate in 2-d and then plot it.
"""

# ╔═╡ d4fda974-6856-4cd6-9367-fea74d7dbc1a
md"""
**Q3a:** What's one advantage and one disadvantage of using a 2-d kernel density estimator rather than a simple scatter plot?  
"""

# ╔═╡ ecf2fd37-f911-4057-98d8-4c12321e2b52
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
response_3c = missing

# ╔═╡ f8b4c5fb-9411-4048-b2ee-53ba14c3485e
md"""# Disaggregating Data"""

# ╔═╡ e3d55763-f881-41ba-9059-2b0f35b0bd52
md"""
Often it can be useful to **disaggregate** data by one (or more) important characteristics.
For example, we could inspect exoplanets based on their discovery method.
Let's check what values of are present in the column `:discoverymethod`.
"""

# ╔═╡ 1f982cd3-538f-493e-be96-1f62c3d52991
md"""
Now, we'll use the `groupby` function to return a collection of `GroupedDataFrames` each with just one value of `:discoverymethod`.
"""

# ╔═╡ 84008323-c232-404f-91b9-71363ec67b0e
md"""
We can access the resulted `GroupedDataFrame`'s using many different notations, e.g. `df_by_method[1]` or `df_by_method[(discoverymethod="Transit",)]`.

We could check how many rows are in the GroupedDataFrame for a given method using
"""

# ╔═╡ 45ae40c7-ca5d-42c5-a99c-46ae63e84f9b
md"""
Or we could create another DataFrame containing the number of rows for each discovery method using `combine`.
"""

# ╔═╡ 8eeec8fd-230b-4d72-9731-117f5c556483
md"""
We can use this DataFrame to plot a histogram of the number of detections by discovery method.
"""

# ╔═╡ 467749be-51fa-4db7-85d2-896ae9d9f344
md"""
**Q4a:** What two methods account for most of the exoplanet discoveries to date?
"""

# ╔═╡ 038fe0b5-98d8-4924-9baa-344a7fada2f9
response_4a = missing

# ╔═╡ 00de2811-1b99-4e2f-9590-654c04292435
md"""
We'll create a few convenience variables to use as a shorthand for accessing the grouped tables for planets discovered by a few of the discovery methods.
"""

# ╔═╡ 624625ac-777a-40b0-9ceb-db09912debbd
md"""
Inspect the summary tables below, paying attention to what fraction of the time there is missing data for each of the selected columns for planets discovered via each method.
"""

# ╔═╡ d5c52a0e-4b99-4925-9ffd-ad1d6b773437
#cols_to_summarize = [:disc_year,:pl_orbper,:pl_rvamp, :pl_orbeccen,:pl_masse,:pl_rade,:pl_dens];

# ╔═╡ 8a0e8891-376b-4175-91ee-f23c28897384
md"""
**Q4b:** Which discovery method(s) typically result in a measurement of the orbital period?
"""

# ╔═╡ 5819aaa0-bf5b-411b-b8a5-ef122422d75a
response_4b = missing

# ╔═╡ e4506410-1a1f-4b57-8d21-1b7a15307a0b
md"""
**Q4c:** Which discovery method(s) typically result in a measurement of the planet mass?
"""

# ╔═╡ 3c436392-651d-4e20-b0be-7e2326d0a087
response_4c = missing

# ╔═╡ 69881857-6744-4c7d-89b9-a210129722c5
md"""
**Q4d:** Which discovery method(s) typically result in a measurement of the plant radius?
"""

# ╔═╡ 3fa47ea7-3c9c-4841-b774-08d1ff5f9d6e
response_4d = missing

# ╔═╡ 1fde99c7-02be-4440-8d01-97fea4277c6f
md"""
**Q4e:** Which discovery method(s) typically result in a measurement of the orbital eccentricity?
"""

# ╔═╡ df59d30f-96e9-45b0-bc27-79a2199903e3
#=╠═╡
response_4e = missing
  ╠═╡ =#

# ╔═╡ 68f4b053-3f4d-4f57-9694-2f2c3f388d80
md"""
**Q4f:** Based on your responses above, propose a strategy for measuring planet densities.
"""

# ╔═╡ c156425f-2e77-4629-97ae-01691c9a9f4c
response_4f = missing

# ╔═╡ f54e8fe1-65a3-4f22-be18-fc6f3e1bbfa4
md"""
# Visualizing disaggregated data
## Histograms of disaggregated data
"""

# ╔═╡ 9f56aea9-15e3-4d20-adef-991770c83a9e
md"""
Now, let's compare the histograms of a few variables, disaggregated by discovery method.  First, we'll look at the orbital period.
"""

# ╔═╡ bc7a254f-fbee-42f1-aaa2-680dbebbec0f
md"""
**Q5a:**  What explains why the observed distribution of orbital periods differs depending on the discovery method?
"""

# ╔═╡ 51b13600-a4f2-49c3-ad3f-58adbe12bd98
response_5a = missing

# ╔═╡ 2dac13bf-2820-4e54-81df-c5a370105de1
md"""
**Q5b:**  Describe a potential danger in interpreting the data if one had analyzed only the period distribution lumping all the planets together, rather than disaggregating by discovery type.
"""

# ╔═╡ e684ed62-2680-4543-9921-c36ab6d44a5e
response_5b = missing

# ╔═╡ 8af7267e-11e2-4159-bbe6-7e21599dec3e
md"""
**Q5c:**  What additional information would we need in order to make an accurate inference about the intrinsic distribution of orbital periods of exoplanets?
"""

# ╔═╡ 61dc8439-7a2d-4c2f-9e36-7338e02a50c5
response_5c = missing

# ╔═╡ e8f7175d-1840-44ce-8139-5e785d0bedd7
md"""
**Q5d:** Using the code from the figure above as a starting point, make a similar plot comparing the histograms for the eccentricity distribution of planets discovered by the radial velocity and transit methods.
"""

# ╔═╡ c27a75d1-54da-401c-b12a-eba0ca77e4a4
let
	plt = plot(xlabel="Eccentricity", ylabel="Count")
	# TODO: INSERT YOUR CODE HERE
	
end

# ╔═╡ 3a20c961-6744-40c1-a5f8-319d8d68ee98
md"""
**Q5e:** Make a prediction for what you think is likely responsible for the main differences in the two eccentricity distributions?
"""

# ╔═╡ 8115f42c-17f7-46f5-879b-f501b943b2b0
response_5e = missing

# ╔═╡ d80692a2-7482-4d94-af6a-6fe8e12e168a
md"""
## Disaggregated 2-D plots
Now, consider a plot of orbital period versus eccentricty for planets discovered by transits or radial velocities, separately.
"""

# ╔═╡ 4de3e1f0-c67f-4915-883e-7854715c244d
md"""
**Q6a:**  Does this plot provide any additional insights into the likely cause for differences in the eccentricity distribution seen above?  If so, explain your updated thinking based on this plot?
"""

# ╔═╡ 706797ca-7da1-48a8-b628-d8cb0ed36c04
response_6a = missing

# ╔═╡ 0808bb8e-3e43-4219-a5a0-bc9cf30d73c1
md"## Your turn to explore!"

# ╔═╡ 4975a0eb-f33c-4256-b708-bb7b491f80b0
md"""
**Q6b:** Identify another pair of columns in the database we're using for which you might expect a significant difference in the the distribution depending on the discovery method.  Predict how you think they may different across methods.
"""

# ╔═╡ 42da293d-58a5-4b98-91ca-b185355e44c6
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
# TODO: INSERT YOUR CODE HERE

# ╔═╡ 9f5e3ff7-243c-404f-b20c-a704ccfc7c5e
md"""
**Q6d:**  Based on your plot(s), reevaluate your prediction for the relationship between the two variables you selected and how they depend on the discovery method.
Explain your improved understanding.
"""

# ╔═╡ dae7f96e-db77-4f51-b466-6c4ae915aa96
response_6d = missing

# ╔═╡ 9d11daed-54ec-41a7-8814-483189b9d93a
md"# Setup, Helper & UI Code"

# ╔═╡ 0ca4a72e-fb40-4c85-b0fc-9b1f2a255851
#hideall 
ChooseDisplayMode()

# ╔═╡ c9b03ce0-257e-4ab6-9839-29c317477599
md"Specify the packages that we'll be using in this notebook.  And load some helper functions from `src/Lab2.jl`"

# ╔═╡ 835ee2f2-c555-47e3-9903-5d374ddcaa72
#hideall 
begin # This lab uses some code in a module in the lab2 repository
	M = @ingredients("src/Lab2.jl")
	import .M.Lab2: make_tap_query_url, get_cols_containing_string, get_cols_containing_real, calc_mask_points_outside_kde_contour
end

# ╔═╡ 4be2fe02-bc08-47bd-a852-9c0d64a23c95
begin 
	query_base_url = "https://exoplanetarchive.ipac.caltech.edu/TAP/sync?query="
	query_table = "ps"
	url_to_download_all_data = make_tap_query_url(query_base_url,query_table)
end

# ╔═╡ 1d05aba8-d1e4-40d9-91d0-10a1fbdf4e75
begin
	query_where = "default_flag=1"
	query_max_rows = 10_000
	url_to_use = make_tap_query_url(query_base_url, query_table, where=query_where, max_rows=query_max_rows)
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

# ╔═╡ 5dbf2319-668f-460d-8bf6-f66a5c0c64eb
begin
	fresh_data
	df_raw = CSV.read(datapath,DataFrame)
end

# ╔═╡ 5a5fed8b-84b1-46ea-8e6c-cb18e0c40a8b
describe(df_raw)

# ╔═╡ de7a6cf0-a096-45ca-b11d-da38dd6ffe34
ncol(df_raw)

# ╔═╡ 37b74f19-b8e1-441e-bd4f-703a446103ee
begin 
	valid_year(x) = 1900 <= x <= 2100
	valid_month(x) = 1 <= x <= 12
	rows_with_invalid_month = findall(map(d->!valid_year(parse(Int,d[1:4])) || !valid_month(parse(Int,d[6:7])),df_raw.pl_pubdate))
	df_raw.pl_pubdate[rows_with_invalid_month]
end;

# ╔═╡ ffdb5655-d778-4d71-9ec5-8805edcb0c55
begin 
	# Create new Dataframe that eliminates columns that have names ending in "str" 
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

# ╔═╡ 0589b771-04b3-4b1a-949f-8daf99c9d616
begin
	cols_to_summarize = [:disc_year,:pl_orbper,:pl_rvamp, :pl_orbeccen,:pl_masse,:pl_rade,:pl_dens]
	describe(df,cols=cols_to_summarize)
end

# ╔═╡ 8f9c3263-3baf-4ee9-a9e1-1c00b0b3450e
histogram(df.disc_year, xlabel="Year", ylabel="Number", legend=:none)

# ╔═╡ 1933369e-a441-4ccd-8ae2-114224fce43d
md"""
As another example, we could plot a histogram of the mass of the planet times the sine of the inclination of its orbit relative to the sky plane.  
The values vary over a large range ($(extrema(skipmissing(df.pl_msinie)))), so it's useful to take their logarithm before plotting.
"""

# ╔═╡ 2f4b3656-066f-466f-a8ba-c6f2d20d2d32
if !ismissing(response_2c) 
	let
	number_of_bins = 5
	vals = collect(skipmissing(log10.(df.pl_msinie)))
	plt = plot(xlabel=L"m\, sin(i)\; (M_{\oplus})", ylabel="Count", legend=:none)
	histogram!(plt, vals, nbins=number_of_bins)
	xlims!(-1,5)
	end
end

# ╔═╡ 68ee5d0c-613b-4cb1-923b-98aba36e26df
let
	vals = collect(skipmissing(log10.(df.pl_msinie)))
	plt = plot(xlabel=L"m\, sin(i)\; (M_{\oplus})", ylabel="Count", legend=:none)
	density!(plt, vals)
	xlims!(-1,5)
end

# ╔═╡ b0dfadf6-eba5-447d-b5f6-1e8966d6835a
let
	plt = plot(xlabel=L"m\, sin(i)\; (M_{\oplus})", ylabel="CDF" )
	plot!(plt,ecdf(log10.(skipmissing(df.pl_msinie))), label=:none)
	xlims!(-1,5)
end

# ╔═╡ aaeff910-09a4-47ad-97b9-b8c9e5311449
let
	mask = .!(ismissing.(df.disc_year) .|| ismissing.(df.pl_msinie))
	plt = plot(xlabel="Discovery Year", ylabel="m sin i (M_⊕)", yscale=:log10, legend=:none)
	scatter!(plt,df[mask,:disc_year],df[mask,:pl_msinie])
end

# ╔═╡ a1a3964e-83ed-4f6b-a9ca-f022f8f9d4af
unique(df.discoverymethod)

# ╔═╡ 6035647d-fd40-4b37-84c7-99fd34ec6be7
df_by_method = groupby(df,:discoverymethod)

# ╔═╡ acd0cfbc-ed48-4ac4-9bd9-614c4ed97d9a
summary(df_by_method)

# ╔═╡ 7aafc9fc-86cf-4fef-8bdc-0b11c2ffc865
nrow( df_by_method[(discoverymethod="Radial Velocity",)] )

# ╔═╡ 64b9680a-09d7-4c76-916f-4a9c524149bf
begin
	df_by_method_summary = combine(df_by_method,nrow)
	sort!(df_by_method_summary,:nrow, rev=true)
end

# ╔═╡ 144d4b20-cf13-43c3-aa82-21e7491d61b3
let
	plt = plot(xrotation = 60, legend=:none, bottommargin=10mm)
	bar!(plt, df_by_method_summary.discoverymethod,df_by_method_summary.nrow, xrotation=60)
	ylabel!(plt,"Number of Planets")
	title!(plt,"Discovery method")
end

# ╔═╡ dfa9bcaf-3222-499b-82be-8fd4eab0983e
begin
	df_imaging = get(df_by_method,(discoverymethod="Imaging",),nothing)
	df_microlens = get(df_by_method,(discoverymethod="Microlensing",),nothing)
	df_rv = get(df_by_method,(discoverymethod="Radial Velocity",),nothing)
	df_transit = get(df_by_method,(discoverymethod="Transit",),nothing)
end;

# ╔═╡ 2e84d947-38ab-43e3-82c8-35c2b79c7591
describe(df_rv, cols=cols_to_summarize)

# ╔═╡ 5e9819be-9386-493d-b5c1-287e45b1d301
describe(df_transit, cols=cols_to_summarize)

# ╔═╡ 3f0d5f46-cc91-40ad-875f-df8109d0c1cd
describe(df_imaging, cols=cols_to_summarize)

# ╔═╡ 1757e21f-f909-4511-9705-53accf544734
let
	plt = plot(xlabel=L"\log_{10}(P/d)", ylabel=L"Count")
	histogram!(plt,collect(skipmissing(log10.(df_rv.pl_orbper))), alpha=0.5, normalize=true, label="RV")
	histogram!(plt,collect(skipmissing(log10.(df_transit.pl_orbper))), alpha=0.5, normalize=true, label="Transit")
	histogram!(plt,collect(skipmissing(log10.(df_imaging.pl_orbper))), alpha=0.5, normalize=true, label="Imaging")
	histogram!(plt,collect(skipmissing(log10.(df_microlens.pl_orbper))), alpha=0.5, normalize=true, label="Microlensing")
end

# ╔═╡ 02c4bcd0-fd14-41ed-81ea-5b537055eb7c
let
	plt = plot(xlabel="Period (d)", ylabel = "Eccentricity", xscale=:log10, legend=:topleft)
	scatter!(plt,df_transit.pl_orbper,df_transit.pl_orbeccen, markersize=2, markerstrokewidth=0.1, label="Transit")
	scatter!(plt,df_rv.pl_orbper,df_rv.pl_orbeccen, markersize=2, markerstrokewidth=0.1, label="RV")
end

# ╔═╡ 927a5200-0e40-4bab-b868-c0da64ca9f30
describe(df_raw, cols=get_cols_containing_real(df_raw) )

# ╔═╡ 95883e0a-7a7e-4171-a4bf-ac86619d5abe
describe(df_raw, :first, :last, :nmissing, :nunique, cols=get_cols_containing_string(df_raw) )

# ╔═╡ 673effd7-03e5-4bca-af5e-49e39aec14f4
let
	number_of_contour_levels = 10
	bandwidth_x = 1
	bandwidth_y = 0.3
	plot_low_density_points = true
	threshold_for_plotting_points = 2/number_of_contour_levels
	
	mask = .!(ismissing.(df.disc_year) .|| ismissing.(df.pl_msinie))
	x = collect(skipmissing(df[mask,:disc_year]))
	y = log10.(collect(skipmissing(df[mask,:pl_msinie])))
	kde_to_plt = kde((x,y), bandwidth=(bandwidth_x, bandwidth_y) )
	plt = plot(kde_to_plt, levels=number_of_contour_levels)
	xlabel!(plt,"Discovery Year")
	ylabel!(plt,L"\log_{10} (m \, \sin\, i / (M_⊕))")
	
	if plot_low_density_points
		mask_outside_contours = calc_mask_points_outside_kde_contour(kde_to_plt, x, y, threshold_for_plotting_points )
		
		scatter!(plt, x[mask_outside_contours], y[mask_outside_contours], markersize=2, label=:none)
	end
	plt
end

# ╔═╡ 00000000-0000-0000-0000-000000000001
PLUTO_PROJECT_TOML_CONTENTS = """
[deps]
CSV = "336ed68f-0bac-5ca0-87d4-7b16caf5d00b"
ColorSchemes = "35d6a980-a343-548e-a6ea-1d62b119f2f4"
DataFrames = "a93c6f00-e57d-5684-b7b6-d8193f3e46c0"
Downloads = "f43a241f-c20a-4ad4-852c-f6b1247861c6"
HypertextLiteral = "ac1192a8-f4b3-4bfe-ba22-af5b92cd3ab2"
KernelDensity = "5ab0869b-81aa-558d-bb23-cbf5423bbe9b"
LaTeXStrings = "b964fa9f-0449-5b57-a5c2-d3ea65f4040f"
Plots = "91a5bcdd-55d7-5caf-9e0b-520d859cae80"
PlutoTeachingTools = "661c6b06-c737-4d37-b85c-46df65de6f69"
PlutoTest = "cb4044da-4d16-4ffa-a6a3-8cad7f73ebdc"
PlutoUI = "7f904dfe-b85e-4ff6-b463-dae2292396a8"
Statistics = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"
StatsBase = "2913bbd2-ae8a-5f71-8c99-4fb6c76f3a91"
StatsPlots = "f3b207a7-027a-5e70-b257-86293d7955fd"

[compat]
CSV = "~0.10.4"
HypertextLiteral = "~0.9.4"
KernelDensity = "~0.6.5"
PlutoTest = "~0.2.2"
PlutoUI = "~0.7.39"
StatsPlots = "~0.15.1"
"""

# ╔═╡ 00000000-0000-0000-0000-000000000002
PLUTO_MANIFEST_TOML_CONTENTS = """
# This file is machine-generated - editing it directly is not advised

julia_version = "1.11.2"
manifest_format = "2.0"
project_hash = "471926d64c0aff51998a259b3ea7d520c9a45b50"

[[deps.AbstractFFTs]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "d92ad398961a3ed262d8bf04a1a2b8340f915fef"
uuid = "621f4979-c628-5d54-868e-fcf4e3e8185c"
version = "1.5.0"
weakdeps = ["ChainRulesCore", "Test"]

    [deps.AbstractFFTs.extensions]
    AbstractFFTsChainRulesCoreExt = "ChainRulesCore"
    AbstractFFTsTestExt = "Test"

[[deps.AbstractPlutoDingetjes]]
deps = ["Pkg"]
git-tree-sha1 = "6e1d2a35f2f90a4bc7c2ed98079b2ba09c35b83a"
uuid = "6e696c72-6542-2067-7265-42206c756150"
version = "1.3.2"

[[deps.Adapt]]
deps = ["LinearAlgebra", "Requires"]
git-tree-sha1 = "50c3c56a52972d78e8be9fd135bfb91c9574c140"
uuid = "79e6a3ab-5dfb-504d-930d-738a2a938a0e"
version = "4.1.1"
weakdeps = ["StaticArrays"]

    [deps.Adapt.extensions]
    AdaptStaticArraysExt = "StaticArrays"

[[deps.AliasTables]]
deps = ["PtrArrays", "Random"]
git-tree-sha1 = "9876e1e164b144ca45e9e3198d0b689cadfed9ff"
uuid = "66dad0bd-aa9a-41b7-9441-69ab47430ed8"
version = "1.1.3"

[[deps.ArgTools]]
uuid = "0dad84c5-d112-42e6-8d28-ef12dabb789f"
version = "1.1.2"

[[deps.Arpack]]
deps = ["Arpack_jll", "Libdl", "LinearAlgebra", "Logging"]
git-tree-sha1 = "9b9b347613394885fd1c8c7729bfc60528faa436"
uuid = "7d9fca2a-8960-54d3-9f78-7d1dccf2cb97"
version = "0.5.4"

[[deps.Arpack_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "JLLWrappers", "Libdl", "OpenBLAS_jll", "Pkg"]
git-tree-sha1 = "5ba6c757e8feccf03a1554dfaf3e26b3cfc7fd5e"
uuid = "68821587-b530-5797-8361-c406ea357684"
version = "3.5.1+1"

[[deps.Artifacts]]
uuid = "56f22d72-fd6d-98f1-02f0-08ddc0907c33"
version = "1.11.0"

[[deps.AxisAlgorithms]]
deps = ["LinearAlgebra", "Random", "SparseArrays", "WoodburyMatrices"]
git-tree-sha1 = "01b8ccb13d68535d73d2b0c23e39bd23155fb712"
uuid = "13072b0f-2c55-5437-9ae7-d433b7a33950"
version = "1.1.0"

[[deps.Base64]]
uuid = "2a0f44e3-6c83-55bd-87e4-b1978d98bd5f"
version = "1.11.0"

[[deps.BitFlags]]
git-tree-sha1 = "0691e34b3bb8be9307330f88d1a3c3f25466c24d"
uuid = "d1d4a3ce-64b1-5f1a-9ba4-7e7e69966f35"
version = "0.1.9"

[[deps.Bzip2_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg"]
git-tree-sha1 = "8873e196c2eb87962a2048b3b8e08946535864a1"
uuid = "6e34b625-4abd-537c-b88f-471c36dfa7a0"
version = "1.0.8+2"

[[deps.CSV]]
deps = ["CodecZlib", "Dates", "FilePathsBase", "InlineStrings", "Mmap", "Parsers", "PooledArrays", "PrecompileTools", "SentinelArrays", "Tables", "Unicode", "WeakRefStrings", "WorkerUtilities"]
git-tree-sha1 = "deddd8725e5e1cc49ee205a1964256043720a6c3"
uuid = "336ed68f-0bac-5ca0-87d4-7b16caf5d00b"
version = "0.10.15"

[[deps.Cairo_jll]]
deps = ["Artifacts", "Bzip2_jll", "CompilerSupportLibraries_jll", "Fontconfig_jll", "FreeType2_jll", "Glib_jll", "JLLWrappers", "LZO_jll", "Libdl", "Pixman_jll", "Xorg_libXext_jll", "Xorg_libXrender_jll", "Zlib_jll", "libpng_jll"]
git-tree-sha1 = "009060c9a6168704143100f36ab08f06c2af4642"
uuid = "83423d85-b0ee-5818-9007-b63ccbeb887a"
version = "1.18.2+1"

[[deps.ChainRulesCore]]
deps = ["Compat", "LinearAlgebra"]
git-tree-sha1 = "3e4b134270b372f2ed4d4d0e936aabaefc1802bc"
uuid = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"
version = "1.25.0"
weakdeps = ["SparseArrays"]

    [deps.ChainRulesCore.extensions]
    ChainRulesCoreSparseArraysExt = "SparseArrays"

[[deps.Clustering]]
deps = ["Distances", "LinearAlgebra", "NearestNeighbors", "Printf", "Random", "SparseArrays", "Statistics", "StatsBase"]
git-tree-sha1 = "9ebb045901e9bbf58767a9f34ff89831ed711aae"
uuid = "aaaa29a8-35af-508c-8bc3-b662a17a0fe5"
version = "0.15.7"

[[deps.CodeTracking]]
deps = ["InteractiveUtils", "UUIDs"]
git-tree-sha1 = "7eee164f122511d3e4e1ebadb7956939ea7e1c77"
uuid = "da1fd8a2-8d9e-5ec2-8556-3022fb5608a2"
version = "1.3.6"

[[deps.CodecZlib]]
deps = ["TranscodingStreams", "Zlib_jll"]
git-tree-sha1 = "bce6804e5e6044c6daab27bb533d1295e4a2e759"
uuid = "944b1d66-785c-5afd-91f1-9de20f533193"
version = "0.7.6"

[[deps.ColorSchemes]]
deps = ["ColorTypes", "ColorVectorSpace", "Colors", "FixedPointNumbers", "PrecompileTools", "Random"]
git-tree-sha1 = "b5278586822443594ff615963b0c09755771b3e0"
uuid = "35d6a980-a343-548e-a6ea-1d62b119f2f4"
version = "3.26.0"

[[deps.ColorTypes]]
deps = ["FixedPointNumbers", "Random"]
git-tree-sha1 = "b10d0b65641d57b8b4d5e234446582de5047050d"
uuid = "3da002f7-5984-5a60-b8a6-cbb66c0b333f"
version = "0.11.5"

[[deps.ColorVectorSpace]]
deps = ["ColorTypes", "FixedPointNumbers", "LinearAlgebra", "SpecialFunctions", "Statistics", "TensorCore"]
git-tree-sha1 = "600cc5508d66b78aae350f7accdb58763ac18589"
uuid = "c3611d14-8923-5661-9e6a-0046d554d3a4"
version = "0.9.10"

[[deps.Colors]]
deps = ["ColorTypes", "FixedPointNumbers", "Reexport"]
git-tree-sha1 = "362a287c3aa50601b0bc359053d5c2468f0e7ce0"
uuid = "5ae59095-9a9b-59fe-a467-6f913c188581"
version = "0.12.11"

[[deps.Compat]]
deps = ["TOML", "UUIDs"]
git-tree-sha1 = "8ae8d32e09f0dcf42a36b90d4e17f5dd2e4c4215"
uuid = "34da2185-b29b-5c13-b0c7-acf172513d20"
version = "4.16.0"
weakdeps = ["Dates", "LinearAlgebra"]

    [deps.Compat.extensions]
    CompatLinearAlgebraExt = "LinearAlgebra"

[[deps.CompilerSupportLibraries_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "e66e0078-7015-5450-92f7-15fbd957f2ae"
version = "1.1.1+0"

[[deps.ConcurrentUtilities]]
deps = ["Serialization", "Sockets"]
git-tree-sha1 = "ea32b83ca4fefa1768dc84e504cc0a94fb1ab8d1"
uuid = "f0e56b4a-5159-44fe-b623-3e5288b988bb"
version = "2.4.2"

[[deps.Contour]]
git-tree-sha1 = "439e35b0b36e2e5881738abc8857bd92ad6ff9a8"
uuid = "d38c429a-6771-53c6-b99e-75d170b6e991"
version = "0.6.3"

[[deps.Crayons]]
git-tree-sha1 = "249fe38abf76d48563e2f4556bebd215aa317e15"
uuid = "a8cc5b0e-0ffa-5ad4-8c14-923d3ee1735f"
version = "4.1.1"

[[deps.DataAPI]]
git-tree-sha1 = "abe83f3a2f1b857aac70ef8b269080af17764bbe"
uuid = "9a962f9c-6df0-11e9-0e5d-c546b8b5ee8a"
version = "1.16.0"

[[deps.DataFrames]]
deps = ["Compat", "DataAPI", "DataStructures", "Future", "InlineStrings", "InvertedIndices", "IteratorInterfaceExtensions", "LinearAlgebra", "Markdown", "Missings", "PooledArrays", "PrecompileTools", "PrettyTables", "Printf", "Random", "Reexport", "SentinelArrays", "SortingAlgorithms", "Statistics", "TableTraits", "Tables", "Unicode"]
git-tree-sha1 = "fb61b4812c49343d7ef0b533ba982c46021938a6"
uuid = "a93c6f00-e57d-5684-b7b6-d8193f3e46c0"
version = "1.7.0"

[[deps.DataStructures]]
deps = ["Compat", "InteractiveUtils", "OrderedCollections"]
git-tree-sha1 = "1d0a14036acb104d9e89698bd408f63ab58cdc82"
uuid = "864edb3b-99cc-5e75-8d2d-829cb0a9cfe8"
version = "0.18.20"

[[deps.DataValueInterfaces]]
git-tree-sha1 = "bfc1187b79289637fa0ef6d4436ebdfe6905cbd6"
uuid = "e2d170a0-9d28-54be-80f0-106bbe20a464"
version = "1.0.0"

[[deps.Dates]]
deps = ["Printf"]
uuid = "ade2ca70-3891-5945-98fb-dc099432e06a"
version = "1.11.0"

[[deps.Dbus_jll]]
deps = ["Artifacts", "Expat_jll", "JLLWrappers", "Libdl"]
git-tree-sha1 = "fc173b380865f70627d7dd1190dc2fce6cc105af"
uuid = "ee1fde0b-3d02-5ea6-8484-8dfef6360eab"
version = "1.14.10+0"

[[deps.DelimitedFiles]]
deps = ["Mmap"]
git-tree-sha1 = "9e2f36d3c96a820c678f2f1f1782582fcf685bae"
uuid = "8bb1440f-4735-579b-a4ab-409b98df4dab"
version = "1.9.1"

[[deps.Distances]]
deps = ["LinearAlgebra", "Statistics", "StatsAPI"]
git-tree-sha1 = "c7e3a542b999843086e2f29dac96a618c105be1d"
uuid = "b4f34e82-e78d-54a5-968a-f98e89d6e8f7"
version = "0.10.12"
weakdeps = ["ChainRulesCore", "SparseArrays"]

    [deps.Distances.extensions]
    DistancesChainRulesCoreExt = "ChainRulesCore"
    DistancesSparseArraysExt = "SparseArrays"

[[deps.Distributed]]
deps = ["Random", "Serialization", "Sockets"]
uuid = "8ba89e20-285c-5b6f-9357-94700520ee1b"
version = "1.11.0"

[[deps.Distributions]]
deps = ["AliasTables", "FillArrays", "LinearAlgebra", "PDMats", "Printf", "QuadGK", "Random", "SpecialFunctions", "Statistics", "StatsAPI", "StatsBase", "StatsFuns"]
git-tree-sha1 = "3101c32aab536e7a27b1763c0797dba151b899ad"
uuid = "31c24e10-a181-5473-b8eb-7969acd0382f"
version = "0.25.113"

    [deps.Distributions.extensions]
    DistributionsChainRulesCoreExt = "ChainRulesCore"
    DistributionsDensityInterfaceExt = "DensityInterface"
    DistributionsTestExt = "Test"

    [deps.Distributions.weakdeps]
    ChainRulesCore = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"
    DensityInterface = "b429d917-457f-4dbc-8f4c-0cc954292b1d"
    Test = "8dfed614-e22c-5e08-85e1-65c5234f0b40"

[[deps.DocStringExtensions]]
deps = ["LibGit2"]
git-tree-sha1 = "2fb1e02f2b635d0845df5d7c167fec4dd739b00d"
uuid = "ffbed154-4ef7-542d-bbb7-c09d3a79fcae"
version = "0.9.3"

[[deps.Downloads]]
deps = ["ArgTools", "FileWatching", "LibCURL", "NetworkOptions"]
uuid = "f43a241f-c20a-4ad4-852c-f6b1247861c6"
version = "1.6.0"

[[deps.EpollShim_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "8e9441ee83492030ace98f9789a654a6d0b1f643"
uuid = "2702e6a9-849d-5ed8-8c21-79e8b8f9ee43"
version = "0.0.20230411+0"

[[deps.ExceptionUnwrapping]]
deps = ["Test"]
git-tree-sha1 = "d36f682e590a83d63d1c7dbd287573764682d12a"
uuid = "460bff9d-24e4-43bc-9d9f-a8973cb893f4"
version = "0.1.11"

[[deps.Expat_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "cc5231d52eb1771251fbd37171dbc408bcc8a1b6"
uuid = "2e619515-83b5-522b-bb60-26c02a35a201"
version = "2.6.4+0"

[[deps.FFMPEG]]
deps = ["FFMPEG_jll"]
git-tree-sha1 = "53ebe7511fa11d33bec688a9178fac4e49eeee00"
uuid = "c87230d0-a227-11e9-1b43-d7ebe4e7570a"
version = "0.4.2"

[[deps.FFMPEG_jll]]
deps = ["Artifacts", "Bzip2_jll", "FreeType2_jll", "FriBidi_jll", "JLLWrappers", "LAME_jll", "Libdl", "Ogg_jll", "OpenSSL_jll", "Opus_jll", "PCRE2_jll", "Pkg", "Zlib_jll", "libaom_jll", "libass_jll", "libfdk_aac_jll", "libvorbis_jll", "x264_jll", "x265_jll"]
git-tree-sha1 = "74faea50c1d007c85837327f6775bea60b5492dd"
uuid = "b22a6f82-2f65-5046-a5b2-351ab43fb4e5"
version = "4.4.2+2"

[[deps.FFTW]]
deps = ["AbstractFFTs", "FFTW_jll", "LinearAlgebra", "MKL_jll", "Preferences", "Reexport"]
git-tree-sha1 = "4820348781ae578893311153d69049a93d05f39d"
uuid = "7a1cc6ca-52ef-59f5-83cd-3a7055c09341"
version = "1.8.0"

[[deps.FFTW_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg"]
git-tree-sha1 = "4d81ed14783ec49ce9f2e168208a12ce1815aa25"
uuid = "f5851436-0d7a-5f13-b9de-f02708fd171a"
version = "3.3.10+1"

[[deps.FilePathsBase]]
deps = ["Compat", "Dates"]
git-tree-sha1 = "7878ff7172a8e6beedd1dea14bd27c3c6340d361"
uuid = "48062228-2e41-5def-b9a4-89aafe57970f"
version = "0.9.22"
weakdeps = ["Mmap", "Test"]

    [deps.FilePathsBase.extensions]
    FilePathsBaseMmapExt = "Mmap"
    FilePathsBaseTestExt = "Test"

[[deps.FileWatching]]
uuid = "7b1f6079-737a-58dc-b8bc-7a2ca5c1b5ee"
version = "1.11.0"

[[deps.FillArrays]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "6a70198746448456524cb442b8af316927ff3e1a"
uuid = "1a297f60-69ca-5386-bcde-b61e274b549b"
version = "1.13.0"
weakdeps = ["PDMats", "SparseArrays", "Statistics"]

    [deps.FillArrays.extensions]
    FillArraysPDMatsExt = "PDMats"
    FillArraysSparseArraysExt = "SparseArrays"
    FillArraysStatisticsExt = "Statistics"

[[deps.FixedPointNumbers]]
deps = ["Statistics"]
git-tree-sha1 = "05882d6995ae5c12bb5f36dd2ed3f61c98cbb172"
uuid = "53c48c17-4a7d-5ca2-90c5-79b7896eea93"
version = "0.8.5"

[[deps.Fontconfig_jll]]
deps = ["Artifacts", "Bzip2_jll", "Expat_jll", "FreeType2_jll", "JLLWrappers", "Libdl", "Libuuid_jll", "Zlib_jll"]
git-tree-sha1 = "db16beca600632c95fc8aca29890d83788dd8b23"
uuid = "a3f928ae-7b40-5064-980b-68af3947d34b"
version = "2.13.96+0"

[[deps.Formatting]]
deps = ["Logging", "Printf"]
git-tree-sha1 = "fb409abab2caf118986fc597ba84b50cbaf00b87"
uuid = "59287772-0a20-5a39-b81b-1366585eb4c0"
version = "0.4.3"

[[deps.FreeType2_jll]]
deps = ["Artifacts", "Bzip2_jll", "JLLWrappers", "Libdl", "Zlib_jll"]
git-tree-sha1 = "786e968a8d2fb167f2e4880baba62e0e26bd8e4e"
uuid = "d7e528f0-a631-5988-bf34-fe36492bcfd7"
version = "2.13.3+1"

[[deps.FriBidi_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "1ed150b39aebcc805c26b93a8d0122c940f64ce2"
uuid = "559328eb-81f9-559d-9380-de523a88c83c"
version = "1.0.14+0"

[[deps.Future]]
deps = ["Random"]
uuid = "9fa8497b-333b-5362-9e8d-4d0656e87820"
version = "1.11.0"

[[deps.GLFW_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Libglvnd_jll", "Xorg_libXcursor_jll", "Xorg_libXi_jll", "Xorg_libXinerama_jll", "Xorg_libXrandr_jll", "libdecor_jll", "xkbcommon_jll"]
git-tree-sha1 = "532f9126ad901533af1d4f5c198867227a7bb077"
uuid = "0656b61e-2033-5cc2-a64a-77c0f6c09b89"
version = "3.4.0+1"

[[deps.GR]]
deps = ["Base64", "DelimitedFiles", "GR_jll", "HTTP", "JSON", "Libdl", "LinearAlgebra", "Pkg", "Printf", "Random", "RelocatableFolders", "Serialization", "Sockets", "Test", "UUIDs"]
git-tree-sha1 = "cf0a9940f250dc3cb6cc6c6821b4bf8a4286cf9c"
uuid = "28b8d3ca-fb5f-59d9-8090-bfdbd6d07a71"
version = "0.66.2"

[[deps.GR_jll]]
deps = ["Artifacts", "Bzip2_jll", "Cairo_jll", "FFMPEG_jll", "Fontconfig_jll", "GLFW_jll", "JLLWrappers", "JpegTurbo_jll", "Libdl", "Libtiff_jll", "Pixman_jll", "Pkg", "Qt5Base_jll", "Zlib_jll", "libpng_jll"]
git-tree-sha1 = "bc9f7725571ddb4ab2c4bc74fa397c1c5ad08943"
uuid = "d2c73de3-f751-5644-a686-071e5b155ba9"
version = "0.69.1+0"

[[deps.Gettext_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "JLLWrappers", "Libdl", "Libiconv_jll", "Pkg", "XML2_jll"]
git-tree-sha1 = "9b02998aba7bf074d14de89f9d37ca24a1a0b046"
uuid = "78b55507-aeef-58d4-861c-77aaff3498b1"
version = "0.21.0+0"

[[deps.Glib_jll]]
deps = ["Artifacts", "Gettext_jll", "JLLWrappers", "Libdl", "Libffi_jll", "Libiconv_jll", "Libmount_jll", "PCRE2_jll", "Zlib_jll"]
git-tree-sha1 = "b36c7e110080ae48fdef61b0c31e6b17ada23b33"
uuid = "7746bdde-850d-59dc-9ae8-88ece973131d"
version = "2.82.2+0"

[[deps.Graphite2_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg"]
git-tree-sha1 = "01979f9b37367603e2848ea225918a3b3861b606"
uuid = "3b182d85-2403-5c21-9c21-1e1f0cc25472"
version = "1.3.14+1"

[[deps.Grisu]]
git-tree-sha1 = "53bb909d1151e57e2484c3d1b53e19552b887fb2"
uuid = "42e2da0e-8278-4e71-bc24-59509adca0fe"
version = "1.0.2"

[[deps.HTTP]]
deps = ["Base64", "CodecZlib", "ConcurrentUtilities", "Dates", "ExceptionUnwrapping", "Logging", "LoggingExtras", "MbedTLS", "NetworkOptions", "OpenSSL", "PrecompileTools", "Random", "SimpleBufferStream", "Sockets", "URIs", "UUIDs"]
git-tree-sha1 = "ae350b8225575cc3ea385d4131c81594f86dfe4f"
uuid = "cd3eb016-35fb-5094-929b-558a96fad6f3"
version = "1.10.12"

[[deps.HarfBuzz_jll]]
deps = ["Artifacts", "Cairo_jll", "Fontconfig_jll", "FreeType2_jll", "Glib_jll", "Graphite2_jll", "JLLWrappers", "Libdl", "Libffi_jll"]
git-tree-sha1 = "401e4f3f30f43af2c8478fc008da50096ea5240f"
uuid = "2e76f6c2-a576-52d4-95c1-20adfe4de566"
version = "8.3.1+0"

[[deps.HypergeometricFunctions]]
deps = ["LinearAlgebra", "OpenLibm_jll", "SpecialFunctions"]
git-tree-sha1 = "b1c2585431c382e3fe5805874bda6aea90a95de9"
uuid = "34004b35-14d8-5ef3-9330-4cdb6864b03a"
version = "0.3.25"

[[deps.Hyperscript]]
deps = ["Test"]
git-tree-sha1 = "179267cfa5e712760cd43dcae385d7ea90cc25a4"
uuid = "47d2ed2b-36de-50cf-bf87-49c2cf4b8b91"
version = "0.0.5"

[[deps.HypertextLiteral]]
deps = ["Tricks"]
git-tree-sha1 = "7134810b1afce04bbc1045ca1985fbe81ce17653"
uuid = "ac1192a8-f4b3-4bfe-ba22-af5b92cd3ab2"
version = "0.9.5"

[[deps.IOCapture]]
deps = ["Logging", "Random"]
git-tree-sha1 = "b6d6bfdd7ce25b0f9b2f6b3dd56b2673a66c8770"
uuid = "b5f81e59-6552-4d32-b1f0-c071b021bf89"
version = "0.2.5"

[[deps.InlineStrings]]
git-tree-sha1 = "45521d31238e87ee9f9732561bfee12d4eebd52d"
uuid = "842dd82b-1e85-43dc-bf29-5d0ee9dffc48"
version = "1.4.2"

    [deps.InlineStrings.extensions]
    ArrowTypesExt = "ArrowTypes"
    ParsersExt = "Parsers"

    [deps.InlineStrings.weakdeps]
    ArrowTypes = "31f734f8-188a-4ce0-8406-c8a06bd891cd"
    Parsers = "69de0a69-1ddd-5017-9359-2bf0b02dc9f0"

[[deps.IntelOpenMP_jll]]
deps = ["Artifacts", "JLLWrappers", "LazyArtifacts", "Libdl"]
git-tree-sha1 = "10bd689145d2c3b2a9844005d01087cc1194e79e"
uuid = "1d5cc7b8-4909-519e-a0f8-d0f5ad9712d0"
version = "2024.2.1+0"

[[deps.InteractiveUtils]]
deps = ["Markdown"]
uuid = "b77e0a4c-d291-57a0-90e8-8db25a27a240"
version = "1.11.0"

[[deps.Interpolations]]
deps = ["Adapt", "AxisAlgorithms", "ChainRulesCore", "LinearAlgebra", "OffsetArrays", "Random", "Ratios", "Requires", "SharedArrays", "SparseArrays", "StaticArrays", "WoodburyMatrices"]
git-tree-sha1 = "88a101217d7cb38a7b481ccd50d21876e1d1b0e0"
uuid = "a98d9a8b-a2ab-59e6-89dd-64a1c18fca59"
version = "0.15.1"

    [deps.Interpolations.extensions]
    InterpolationsUnitfulExt = "Unitful"

    [deps.Interpolations.weakdeps]
    Unitful = "1986cc42-f94f-5a68-af5c-568840ba703d"

[[deps.InvertedIndices]]
git-tree-sha1 = "0dc7b50b8d436461be01300fd8cd45aa0274b038"
uuid = "41ab1584-1d38-5bbf-9106-f11c6c58b48f"
version = "1.3.0"

[[deps.IrrationalConstants]]
git-tree-sha1 = "630b497eafcc20001bba38a4651b327dcfc491d2"
uuid = "92d709cd-6900-40b7-9082-c6be49f344b6"
version = "0.2.2"

[[deps.IteratorInterfaceExtensions]]
git-tree-sha1 = "a3f24677c21f5bbe9d2a714f95dcd58337fb2856"
uuid = "82899510-4779-5014-852e-03e436cf321d"
version = "1.0.0"

[[deps.JLLWrappers]]
deps = ["Artifacts", "Preferences"]
git-tree-sha1 = "be3dc50a92e5a386872a493a10050136d4703f9b"
uuid = "692b3bcd-3c85-4b1f-b108-f13ce0eb3210"
version = "1.6.1"

[[deps.JSON]]
deps = ["Dates", "Mmap", "Parsers", "Unicode"]
git-tree-sha1 = "31e996f0a15c7b280ba9f76636b3ff9e2ae58c9a"
uuid = "682c06a0-de6a-54ab-a142-c8b1cf79cde6"
version = "0.21.4"

[[deps.JpegTurbo_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "25ee0be4d43d0269027024d75a24c24d6c6e590c"
uuid = "aacddb02-875f-59d6-b918-886e6ef4fbf8"
version = "3.0.4+0"

[[deps.JuliaInterpreter]]
deps = ["CodeTracking", "InteractiveUtils", "Random", "UUIDs"]
git-tree-sha1 = "10da5154188682e5c0726823c2b5125957ec3778"
uuid = "aa1ae85d-cabe-5617-a682-6adf51b2e16a"
version = "0.9.38"

[[deps.KernelDensity]]
deps = ["Distributions", "DocStringExtensions", "FFTW", "Interpolations", "StatsBase"]
git-tree-sha1 = "7d703202e65efa1369de1279c162b915e245eed1"
uuid = "5ab0869b-81aa-558d-bb23-cbf5423bbe9b"
version = "0.6.9"

[[deps.LAME_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "170b660facf5df5de098d866564877e119141cbd"
uuid = "c1c5ebd0-6772-5130-a774-d5fcae4a789d"
version = "3.100.2+0"

[[deps.LERC_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg"]
git-tree-sha1 = "bf36f528eec6634efc60d7ec062008f171071434"
uuid = "88015f11-f218-50d7-93a8-a6af411a945d"
version = "3.0.0+1"

[[deps.LLVMOpenMP_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "78211fb6cbc872f77cad3fc0b6cf647d923f4929"
uuid = "1d63c593-3942-5779-bab2-d838dc0a180e"
version = "18.1.7+0"

[[deps.LZO_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "854a9c268c43b77b0a27f22d7fab8d33cdb3a731"
uuid = "dd4b983a-f0e5-5f8d-a1b7-129d4a5fb1ac"
version = "2.10.2+1"

[[deps.LaTeXStrings]]
git-tree-sha1 = "dda21b8cbd6a6c40d9d02a73230f9d70fed6918c"
uuid = "b964fa9f-0449-5b57-a5c2-d3ea65f4040f"
version = "1.4.0"

[[deps.Latexify]]
deps = ["Formatting", "InteractiveUtils", "LaTeXStrings", "MacroTools", "Markdown", "OrderedCollections", "Printf", "Requires"]
git-tree-sha1 = "8c57307b5d9bb3be1ff2da469063628631d4d51e"
uuid = "23fbe1c1-3f47-55db-b15f-69d7ec21a316"
version = "0.15.21"

    [deps.Latexify.extensions]
    DataFramesExt = "DataFrames"
    DiffEqBiologicalExt = "DiffEqBiological"
    ParameterizedFunctionsExt = "DiffEqBase"
    SymEngineExt = "SymEngine"

    [deps.Latexify.weakdeps]
    DataFrames = "a93c6f00-e57d-5684-b7b6-d8193f3e46c0"
    DiffEqBase = "2b5f629d-d688-5b77-993f-72d75c75574e"
    DiffEqBiological = "eb300fae-53e8-50a0-950c-e21f52c2b7e0"
    SymEngine = "123dc426-2d89-5057-bbad-38513e3affd8"

[[deps.LazyArtifacts]]
deps = ["Artifacts", "Pkg"]
uuid = "4af54fe1-eca0-43a8-85a7-787d91b784e3"
version = "1.11.0"

[[deps.LibCURL]]
deps = ["LibCURL_jll", "MozillaCACerts_jll"]
uuid = "b27032c2-a3e7-50c8-80cd-2d36dbcbfd21"
version = "0.6.4"

[[deps.LibCURL_jll]]
deps = ["Artifacts", "LibSSH2_jll", "Libdl", "MbedTLS_jll", "Zlib_jll", "nghttp2_jll"]
uuid = "deac9b47-8bc7-5906-a0fe-35ac56dc84c0"
version = "8.6.0+0"

[[deps.LibGit2]]
deps = ["Base64", "LibGit2_jll", "NetworkOptions", "Printf", "SHA"]
uuid = "76f85450-5226-5b5a-8eaa-529ad045b433"
version = "1.11.0"

[[deps.LibGit2_jll]]
deps = ["Artifacts", "LibSSH2_jll", "Libdl", "MbedTLS_jll"]
uuid = "e37daf67-58a4-590a-8e99-b0245dd2ffc5"
version = "1.7.2+0"

[[deps.LibSSH2_jll]]
deps = ["Artifacts", "Libdl", "MbedTLS_jll"]
uuid = "29816b5a-b9ab-546f-933c-edad1886dfa8"
version = "1.11.0+1"

[[deps.Libdl]]
uuid = "8f399da3-3557-5675-b5ff-fb832c97cbdb"
version = "1.11.0"

[[deps.Libffi_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg"]
git-tree-sha1 = "0b4a5d71f3e5200a7dff793393e09dfc2d874290"
uuid = "e9f186c6-92d2-5b65-8a66-fee21dc1b490"
version = "3.2.2+1"

[[deps.Libgcrypt_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Libgpg_error_jll"]
git-tree-sha1 = "8be878062e0ffa2c3f67bb58a595375eda5de80b"
uuid = "d4300ac3-e22c-5743-9152-c294e39db1e4"
version = "1.11.0+0"

[[deps.Libglvnd_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libX11_jll", "Xorg_libXext_jll"]
git-tree-sha1 = "ff3b4b9d35de638936a525ecd36e86a8bb919d11"
uuid = "7e76a0d4-f3c7-5321-8279-8d96eeed0f29"
version = "1.7.0+0"

[[deps.Libgpg_error_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "c6ce1e19f3aec9b59186bdf06cdf3c4fc5f5f3e6"
uuid = "7add5ba3-2f88-524e-9cd5-f83b8a55f7b8"
version = "1.50.0+0"

[[deps.Libiconv_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "61dfdba58e585066d8bce214c5a51eaa0539f269"
uuid = "94ce4f54-9a6c-5748-9c1c-f9c7231a4531"
version = "1.17.0+1"

[[deps.Libmount_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "84eef7acd508ee5b3e956a2ae51b05024181dee0"
uuid = "4b2f31a3-9ecc-558c-b454-b3730dcb73e9"
version = "2.40.2+0"

[[deps.Libtiff_jll]]
deps = ["Artifacts", "JLLWrappers", "JpegTurbo_jll", "LERC_jll", "Libdl", "Pkg", "Zlib_jll", "Zstd_jll"]
git-tree-sha1 = "3eb79b0ca5764d4799c06699573fd8f533259713"
uuid = "89763e89-9b03-5906-acba-b20f662cd828"
version = "4.4.0+0"

[[deps.Libuuid_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "edbf5309f9ddf1cab25afc344b1e8150b7c832f9"
uuid = "38a345b3-de98-5d2b-a5d3-14cd9215e700"
version = "2.40.2+0"

[[deps.LinearAlgebra]]
deps = ["Libdl", "OpenBLAS_jll", "libblastrampoline_jll"]
uuid = "37e2e46d-f89d-539d-b4ee-838fcccc9c8e"
version = "1.11.0"

[[deps.LogExpFunctions]]
deps = ["DocStringExtensions", "IrrationalConstants", "LinearAlgebra"]
git-tree-sha1 = "a2d09619db4e765091ee5c6ffe8872849de0feea"
uuid = "2ab3a3ac-af41-5b50-aa03-7779005ae688"
version = "0.3.28"

    [deps.LogExpFunctions.extensions]
    LogExpFunctionsChainRulesCoreExt = "ChainRulesCore"
    LogExpFunctionsChangesOfVariablesExt = "ChangesOfVariables"
    LogExpFunctionsInverseFunctionsExt = "InverseFunctions"

    [deps.LogExpFunctions.weakdeps]
    ChainRulesCore = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"
    ChangesOfVariables = "9e997f8a-9a97-42d5-a9f1-ce6bfc15e2c0"
    InverseFunctions = "3587e190-3f89-42d0-90ee-14403ec27112"

[[deps.Logging]]
uuid = "56ddb016-857b-54e1-b83d-db4d58db5568"
version = "1.11.0"

[[deps.LoggingExtras]]
deps = ["Dates", "Logging"]
git-tree-sha1 = "f02b56007b064fbfddb4c9cd60161b6dd0f40df3"
uuid = "e6f89c97-d47a-5376-807f-9c37f3926c36"
version = "1.1.0"

[[deps.LoweredCodeUtils]]
deps = ["JuliaInterpreter"]
git-tree-sha1 = "688d6d9e098109051ae33d126fcfc88c4ce4a021"
uuid = "6f1432cf-f94c-5a45-995e-cdbf5db27b0b"
version = "3.1.0"

[[deps.MIMEs]]
git-tree-sha1 = "65f28ad4b594aebe22157d6fac869786a255b7eb"
uuid = "6c6e2e6c-3030-632d-7369-2d6c69616d65"
version = "0.1.4"

[[deps.MKL_jll]]
deps = ["Artifacts", "IntelOpenMP_jll", "JLLWrappers", "LazyArtifacts", "Libdl", "oneTBB_jll"]
git-tree-sha1 = "f046ccd0c6db2832a9f639e2c669c6fe867e5f4f"
uuid = "856f044c-d86e-5d09-b602-aeab76dc8ba7"
version = "2024.2.0+0"

[[deps.MacroTools]]
deps = ["Markdown", "Random"]
git-tree-sha1 = "2fa9ee3e63fd3a4f7a9a4f4744a52f4856de82df"
uuid = "1914dd2f-81c6-5fcd-8719-6d5c9610ff09"
version = "0.5.13"

[[deps.Markdown]]
deps = ["Base64"]
uuid = "d6f4376e-aef5-505a-96c1-9c027394607a"
version = "1.11.0"

[[deps.MbedTLS]]
deps = ["Dates", "MbedTLS_jll", "MozillaCACerts_jll", "NetworkOptions", "Random", "Sockets"]
git-tree-sha1 = "c067a280ddc25f196b5e7df3877c6b226d390aaf"
uuid = "739be429-bea8-5141-9913-cc70e7f3736d"
version = "1.1.9"

[[deps.MbedTLS_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "c8ffd9c3-330d-5841-b78e-0817d7145fa1"
version = "2.28.6+0"

[[deps.Measures]]
git-tree-sha1 = "c13304c81eec1ed3af7fc20e75fb6b26092a1102"
uuid = "442fdcdd-2543-5da2-b0f3-8c86c306513e"
version = "0.3.2"

[[deps.Missings]]
deps = ["DataAPI"]
git-tree-sha1 = "ec4f7fbeab05d7747bdf98eb74d130a2a2ed298d"
uuid = "e1d29d7a-bbdc-5cf2-9ac0-f12de2c33e28"
version = "1.2.0"

[[deps.Mmap]]
uuid = "a63ad114-7e13-5084-954f-fe012c677804"
version = "1.11.0"

[[deps.MozillaCACerts_jll]]
uuid = "14a3606d-f60d-562e-9121-12d972cd8159"
version = "2023.12.12"

[[deps.MultivariateStats]]
deps = ["Arpack", "Distributions", "LinearAlgebra", "SparseArrays", "Statistics", "StatsAPI", "StatsBase"]
git-tree-sha1 = "816620e3aac93e5b5359e4fdaf23ca4525b00ddf"
uuid = "6f286f6a-111f-5878-ab1e-185364afe411"
version = "0.10.3"

[[deps.NaNMath]]
deps = ["OpenLibm_jll"]
git-tree-sha1 = "0877504529a3e5c3343c6f8b4c0381e57e4387e4"
uuid = "77ba4419-2d1f-58cd-9bb1-8ffee604a2e3"
version = "1.0.2"

[[deps.NearestNeighbors]]
deps = ["Distances", "StaticArrays"]
git-tree-sha1 = "8a3271d8309285f4db73b4f662b1b290c715e85e"
uuid = "b8a86587-4115-5ab1-83bc-aa920d37bbce"
version = "0.4.21"

[[deps.NetworkOptions]]
uuid = "ca575930-c2e3-43a9-ace4-1e988b2c1908"
version = "1.2.0"

[[deps.Observables]]
git-tree-sha1 = "7438a59546cf62428fc9d1bc94729146d37a7225"
uuid = "510215fc-4207-5dde-b226-833fc4488ee2"
version = "0.5.5"

[[deps.OffsetArrays]]
git-tree-sha1 = "1a27764e945a152f7ca7efa04de513d473e9542e"
uuid = "6fe1bfb0-de20-5000-8ca7-80f57d26f881"
version = "1.14.1"
weakdeps = ["Adapt"]

    [deps.OffsetArrays.extensions]
    OffsetArraysAdaptExt = "Adapt"

[[deps.Ogg_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg"]
git-tree-sha1 = "887579a3eb005446d514ab7aeac5d1d027658b8f"
uuid = "e7412a2a-1a6e-54c0-be00-318e2571c051"
version = "1.3.5+1"

[[deps.OpenBLAS_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Libdl"]
uuid = "4536629a-c528-5b80-bd46-f80d51c5b363"
version = "0.3.27+1"

[[deps.OpenLibm_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "05823500-19ac-5b8b-9628-191a04bc5112"
version = "0.8.1+2"

[[deps.OpenSSL]]
deps = ["BitFlags", "Dates", "MozillaCACerts_jll", "OpenSSL_jll", "Sockets"]
git-tree-sha1 = "38cb508d080d21dc1128f7fb04f20387ed4c0af4"
uuid = "4d8831e6-92b7-49fb-bdf8-b643e874388c"
version = "1.4.3"

[[deps.OpenSSL_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "ad31332567b189f508a3ea8957a2640b1147ab00"
uuid = "458c3c95-2e84-50aa-8efc-19380b2a3a95"
version = "1.1.23+1"

[[deps.OpenSpecFun_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "JLLWrappers", "Libdl", "Pkg"]
git-tree-sha1 = "13652491f6856acfd2db29360e1bbcd4565d04f1"
uuid = "efe28fd5-8261-553b-a9e1-b2916fc3738e"
version = "0.5.5+0"

[[deps.Opus_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "6703a85cb3781bd5909d48730a67205f3f31a575"
uuid = "91d4177d-7536-5919-b921-800302f37372"
version = "1.3.3+0"

[[deps.OrderedCollections]]
git-tree-sha1 = "12f1439c4f986bb868acda6ea33ebc78e19b95ad"
uuid = "bac558e1-5e72-5ebc-8fee-abe8a469f55d"
version = "1.7.0"

[[deps.PCRE2_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "efcefdf7-47ab-520b-bdef-62a2eaa19f15"
version = "10.42.0+1"

[[deps.PDMats]]
deps = ["LinearAlgebra", "SparseArrays", "SuiteSparse"]
git-tree-sha1 = "949347156c25054de2db3b166c52ac4728cbad65"
uuid = "90014a1f-27ba-587c-ab20-58faa44d9150"
version = "0.11.31"

[[deps.Pango_jll]]
deps = ["Artifacts", "Cairo_jll", "Fontconfig_jll", "FreeType2_jll", "FriBidi_jll", "Glib_jll", "HarfBuzz_jll", "JLLWrappers", "Libdl"]
git-tree-sha1 = "e127b609fb9ecba6f201ba7ab753d5a605d53801"
uuid = "36c8627f-9965-5494-a995-c6b170f724f3"
version = "1.54.1+0"

[[deps.Parsers]]
deps = ["Dates", "PrecompileTools", "UUIDs"]
git-tree-sha1 = "8489905bcdbcfac64d1daa51ca07c0d8f0283821"
uuid = "69de0a69-1ddd-5017-9359-2bf0b02dc9f0"
version = "2.8.1"

[[deps.Pixman_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "JLLWrappers", "LLVMOpenMP_jll", "Libdl"]
git-tree-sha1 = "35621f10a7531bc8fa58f74610b1bfb70a3cfc6b"
uuid = "30392449-352a-5448-841d-b1acce4e97dc"
version = "0.43.4+0"

[[deps.Pkg]]
deps = ["Artifacts", "Dates", "Downloads", "FileWatching", "LibGit2", "Libdl", "Logging", "Markdown", "Printf", "Random", "SHA", "TOML", "Tar", "UUIDs", "p7zip_jll"]
uuid = "44cfe95a-1eb2-52ea-b672-e2afdf69b78f"
version = "1.11.0"
weakdeps = ["REPL"]

    [deps.Pkg.extensions]
    REPLExt = "REPL"

[[deps.PlotThemes]]
deps = ["PlotUtils", "Statistics"]
git-tree-sha1 = "41031ef3a1be6f5bbbf3e8073f210556daeae5ca"
uuid = "ccf2f8ad-2431-5c83-bf29-c5338b663b6a"
version = "3.3.0"

[[deps.PlotUtils]]
deps = ["ColorSchemes", "Colors", "Dates", "PrecompileTools", "Printf", "Random", "Reexport", "StableRNGs", "Statistics"]
git-tree-sha1 = "3ca9a356cd2e113c420f2c13bea19f8d3fb1cb18"
uuid = "995b91a9-d308-5afd-9ec6-746e21dbc043"
version = "1.4.3"

[[deps.Plots]]
deps = ["Base64", "Contour", "Dates", "Downloads", "FFMPEG", "FixedPointNumbers", "GR", "JSON", "LaTeXStrings", "Latexify", "LinearAlgebra", "Measures", "NaNMath", "Pkg", "PlotThemes", "PlotUtils", "Printf", "REPL", "Random", "RecipesBase", "RecipesPipeline", "Reexport", "RelocatableFolders", "Requires", "Scratch", "Showoff", "SparseArrays", "Statistics", "StatsBase", "UUIDs", "UnicodeFun", "Unzip"]
git-tree-sha1 = "6062b3b25ad3c58e817df0747fc51518b9110e5f"
uuid = "91a5bcdd-55d7-5caf-9e0b-520d859cae80"
version = "1.33.0"

[[deps.PlutoHooks]]
deps = ["InteractiveUtils", "Markdown", "UUIDs"]
git-tree-sha1 = "072cdf20c9b0507fdd977d7d246d90030609674b"
uuid = "0ff47ea0-7a50-410d-8455-4348d5de0774"
version = "0.0.5"

[[deps.PlutoLinks]]
deps = ["FileWatching", "InteractiveUtils", "Markdown", "PlutoHooks", "Revise", "UUIDs"]
git-tree-sha1 = "8f5fa7056e6dcfb23ac5211de38e6c03f6367794"
uuid = "0ff47ea0-7a50-410d-8455-4348d5de0420"
version = "0.1.6"

[[deps.PlutoTeachingTools]]
deps = ["Downloads", "HypertextLiteral", "Latexify", "Markdown", "PlutoLinks", "PlutoUI"]
git-tree-sha1 = "8252b5de1f81dc103eb0293523ddf917695adea1"
uuid = "661c6b06-c737-4d37-b85c-46df65de6f69"
version = "0.3.1"

[[deps.PlutoTest]]
deps = ["HypertextLiteral", "InteractiveUtils", "Markdown", "Test"]
git-tree-sha1 = "17aa9b81106e661cffa1c4c36c17ee1c50a86eda"
uuid = "cb4044da-4d16-4ffa-a6a3-8cad7f73ebdc"
version = "0.2.2"

[[deps.PlutoUI]]
deps = ["AbstractPlutoDingetjes", "Base64", "ColorTypes", "Dates", "FixedPointNumbers", "Hyperscript", "HypertextLiteral", "IOCapture", "InteractiveUtils", "JSON", "Logging", "MIMEs", "Markdown", "Random", "Reexport", "URIs", "UUIDs"]
git-tree-sha1 = "eba4810d5e6a01f612b948c9fa94f905b49087b0"
uuid = "7f904dfe-b85e-4ff6-b463-dae2292396a8"
version = "0.7.60"

[[deps.PooledArrays]]
deps = ["DataAPI", "Future"]
git-tree-sha1 = "36d8b4b899628fb92c2749eb488d884a926614d3"
uuid = "2dfb63ee-cc39-5dd5-95bd-886bf059d720"
version = "1.4.3"

[[deps.PrecompileTools]]
deps = ["Preferences"]
git-tree-sha1 = "5aa36f7049a63a1528fe8f7c3f2113413ffd4e1f"
uuid = "aea7be01-6a6a-4083-8856-8a6e6704d82a"
version = "1.2.1"

[[deps.Preferences]]
deps = ["TOML"]
git-tree-sha1 = "9306f6085165d270f7e3db02af26a400d580f5c6"
uuid = "21216c6a-2e73-6563-6e65-726566657250"
version = "1.4.3"

[[deps.PrettyTables]]
deps = ["Crayons", "LaTeXStrings", "Markdown", "PrecompileTools", "Printf", "Reexport", "StringManipulation", "Tables"]
git-tree-sha1 = "1101cd475833706e4d0e7b122218257178f48f34"
uuid = "08abe8d2-0d0c-5749-adfa-8a2ac140af0d"
version = "2.4.0"

[[deps.Printf]]
deps = ["Unicode"]
uuid = "de0858da-6303-5e67-8744-51eddeeeb8d7"
version = "1.11.0"

[[deps.PtrArrays]]
git-tree-sha1 = "77a42d78b6a92df47ab37e177b2deac405e1c88f"
uuid = "43287f4e-b6f4-7ad1-bb20-aadabca52c3d"
version = "1.2.1"

[[deps.Qt5Base_jll]]
deps = ["Artifacts", "CompilerSupportLibraries_jll", "Fontconfig_jll", "Glib_jll", "JLLWrappers", "Libdl", "Libglvnd_jll", "OpenSSL_jll", "Pkg", "Xorg_libXext_jll", "Xorg_libxcb_jll", "Xorg_xcb_util_image_jll", "Xorg_xcb_util_keysyms_jll", "Xorg_xcb_util_renderutil_jll", "Xorg_xcb_util_wm_jll", "Zlib_jll", "xkbcommon_jll"]
git-tree-sha1 = "0c03844e2231e12fda4d0086fd7cbe4098ee8dc5"
uuid = "ea2cea3b-5b76-57ae-a6ef-0a8af62496e1"
version = "5.15.3+2"

[[deps.QuadGK]]
deps = ["DataStructures", "LinearAlgebra"]
git-tree-sha1 = "cda3b045cf9ef07a08ad46731f5a3165e56cf3da"
uuid = "1fd47b50-473d-5c70-9696-f719f8f3bcdc"
version = "2.11.1"

    [deps.QuadGK.extensions]
    QuadGKEnzymeExt = "Enzyme"

    [deps.QuadGK.weakdeps]
    Enzyme = "7da242da-08ed-463a-9acd-ee780be4f1d9"

[[deps.REPL]]
deps = ["InteractiveUtils", "Markdown", "Sockets", "StyledStrings", "Unicode"]
uuid = "3fa0cd96-eef1-5676-8a61-b3b8758bbffb"
version = "1.11.0"

[[deps.Random]]
deps = ["SHA"]
uuid = "9a3f8284-a2c9-5f02-9a11-845980a1fd5c"
version = "1.11.0"

[[deps.Ratios]]
deps = ["Requires"]
git-tree-sha1 = "1342a47bf3260ee108163042310d26f2be5ec90b"
uuid = "c84ed2f1-dad5-54f0-aa8e-dbefe2724439"
version = "0.4.5"
weakdeps = ["FixedPointNumbers"]

    [deps.Ratios.extensions]
    RatiosFixedPointNumbersExt = "FixedPointNumbers"

[[deps.RecipesBase]]
deps = ["PrecompileTools"]
git-tree-sha1 = "5c3d09cc4f31f5fc6af001c250bf1278733100ff"
uuid = "3cdcf5f2-1ef4-517c-9805-6587b60abb01"
version = "1.3.4"

[[deps.RecipesPipeline]]
deps = ["Dates", "NaNMath", "PlotUtils", "PrecompileTools", "RecipesBase"]
git-tree-sha1 = "45cf9fd0ca5839d06ef333c8201714e888486342"
uuid = "01d81517-befc-4cb6-b9ec-a95719d0359c"
version = "0.6.12"

[[deps.Reexport]]
git-tree-sha1 = "45e428421666073eab6f2da5c9d310d99bb12f9b"
uuid = "189a3867-3050-52da-a836-e630ba90ab69"
version = "1.2.2"

[[deps.RelocatableFolders]]
deps = ["SHA", "Scratch"]
git-tree-sha1 = "22c5201127d7b243b9ee1de3b43c408879dff60f"
uuid = "05181044-ff0b-4ac5-8273-598c1e38db00"
version = "0.3.0"

[[deps.Requires]]
deps = ["UUIDs"]
git-tree-sha1 = "838a3a4188e2ded87a4f9f184b4b0d78a1e91cb7"
uuid = "ae029012-a4dd-5104-9daa-d747884805df"
version = "1.3.0"

[[deps.Revise]]
deps = ["CodeTracking", "Distributed", "FileWatching", "JuliaInterpreter", "LibGit2", "LoweredCodeUtils", "OrderedCollections", "REPL", "Requires", "UUIDs", "Unicode"]
git-tree-sha1 = "470f48c9c4ea2170fd4d0f8eb5118327aada22f5"
uuid = "295af30f-e4ad-537b-8983-00126c2a3abe"
version = "3.6.4"

[[deps.Rmath]]
deps = ["Random", "Rmath_jll"]
git-tree-sha1 = "852bd0f55565a9e973fcfee83a84413270224dc4"
uuid = "79098fc4-a85e-5d69-aa6a-4863f24498fa"
version = "0.8.0"

[[deps.Rmath_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "58cdd8fb2201a6267e1db87ff148dd6c1dbd8ad8"
uuid = "f50d1b31-88e8-58de-be2c-1cc44531875f"
version = "0.5.1+0"

[[deps.SHA]]
uuid = "ea8e919c-243c-51af-8825-aaa63cd721ce"
version = "0.7.0"

[[deps.Scratch]]
deps = ["Dates"]
git-tree-sha1 = "3bac05bc7e74a75fd9cba4295cde4045d9fe2386"
uuid = "6c6a2e73-6563-6170-7368-637461726353"
version = "1.2.1"

[[deps.SentinelArrays]]
deps = ["Dates", "Random"]
git-tree-sha1 = "d0553ce4031a081cc42387a9b9c8441b7d99f32d"
uuid = "91c51154-3ec4-41a3-a24f-3f23e20d615c"
version = "1.4.7"

[[deps.Serialization]]
uuid = "9e88b42a-f829-5b0c-bbe9-9e923198166b"
version = "1.11.0"

[[deps.SharedArrays]]
deps = ["Distributed", "Mmap", "Random", "Serialization"]
uuid = "1a1011a3-84de-559e-8e89-a11a2f7dc383"
version = "1.11.0"

[[deps.Showoff]]
deps = ["Dates", "Grisu"]
git-tree-sha1 = "91eddf657aca81df9ae6ceb20b959ae5653ad1de"
uuid = "992d4aef-0814-514b-bc4d-f2e9a6c4116f"
version = "1.0.3"

[[deps.SimpleBufferStream]]
git-tree-sha1 = "f305871d2f381d21527c770d4788c06c097c9bc1"
uuid = "777ac1f9-54b0-4bf8-805c-2214025038e7"
version = "1.2.0"

[[deps.Sockets]]
uuid = "6462fe0b-24de-5631-8697-dd941f90decc"
version = "1.11.0"

[[deps.SortingAlgorithms]]
deps = ["DataStructures"]
git-tree-sha1 = "66e0a8e672a0bdfca2c3f5937efb8538b9ddc085"
uuid = "a2af1166-a08f-5f64-846c-94a0d3cef48c"
version = "1.2.1"

[[deps.SparseArrays]]
deps = ["Libdl", "LinearAlgebra", "Random", "Serialization", "SuiteSparse_jll"]
uuid = "2f01184e-e22b-5df5-ae63-d93ebab69eaf"
version = "1.11.0"

[[deps.SpecialFunctions]]
deps = ["IrrationalConstants", "LogExpFunctions", "OpenLibm_jll", "OpenSpecFun_jll"]
git-tree-sha1 = "2f5d4697f21388cbe1ff299430dd169ef97d7e14"
uuid = "276daf66-3868-5448-9aa4-cd146d93841b"
version = "2.4.0"
weakdeps = ["ChainRulesCore"]

    [deps.SpecialFunctions.extensions]
    SpecialFunctionsChainRulesCoreExt = "ChainRulesCore"

[[deps.StableRNGs]]
deps = ["Random"]
git-tree-sha1 = "83e6cce8324d49dfaf9ef059227f91ed4441a8e5"
uuid = "860ef19b-820b-49d6-a774-d7a799459cd3"
version = "1.0.2"

[[deps.StaticArrays]]
deps = ["LinearAlgebra", "PrecompileTools", "Random", "StaticArraysCore"]
git-tree-sha1 = "777657803913ffc7e8cc20f0fd04b634f871af8f"
uuid = "90137ffa-7385-5640-81b9-e52037218182"
version = "1.9.8"
weakdeps = ["ChainRulesCore", "Statistics"]

    [deps.StaticArrays.extensions]
    StaticArraysChainRulesCoreExt = "ChainRulesCore"
    StaticArraysStatisticsExt = "Statistics"

[[deps.StaticArraysCore]]
git-tree-sha1 = "192954ef1208c7019899fbf8049e717f92959682"
uuid = "1e83bf80-4336-4d27-bf5d-d5a4f845583c"
version = "1.4.3"

[[deps.Statistics]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "ae3bb1eb3bba077cd276bc5cfc337cc65c3075c0"
uuid = "10745b16-79ce-11e8-11f9-7d13ad32a3b2"
version = "1.11.1"
weakdeps = ["SparseArrays"]

    [deps.Statistics.extensions]
    SparseArraysExt = ["SparseArrays"]

[[deps.StatsAPI]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "1ff449ad350c9c4cbc756624d6f8a8c3ef56d3ed"
uuid = "82ae8749-77ed-4fe6-ae5f-f523153014b0"
version = "1.7.0"

[[deps.StatsBase]]
deps = ["DataAPI", "DataStructures", "LinearAlgebra", "LogExpFunctions", "Missings", "Printf", "Random", "SortingAlgorithms", "SparseArrays", "Statistics", "StatsAPI"]
git-tree-sha1 = "d1bf48bfcc554a3761a133fe3a9bb01488e06916"
uuid = "2913bbd2-ae8a-5f71-8c99-4fb6c76f3a91"
version = "0.33.21"

[[deps.StatsFuns]]
deps = ["HypergeometricFunctions", "IrrationalConstants", "LogExpFunctions", "Reexport", "Rmath", "SpecialFunctions"]
git-tree-sha1 = "b423576adc27097764a90e163157bcfc9acf0f46"
uuid = "4c63d2b9-4356-54db-8cca-17b64c39e42c"
version = "1.3.2"

    [deps.StatsFuns.extensions]
    StatsFunsChainRulesCoreExt = "ChainRulesCore"
    StatsFunsInverseFunctionsExt = "InverseFunctions"

    [deps.StatsFuns.weakdeps]
    ChainRulesCore = "d360d2e6-b24c-11e9-a2a3-2a2ae2dbcce4"
    InverseFunctions = "3587e190-3f89-42d0-90ee-14403ec27112"

[[deps.StatsPlots]]
deps = ["AbstractFFTs", "Clustering", "DataStructures", "Distributions", "Interpolations", "KernelDensity", "LinearAlgebra", "MultivariateStats", "NaNMath", "Observables", "Plots", "RecipesBase", "RecipesPipeline", "Reexport", "StatsBase", "TableOperations", "Tables", "Widgets"]
git-tree-sha1 = "3b1dcbf62e469a67f6733ae493401e53d92ff543"
uuid = "f3b207a7-027a-5e70-b257-86293d7955fd"
version = "0.15.7"

[[deps.StringManipulation]]
deps = ["PrecompileTools"]
git-tree-sha1 = "a6b1675a536c5ad1a60e5a5153e1fee12eb146e3"
uuid = "892a3eda-7b42-436c-8928-eab12a02cf0e"
version = "0.4.0"

[[deps.StyledStrings]]
uuid = "f489334b-da3d-4c2e-b8f0-e476e12c162b"
version = "1.11.0"

[[deps.SuiteSparse]]
deps = ["Libdl", "LinearAlgebra", "Serialization", "SparseArrays"]
uuid = "4607b0f0-06f3-5cda-b6b1-a6196a1729e9"

[[deps.SuiteSparse_jll]]
deps = ["Artifacts", "Libdl", "libblastrampoline_jll"]
uuid = "bea87d4a-7f5b-5778-9afe-8cc45184846c"
version = "7.7.0+0"

[[deps.TOML]]
deps = ["Dates"]
uuid = "fa267f1f-6049-4f14-aa54-33bafae1ed76"
version = "1.0.3"

[[deps.TableOperations]]
deps = ["SentinelArrays", "Tables", "Test"]
git-tree-sha1 = "e383c87cf2a1dc41fa30c093b2a19877c83e1bc1"
uuid = "ab02a1b2-a7df-11e8-156e-fb1833f50b87"
version = "1.2.0"

[[deps.TableTraits]]
deps = ["IteratorInterfaceExtensions"]
git-tree-sha1 = "c06b2f539df1c6efa794486abfb6ed2022561a39"
uuid = "3783bdb8-4a98-5b6b-af9a-565f29a5fe9c"
version = "1.0.1"

[[deps.Tables]]
deps = ["DataAPI", "DataValueInterfaces", "IteratorInterfaceExtensions", "OrderedCollections", "TableTraits"]
git-tree-sha1 = "598cd7c1f68d1e205689b1c2fe65a9f85846f297"
uuid = "bd369af6-aec1-5ad0-b16a-f7cc5008161c"
version = "1.12.0"

[[deps.Tar]]
deps = ["ArgTools", "SHA"]
uuid = "a4e569a6-e804-4fa4-b0f3-eef7a1d5b13e"
version = "1.10.0"

[[deps.TensorCore]]
deps = ["LinearAlgebra"]
git-tree-sha1 = "1feb45f88d133a655e001435632f019a9a1bcdb6"
uuid = "62fd8b95-f654-4bbd-a8a5-9c27f68ccd50"
version = "0.1.1"

[[deps.Test]]
deps = ["InteractiveUtils", "Logging", "Random", "Serialization"]
uuid = "8dfed614-e22c-5e08-85e1-65c5234f0b40"
version = "1.11.0"

[[deps.TranscodingStreams]]
git-tree-sha1 = "0c45878dcfdcfa8480052b6ab162cdd138781742"
uuid = "3bb67fe8-82b1-5028-8e26-92a6c54297fa"
version = "0.11.3"

[[deps.Tricks]]
git-tree-sha1 = "7822b97e99a1672bfb1b49b668a6d46d58d8cbcb"
uuid = "410a4b4d-49e4-4fbc-ab6d-cb71b17b3775"
version = "0.1.9"

[[deps.URIs]]
git-tree-sha1 = "67db6cc7b3821e19ebe75791a9dd19c9b1188f2b"
uuid = "5c2747f8-b7ea-4ff2-ba2e-563bfd36b1d4"
version = "1.5.1"

[[deps.UUIDs]]
deps = ["Random", "SHA"]
uuid = "cf7118a7-6976-5b1a-9a39-7adc72f591a4"
version = "1.11.0"

[[deps.Unicode]]
uuid = "4ec0a83e-493e-50e2-b9ac-8f72acf5a8f5"
version = "1.11.0"

[[deps.UnicodeFun]]
deps = ["REPL"]
git-tree-sha1 = "53915e50200959667e78a92a418594b428dffddf"
uuid = "1cfade01-22cf-5700-b092-accc4b62d6e1"
version = "0.4.1"

[[deps.Unzip]]
git-tree-sha1 = "34db80951901073501137bdbc3d5a8e7bbd06670"
uuid = "41fe7b60-77ed-43a1-b4f0-825fd5a5650d"
version = "0.1.2"

[[deps.Wayland_jll]]
deps = ["Artifacts", "EpollShim_jll", "Expat_jll", "JLLWrappers", "Libdl", "Libffi_jll", "Pkg", "XML2_jll"]
git-tree-sha1 = "7558e29847e99bc3f04d6569e82d0f5c54460703"
uuid = "a2964d1f-97da-50d4-b82a-358c7fce9d89"
version = "1.21.0+1"

[[deps.Wayland_protocols_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg"]
git-tree-sha1 = "93f43ab61b16ddfb2fd3bb13b3ce241cafb0e6c9"
uuid = "2381bf8a-dfd0-557d-9999-79630e7b1b91"
version = "1.31.0+0"

[[deps.WeakRefStrings]]
deps = ["DataAPI", "InlineStrings", "Parsers"]
git-tree-sha1 = "b1be2855ed9ed8eac54e5caff2afcdb442d52c23"
uuid = "ea10d353-3f73-51f8-a26c-33c1cb351aa5"
version = "1.4.2"

[[deps.Widgets]]
deps = ["Colors", "Dates", "Observables", "OrderedCollections"]
git-tree-sha1 = "e9aeb174f95385de31e70bd15fa066a505ea82b9"
uuid = "cc8bc4a8-27d6-5769-a93b-9d913e69aa62"
version = "0.6.7"

[[deps.WoodburyMatrices]]
deps = ["LinearAlgebra", "SparseArrays"]
git-tree-sha1 = "c1a7aa6219628fcd757dede0ca95e245c5cd9511"
uuid = "efce3f68-66dc-5838-9240-27a6d6f5f9b6"
version = "1.0.0"

[[deps.WorkerUtilities]]
git-tree-sha1 = "cd1659ba0d57b71a464a29e64dbc67cfe83d54e7"
uuid = "76eceee3-57b5-4d4a-8e66-0e911cebbf60"
version = "1.6.1"

[[deps.XML2_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Libiconv_jll", "Zlib_jll"]
git-tree-sha1 = "a2fccc6559132927d4c5dc183e3e01048c6dcbd6"
uuid = "02c8fc9c-b97f-50b9-bbe4-9be30ff0a78a"
version = "2.13.5+0"

[[deps.XSLT_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Libgcrypt_jll", "Libgpg_error_jll", "Libiconv_jll", "XML2_jll", "Zlib_jll"]
git-tree-sha1 = "7d1671acbe47ac88e981868a078bd6b4e27c5191"
uuid = "aed1982a-8fda-507f-9586-7b0439959a61"
version = "1.1.42+0"

[[deps.Xorg_libX11_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libxcb_jll", "Xorg_xtrans_jll"]
git-tree-sha1 = "9dafcee1d24c4f024e7edc92603cedba72118283"
uuid = "4f6342f7-b3d2-589e-9d20-edeb45f2b2bc"
version = "1.8.6+1"

[[deps.Xorg_libXau_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "2b0e27d52ec9d8d483e2ca0b72b3cb1a8df5c27a"
uuid = "0c0b7dd1-d40b-584c-a123-a41640f87eec"
version = "1.0.11+1"

[[deps.Xorg_libXcursor_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Xorg_libXfixes_jll", "Xorg_libXrender_jll"]
git-tree-sha1 = "12e0eb3bc634fa2080c1c37fccf56f7c22989afd"
uuid = "935fb764-8cf2-53bf-bb30-45bb1f8bf724"
version = "1.2.0+4"

[[deps.Xorg_libXdmcp_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "02054ee01980c90297412e4c809c8694d7323af3"
uuid = "a3789734-cfe1-5b06-b2d0-1dd0d9d62d05"
version = "1.1.4+1"

[[deps.Xorg_libXext_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libX11_jll"]
git-tree-sha1 = "d7155fea91a4123ef59f42c4afb5ab3b4ca95058"
uuid = "1082639a-0dae-5f34-9b06-72781eeb8cb3"
version = "1.3.6+1"

[[deps.Xorg_libXfixes_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Xorg_libX11_jll"]
git-tree-sha1 = "0e0dc7431e7a0587559f9294aeec269471c991a4"
uuid = "d091e8ba-531a-589c-9de9-94069b037ed8"
version = "5.0.3+4"

[[deps.Xorg_libXi_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Xorg_libXext_jll", "Xorg_libXfixes_jll"]
git-tree-sha1 = "89b52bc2160aadc84d707093930ef0bffa641246"
uuid = "a51aa0fd-4e3c-5386-b890-e753decda492"
version = "1.7.10+4"

[[deps.Xorg_libXinerama_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Xorg_libXext_jll"]
git-tree-sha1 = "26be8b1c342929259317d8b9f7b53bf2bb73b123"
uuid = "d1454406-59df-5ea1-beac-c340f2130bc3"
version = "1.1.4+4"

[[deps.Xorg_libXrandr_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Xorg_libXext_jll", "Xorg_libXrender_jll"]
git-tree-sha1 = "34cea83cb726fb58f325887bf0612c6b3fb17631"
uuid = "ec84b674-ba8e-5d96-8ba1-2a689ba10484"
version = "1.5.2+4"

[[deps.Xorg_libXrender_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libX11_jll"]
git-tree-sha1 = "47e45cd78224c53109495b3e324df0c37bb61fbe"
uuid = "ea2f1a96-1ddc-540d-b46f-429655e07cfa"
version = "0.9.11+0"

[[deps.Xorg_libpthread_stubs_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "fee57a273563e273f0f53275101cd41a8153517a"
uuid = "14d82f49-176c-5ed1-bb49-ad3f5cbd8c74"
version = "0.1.1+1"

[[deps.Xorg_libxcb_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "XSLT_jll", "Xorg_libXau_jll", "Xorg_libXdmcp_jll", "Xorg_libpthread_stubs_jll"]
git-tree-sha1 = "1a74296303b6524a0472a8cb12d3d87a78eb3612"
uuid = "c7cfdc94-dc32-55de-ac96-5a1b8d977c5b"
version = "1.17.0+1"

[[deps.Xorg_libxkbfile_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libX11_jll"]
git-tree-sha1 = "730eeca102434283c50ccf7d1ecdadf521a765a4"
uuid = "cc61e674-0454-545c-8b26-ed2c68acab7a"
version = "1.1.2+0"

[[deps.Xorg_xcb_util_image_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Xorg_xcb_util_jll"]
git-tree-sha1 = "0fab0a40349ba1cba2c1da699243396ff8e94b97"
uuid = "12413925-8142-5f55-bb0e-6d7ca50bb09b"
version = "0.4.0+1"

[[deps.Xorg_xcb_util_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Xorg_libxcb_jll"]
git-tree-sha1 = "e7fd7b2881fa2eaa72717420894d3938177862d1"
uuid = "2def613f-5ad1-5310-b15b-b15d46f528f5"
version = "0.4.0+1"

[[deps.Xorg_xcb_util_keysyms_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Xorg_xcb_util_jll"]
git-tree-sha1 = "d1151e2c45a544f32441a567d1690e701ec89b00"
uuid = "975044d2-76e6-5fbe-bf08-97ce7c6574c7"
version = "0.4.0+1"

[[deps.Xorg_xcb_util_renderutil_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Xorg_xcb_util_jll"]
git-tree-sha1 = "dfd7a8f38d4613b6a575253b3174dd991ca6183e"
uuid = "0d47668e-0667-5a69-a72c-f761630bfb7e"
version = "0.3.9+1"

[[deps.Xorg_xcb_util_wm_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Xorg_xcb_util_jll"]
git-tree-sha1 = "e78d10aab01a4a154142c5006ed44fd9e8e31b67"
uuid = "c22f9ab0-d5fe-5066-847c-f4bb1cd4e361"
version = "0.4.1+1"

[[deps.Xorg_xkbcomp_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_libxkbfile_jll"]
git-tree-sha1 = "330f955bc41bb8f5270a369c473fc4a5a4e4d3cb"
uuid = "35661453-b289-5fab-8a00-3d9160c6a3a4"
version = "1.4.6+0"

[[deps.Xorg_xkeyboard_config_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Xorg_xkbcomp_jll"]
git-tree-sha1 = "691634e5453ad362044e2ad653e79f3ee3bb98c3"
uuid = "33bec58e-1273-512f-9401-5d533626f822"
version = "2.39.0+0"

[[deps.Xorg_xtrans_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "b9ead2d2bdb27330545eb14234a2e300da61232e"
uuid = "c5fb5394-a638-5e4d-96e5-b29de1b5cf10"
version = "1.5.0+1"

[[deps.Zlib_jll]]
deps = ["Libdl"]
uuid = "83775a58-1f1d-513f-b197-d71354ab007a"
version = "1.2.13+1"

[[deps.Zstd_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "555d1076590a6cc2fdee2ef1469451f872d8b41b"
uuid = "3161d3a3-bdf6-5164-811a-617609db77b4"
version = "1.5.6+1"

[[deps.libaom_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "1827acba325fdcdf1d2647fc8d5301dd9ba43a9d"
uuid = "a4ae2306-e953-59d6-aa16-d00cac43593b"
version = "3.9.0+0"

[[deps.libass_jll]]
deps = ["Artifacts", "Bzip2_jll", "FreeType2_jll", "FriBidi_jll", "HarfBuzz_jll", "JLLWrappers", "Libdl", "Zlib_jll"]
git-tree-sha1 = "e17c115d55c5fbb7e52ebedb427a0dca79d4484e"
uuid = "0ac62f75-1d6f-5e53-bd7c-93b484bb37c0"
version = "0.15.2+0"

[[deps.libblastrampoline_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "8e850b90-86db-534c-a0d3-1478176c7d93"
version = "5.11.0+0"

[[deps.libdecor_jll]]
deps = ["Artifacts", "Dbus_jll", "JLLWrappers", "Libdl", "Libglvnd_jll", "Pango_jll", "Wayland_jll", "xkbcommon_jll"]
git-tree-sha1 = "9bf7903af251d2050b467f76bdbe57ce541f7f4f"
uuid = "1183f4f0-6f2a-5f1a-908b-139f9cdfea6f"
version = "0.2.2+0"

[[deps.libfdk_aac_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "8a22cf860a7d27e4f3498a0fe0811a7957badb38"
uuid = "f638f0a6-7fb0-5443-88ba-1cc74229b280"
version = "2.0.3+0"

[[deps.libpng_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Zlib_jll"]
git-tree-sha1 = "b70c870239dc3d7bc094eb2d6be9b73d27bef280"
uuid = "b53b4c65-9356-5827-b1ea-8c7a1a84506f"
version = "1.6.44+0"

[[deps.libvorbis_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Ogg_jll", "Pkg"]
git-tree-sha1 = "490376214c4721cdaca654041f635213c6165cb3"
uuid = "f27f6e37-5d2b-51aa-960f-b287f2bc3b7a"
version = "1.3.7+2"

[[deps.nghttp2_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "8e850ede-7688-5339-a07c-302acd2aaf8d"
version = "1.59.0+0"

[[deps.oneTBB_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl"]
git-tree-sha1 = "7d0ea0f4895ef2f5cb83645fa689e52cb55cf493"
uuid = "1317d2d5-d96f-522e-a858-c73665f53c3e"
version = "2021.12.0+0"

[[deps.p7zip_jll]]
deps = ["Artifacts", "Libdl"]
uuid = "3f19e933-33d8-53b3-aaab-bd5110c3b7a0"
version = "17.4.0+2"

[[deps.x264_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg"]
git-tree-sha1 = "4fea590b89e6ec504593146bf8b988b2c00922b2"
uuid = "1270edf5-f2f9-52d2-97e9-ab00b5d0237a"
version = "2021.5.5+0"

[[deps.x265_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg"]
git-tree-sha1 = "ee567a171cce03570d77ad3a43e90218e38937a9"
uuid = "dfaa095f-4041-5dcd-9319-2fabd8486b76"
version = "3.5.0+0"

[[deps.xkbcommon_jll]]
deps = ["Artifacts", "JLLWrappers", "Libdl", "Pkg", "Wayland_jll", "Wayland_protocols_jll", "Xorg_libxcb_jll", "Xorg_xkeyboard_config_jll"]
git-tree-sha1 = "9c304562909ab2bab0262639bd4f444d7bc2be37"
uuid = "d8fb68d0-12a3-5cfd-a85a-d49703b185fd"
version = "1.4.1+1"
"""

# ╔═╡ Cell order:
# ╟─be1b6155-27ae-4d76-8be4-f24f7acb4c6c
# ╟─18c61599-5661-42b4-91e3-57e3e138c344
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
# ╠═8f9c3263-3baf-4ee9-a9e1-1c00b0b3450e
# ╟─aa2ec80c-5170-43f3-947b-0732d2f27445
# ╠═4b906e4d-4685-4e74-9659-9f4aa621df56
# ╟─1933369e-a441-4ccd-8ae2-114224fce43d
# ╟─bd7ad17d-4f7e-4ced-a4ba-c82d50b69b7f
# ╠═922fc8e1-d8c8-4cae-91f1-98616e1b515f
# ╟─8bd90bb3-80ca-41c5-851e-0586e6f12878
# ╠═2f4b3656-066f-466f-a8ba-c6f2d20d2d32
# ╟─ed15f972-aa39-4f55-82df-bec3e909c41b
# ╠═6f698f9d-b2da-4127-9975-6d74a7ef9265
# ╟─5b9bc8eb-377a-4074-8feb-f4a5cfc65b0f
# ╠═68ee5d0c-613b-4cb1-923b-98aba36e26df
# ╠═b0dfadf6-eba5-447d-b5f6-1e8966d6835a
# ╟─bb0ef326-23f6-462b-a1ad-808f7d08caed
# ╠═eaf15a79-6ca9-4b0f-bded-3e37cff728ed
# ╟─55ad5939-9237-4285-822c-a159b0320476
# ╠═44c77065-6f84-4803-bb1c-fed4b887be3e
# ╟─1e4f2c95-c505-4c7b-a58d-a33c9e4187e5
# ╠═aaeff910-09a4-47ad-97b9-b8c9e5311449
# ╟─8934a700-e7d0-455d-9b3a-5f506e6ebaad
# ╠═673effd7-03e5-4bca-af5e-49e39aec14f4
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
# ╠═144d4b20-cf13-43c3-aa82-21e7491d61b3
# ╟─467749be-51fa-4db7-85d2-896ae9d9f344
# ╠═038fe0b5-98d8-4924-9baa-344a7fada2f9
# ╟─00de2811-1b99-4e2f-9590-654c04292435
# ╠═dfa9bcaf-3222-499b-82be-8fd4eab0983e
# ╟─624625ac-777a-40b0-9ceb-db09912debbd
# ╠═d5c52a0e-4b99-4925-9ffd-ad1d6b773437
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
# ╟─51b13600-a4f2-49c3-ad3f-58adbe12bd98
# ╟─2dac13bf-2820-4e54-81df-c5a370105de1
# ╠═e684ed62-2680-4543-9921-c36ab6d44a5e
# ╟─8af7267e-11e2-4159-bbe6-7e21599dec3e
# ╠═61dc8439-7a2d-4c2f-9e36-7338e02a50c5
# ╟─e8f7175d-1840-44ce-8139-5e785d0bedd7
# ╠═c27a75d1-54da-401c-b12a-eba0ca77e4a4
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
# ╠═0ca4a72e-fb40-4c85-b0fc-9b1f2a255851
# ╟─c9b03ce0-257e-4ab6-9839-29c317477599
# ╠═934edba8-f75e-11ec-3a51-c9cea77ac88e
# ╠═835ee2f2-c555-47e3-9903-5d374ddcaa72
# ╟─00000000-0000-0000-0000-000000000001
# ╟─00000000-0000-0000-0000-000000000002
