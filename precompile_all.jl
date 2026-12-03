# 0. Environment Safeguards (respects Slurm exports if already set)
ENV["JULIA_CPU_THREADS"] = get(ENV, "JULIA_CPU_THREADS", "3")
ENV["JULIA_NUM_PRECOMPILE_TASKS"] = get(ENV, "JULIA_NUM_PRECOMPILE_TASKS", ENV["JULIA_CPU_THREADS"])
ENV["JULIA_IMAGE_THREADS"] = get(ENV, "JULIA_IMAGE_THREADS", "1")
ENV["JULIA_HEAP_SIZE_HINT"] = get(ENV, "JULIA_HEAP_SIZE_HINT", "6G")
ENV["JULIA_CPU_TARGET"] = get(ENV, "JULIA_CPU_TARGET", "generic;icelake-server,clone_all")
ENV["OPENBLAS_NUM_THREADS"] = get(ENV, "OPENBLAS_NUM_THREADS", "1")

using Pkg

# Students may start from an empty default environment, and Pluto is needed both
# here and to open the notebooks.  A copy found anywhere on the load path is left alone.
if Base.find_package("Pluto") === nothing
    @info "Pluto not found; adding it to the active environment" project = Base.active_project()
    Pkg.add(Pkg.PackageSpec(name="Pluto", version="1"))
end

# Separate CLI flags from Pluto notebook paths
rebuild_ijulia = ("--rebuild-ijulia" in ARGS) || (get(ENV, "REBUILD_IJULIA", "0") == "1")
notebook_paths = filter(arg -> !startswith(arg, "--"), ARGS)

# 1. Precompile default environment (Pluto, IJulia, etc.)
@info "Starting base environment precompilation" (
    project = Base.active_project(),
    cpu_target = ENV["JULIA_CPU_TARGET"],
    precompile_tasks = ENV["JULIA_NUM_PRECOMPILE_TASKS"],
    image_threads = ENV["JULIA_IMAGE_THREADS"],
    heap_size_hint = ENV["JULIA_HEAP_SIZE_HINT"],
)

Pkg.instantiate()
Pkg.precompile()


# 2. Precompile each Pluto notebook using Pluto's native environment activator
if !isempty(notebook_paths)
    using Pluto
    base_project = Base.active_project()
    for nb_path in notebook_paths
        if !isfile(nb_path)
            @warn "Pluto notebook not found, skipping" nb_path
            continue
        end

        @info "Activating and precompiling Pluto notebook environment" notebook = nb_path
        try
            # A notebook without an embedded environment activates the project in its
            # own directory (see lab2), so precompile that one instead.
            if occursin("PLUTO_PROJECT_TOML_CONTENTS", read(nb_path, String))
                Pluto.activate_notebook_environment(nb_path)
            else
                Pkg.activate(dirname(abspath(nb_path)))
            end
            Pkg.instantiate()
            Pkg.precompile()
        finally
            Pkg.activate(dirname(base_project))
        end
    end
end

# 3. Optional IJulia Kernel Rebuild
if rebuild_ijulia
    @info "Rebuilding IJulia kernel..."
    using IJulia

    kernel_env = Dict(
        "JULIA_CPU_TARGET" => ENV["JULIA_CPU_TARGET"],
        "JULIA_IMAGE_THREADS" => "1",
        "OPENBLAS_NUM_THREADS" => "1",
    )

    IJulia.installkernel(
        "Julia $(VERSION.major).$(VERSION.minor)",
        env = kernel_env,
    )
    @info "IJulia kernel rebuild complete."
else
    @info "Skipping IJulia kernel rebuild (pass --rebuild-ijulia or set REBUILD_IJULIA=1 to rebuild)."
end


