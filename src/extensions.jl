# Functions whose methods are defined in the folder ext, when another package is loaded

"""
    with_units(ds::Dataset58, ds164 = nothing) -> (; abscissa, data)
    with_units(ds::Union{Dataset15, Dataset2411}, ds164 = nothing) -> Matrix

Returns the abscissa and the data of a function, or the coordinates of the nodes, as quantities of Unitful.jl in SI units. *Unitful must be loaded*: `using UFFFiles, Unitful`.

**Input**
- `ds`: The dataset. It is not modified.
- `ds164`: The `Dataset164` of the file, whose factors convert the values to SI units. Without it, the values must already be in SI units, for example after `convert_to_si!`.

**Note**

The units are those of the specific data types of the dataset, in the direction of the function: for example `m*s^-2*N^-1` for an acceleration divided by an excitation force. An `ArgumentError` is thrown if the specification does not give the unit: unknown (0) or General (1) specific data type, temperatures, heat fluxes, spectral densities, etc.
"""
function with_units end

function __init__()
    Base.Experimental.register_error_hint(MethodError) do io, error, _, _
        if error.f === with_units && isnothing(Base.get_extension(@__MODULE__, :UFFFilesUnitfulExt))
            print(io, "\nUnitful must be loaded to use `with_units`: `using Unitful`.")
        end
    end
end
