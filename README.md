# Astro 416 Lab 2

## Exercise 1:  Exploratory Data Analysis I:  Gaia DR3
- Work through ex1.jl  (a Pluto notebook)

## Exercise 2:  Exploratory Data Analysis II:  NASA Exoplanet Archive
- Work through ex2.jl  (a Pluto notebook)

## Learning goals
After this lab you can download a table from a web archive with a TAP query URL and read it into a `DataFrame`. You can check that the data were read correctly with `describe`, `nrow`, and `ncol`, and spot columns with suspicious values or many missing entries. You can make histograms, density estimates, cumulative distributions, scatter plots, and 2-d density contours, and say when each one suits the data. You can filter a dataset on measurement quality and explain how that changes a color-magnitude diagram. You can disaggregate a dataset by a categorical column such as discovery method, and explain how selection effects and missing data change what the full table seems to say about exoplanets.

## Sharing a module of code with Pluto notebooks

This lab demonstrates how to share functions through a small unregistered Julia package (that is this directory) with multiple Pluto notebooks:
- `Project.toml` names the package (`name`, `uuid`) and lists the dependencies of the module and both notebooks.
- `src/Lab2.jl` defines `module Lab2` and exports the shared functions.
- Each notebook runs `Pkg.activate(@__DIR__)`, `Pkg.instantiate()` and then `using Lab2`, so the package is precompiled once and reused.

Because the notebooks activate this project, Pluto's built-in package manager is off. Add packages with `julia --project=.` and `Pkg.add`.
Restart a notebook after editing `src/Lab2.jl`.

### Testing the shared code

Code in a module can be tested without opening a notebook:

- `test/runtests.jl` is the file that `Pkg.test()` runs.
- `test/Lab2.jl` holds the tests for `src/Lab2.jl`, grouped with `@testset`. Each uses a small input with a known answer.
- `test/Project.toml` lists the packages that only the tests need, plus those the test files load directly.

From this directory, run:

```sh
julia --project=. -e 'using Pkg; Pkg.test()'
```

When you add a function to the module, export it and add a `@testset` for it.

