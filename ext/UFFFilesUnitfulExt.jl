module UFFFilesUnitfulExt

using UFFFiles, Unitful
using UFFFiles: abscissa_values, convertible_axes, data_exponents, unit_factor
using Unitful: NoUnits, Hz, N, Pa, kg, m, rad, rpm, s

# SI unit of a specific data type of dataset 58, or `nothing` if the specification does not give it.
# The exponents of length and force are those of `UFFFiles.unit_exponents`.
function si_unit(spec_dtype, is_rotation)
    spec_dtype in (2, 15) && return is_rotation ? N/m : Pa          # Stress, pressure
    spec_dtype == 3 && return NoUnits                               # Strain
    spec_dtype == 8 && return is_rotation ? rad : m                 # Displacement
    spec_dtype in (9, 13) && return is_rotation ? N*m : N           # Reaction force, excitation force
    spec_dtype == 11 && return is_rotation ? rad/s : m/s            # Velocity
    spec_dtype == 12 && return is_rotation ? rad/s^2 : m/s^2        # Acceleration
    spec_dtype == 16 && return is_rotation ? kg*m^2 : kg            # Mass
    spec_dtype == 17 && return s                                    # Time
    spec_dtype == 18 && return Hz                                   # Frequency
    spec_dtype == 19 && return rpm                                  # Rotational speed
    spec_dtype == 20 && return NoUnits                              # Order
    return nothing
end

unknown_unit(reason) = throw(ArgumentError("The unit cannot be determined: $reason."))

factors(::Nothing) = (1., 1.)
factors(ds164::Dataset164) = (ds164.conversion_length, ds164.conversion_force)

function quantities(values, exponents, unit, ds164)
    factor = unit_factor(exponents, factors(ds164)...)
    isfinite(factor) && factor > 0 || throw(ArgumentError("The conversion factors of the Dataset164 are not valid."))
    T = real(float(eltype(values)))
    return (isone(factor) ? values : values .* T(factor)) .* unit
end

function UFFFiles.with_units(ds::Dataset58, ds164::Union{Dataset164, Nothing} = nothing)
    # Abscissa
    unit = si_unit(ds.abs_spec_dtype, false)
    isnothing(unit) && unknown_unit("the specific data type of the abscissa is $(ds.abs_spec_dtype)")
    (exponents, _), issues = convertible_axes(ds)
    issue = findfirst(startswith("the abscissa"), issues)
    isnothing(issue) || unknown_unit(issues[issue])
    abscissa = quantities(abscissa_values(ds), exponents, unit, ds164)

    # Data
    exponents, unit = data_unit(ds)
    return (; abscissa, data = quantities(ds.data, exponents, unit, ds164))
end

function data_unit(ds)
    ds.func_type in (6, 21, 26) && return (0, 0, 0), NoUnits # Coherences
    ds.func_type in (0, 1, 2, 4, 5, 12) || unknown_unit("the specification does not give the unit of the function type $(ds.func_type)")

    num = si_unit(ds.ord_spec_dtype, abs(ds.resp_dir) in 4:6)
    denom = ds.ord_denom_spec_dtype == 0 ? NoUnits : si_unit(ds.ord_denom_spec_dtype, abs(ds.ref_dir) in 4:6)
    isnothing(num) && unknown_unit("the specific data type of the ordinate is $(ds.ord_spec_dtype)")
    isnothing(denom) && unknown_unit("the specific data type of the ordinate denominator is $(ds.ord_denom_spec_dtype)")

    exponents, reason = data_exponents(ds)
    isnothing(exponents) && unknown_unit(reason)
    return exponents, ds.func_type == 2 ? (num/denom)^2 : num/denom # Auto spectrum
end

UFFFiles.with_units(ds::Union{Dataset15, Dataset2411}, ds164::Union{Dataset164, Nothing} = nothing) =
    quantities(ds.node_coords, (1, 0, 0), m, ds164)

end
