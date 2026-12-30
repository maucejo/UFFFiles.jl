const ReportEntry = @NamedTuple{index::Int, type::Symbol, reason::String, conversion_length::Float64, conversion_force::Float64}

"""
    ConversionReport

The result of `convert_to_si!`: what was converted, what was not, and why.

**Fields**
- `converted::Vector{<:NamedTuple}`: Datasets converted to SI units, whole or in part (see `warnings`)
- `already_si::Vector{<:NamedTuple}`: Datasets left unchanged because there is nothing to convert: no data with a unit of length or force, or conversion factors equal to 1
- `skipped::Vector{<:NamedTuple}`: Datasets that cannot be converted, left unchanged in their original units
- `warnings::Vector{<:NamedTuple}`: What must be checked: skipped datasets, quantities not converted in a converted dataset, missing conversion factors

**Note**

The named tuples are `(index, type, reason, conversion_length, conversion_force)`: position and type of the dataset, explanation, and factors that apply to its original units (to be divided by).
"""
struct ConversionReport
    converted::Vector{ReportEntry}
    already_si::Vector{ReportEntry}
    skipped::Vector{ReportEntry}
    warnings::Vector{ReportEntry}
end

function Base.show(io::IO, ::MIME"text/plain", report::ConversionReport)
    print(io, "ConversionReport")
    for field in fieldnames(ConversionReport)
        entries = getfield(report, field)
        print(io, "\n  $field: ", isempty(entries) ? "none" : length(entries))
        for line in summarize(entries)
            print(io, "\n    ", line)
        end
    end
end

Base.show(io::IO, report::ConversionReport) =
    print(io, "ConversionReport(", join(("$field: $(length(getfield(report, field)))" for field in fieldnames(ConversionReport)), ", "), ")")

# One line for all the datasets of the same type that share the same reason
function summarize(entries)
    keys = unique((e.type, e.reason, e.conversion_length, e.conversion_force) for e in entries)
    return map(keys) do key
        same = [e.index for e in entries if isequal((e.type, e.reason, e.conversion_length, e.conversion_force), key)]
        indices = join(first(same, 10), ", ") * (length(same) > 10 ? ", … ($(length(same)) datasets)" : "")
        type, reason, L, F = key
        factors = L == F == 1 ? "" : " (length factor: $L, force factor: $F)"
        "$type at index $indices" * (isempty(reason) ? "" : ": $reason") * factors
    end
end

"""
    convert_to_si!(data; strict = false)
    convert_to_si!(data, ds164; strict = false)

Converts to SI units, in place, all the datasets of `data` that can be converted, and returns a report. The datasets that cannot be converted are left unchanged and signaled by a warning: *check the report* before considering that all the data are in SI units.

Note that the mass is defined as F/a and its units will be determined by F & a

**Input**
- `data`: A vector of UFF datasets, or a single dataset (then `ds164` is required).
- `ds164`: A `Dataset164` that provides the conversion factors. It is not modified, unless it belongs to `data`.
- `strict`: If `true`, throws an `ArgumentError` if a dataset cannot be converted entirely. The verification is done before the conversion: when the error is thrown, no dataset has been modified.

**Output**
- `report`: A `ConversionReport`, with the fields `converted`, `already_si`, `skipped` and `warnings`.

**Notes**

The factors are those of the last `Dataset164` that precedes the dataset in `data`. Before the first one, they are those of `ds164` or, if it is not given, those of the first `Dataset164` of `data`. If there is no factor at all, the data are supposed to be in SI units, with a warning.

After the conversion, the length and force factors of each `Dataset164` of `data` are equal to 1. Converting twice, or converting a file written after a conversion, therefore does not change the data. *This does not hold for the factors given by* `ds164`: they are applied at each call. The original factors of the skipped datasets are kept in the report only.

The temperatures, the abscissas and z-axis values with a unit of length or force, the modal masses and the `Dataset2414` are not converted.

`convert_to_si!.(data, Ref(ds164))` converts each dataset separately, but a `Dataset164` of `data` is then not modified and its factors overwrite those of `ds164`.
"""
function convert_to_si!(data::AbstractVector{<:UFFDataset}, ds164::Union{Dataset164, Nothing} = nothing; strict::Bool = false)
    report = ConversionReport(ReportEntry[], ReportEntry[], ReportEntry[], ReportEntry[])
    incomplete = ReportEntry[]
    conversions = Tuple{UFFDataset, Any}[]

    # Factors that apply before the first Dataset164 of the vector
    first164 = findfirst(ds -> ds isa Dataset164, data)
    source = !isnothing(ds164) ? ds164 : !isnothing(first164) ? data[first164] : nothing
    unknown_factors = isnothing(source)
    L, F = unknown_factors ? (1., 1.) : (source.conversion_length, source.conversion_force)

    # Step 1: verification, nothing is modified
    for (index, ds) in pairs(IndexLinear(), data)
        entry(reason) = ReportEntry((index, ds.type, reason, L, F))

        if ds isa Dataset164
            if !isnothing(ds164) && index == first164 && (ds.conversion_length, ds.conversion_force) != (L, F)
                push!(report.warnings, entry("the factors of this Dataset164 replace the given ones for the next datasets"))
            end
            L, F = ds.conversion_length, ds.conversion_force
        end

        exponents, reason = conversion_exponents(ds)
        if isnothing(exponents)
            push!(report.skipped, entry(reason))
        elseif !has_unit(exponents)
            push!(report.already_si, entry("no data with a unit of length or force"))
        elseif !all(x -> isfinite(x) && x > 0, (L, F))
            push!(report.skipped, entry("the conversion factors are not valid"))
        else
            factors = exponents isa Tuple ? unit_factor(exponents, L, F) : unit_factor.(exponents, L, F)
            if unknown_factors
                push!(report.already_si, entry("no conversion factors: the data are supposed to be in SI units"))
                push!(report.warnings, last(report.already_si))
            elseif L == F == 1 || (all(isone, factors) && !(ds isa Dataset164))
                push!(report.already_si, entry("the conversion factors are equal to 1"))
            else
                push!(report.converted, entry(""))
                push!(conversions, (ds, factors))
            end
            append!(incomplete, entry.(unconverted_quantities(ds, L, F)))
        end
    end

    append!(report.warnings, report.skipped, incomplete)
    sort!(report.warnings, by = e -> e.index)

    if strict && !(isempty(report.skipped) && isempty(incomplete))
        messages = summarize(sort!([report.skipped; incomplete], by = e -> e.index))
        throw(ArgumentError("Conversion to SI units impossible, nothing was modified:\n  " * join(messages, "\n  ")))
    end

    # Step 2: conversion
    for (ds, factors) in conversions
        apply_factors!(ds, factors)
    end

    isempty(report.warnings) || @warn "Conversion to SI units, to be checked:\n" * join(summarize(report.warnings), "\n")

    return report
end

convert_to_si!(ds::UFFDataset, ds164::Dataset164; strict::Bool = false) = convert_to_si!([ds], ds164; strict)

function convert_to_si!(ds::Dataset164, ds164::Dataset164; strict::Bool = false)
    if ds !== ds164
        @warn "A Dataset164 was encountered during unit conversion. Overriding the current values with the new ones."
        for field in (:units, :description, :temperature_mode, :conversion_length, :conversion_force, :conversion_temperature, :conversion_temperature_offset)
            setfield!(ds164, field, getfield(ds, field))
        end
    end

    return ConversionReport(ReportEntry[], ReportEntry[], ReportEntry[], ReportEntry[])
end

## Conversion of each type of dataset
has_unit((len, force, _)::Tuple) = !(iszero(len) && iszero(force))
has_unit(exponents::AbstractVector) = any(has_unit, exponents)

"""
    conversion_exponents(ds)

Same as `data_exponents` for any dataset. Also verifies that the data can be modified.
"""
conversion_exponents(::Union{Dataset82, Dataset151, Dataset1858, Dataset2412}) = (0, 0, 0), ""
conversion_exponents(::Union{Dataset15, Dataset18, Dataset2411}) = (1, 0, 0), ""
conversion_exponents(::Dataset164) = (1, 1, 0), ""
conversion_exponents(::Dataset2414) = nothing, "the conversion of this dataset is not implemented"
conversion_exponents(::UFFDataset) = nothing, "this type of dataset is not supported"

function conversion_exponents(ds::Union{Dataset55, Dataset58})
    exponents, reason = data_exponents(ds)
    if !isnothing(exponents) && has_unit(exponents)
        T = eltype(ds.data)
        if T <: Union{Integer, Rational, Complex{<:Integer}} || ds.data isa AbstractRange
            return nothing, "the data, of type $(typeof(ds.data)), cannot be modified in place"
        end
    end

    return exponents, reason
end

# Quantities of a converted dataset that remain in their original units
unconverted_quantities(::UFFDataset, L, F) = String[]

function unconverted_quantities(ds::Dataset58, L, F)
    reasons = String[]
    axes58 = (
        ("abscissa", ds.abs_spec_dtype, (ds.abs_len_unit_exp, ds.abs_force_unit_exp, ds.abs_temp_unit_exp)),
        ("z-axis value", iszero(ds.zval) ? 0 : ds.z_spec_dtype, (ds.z_len_unit_exp, ds.z_force_unit_exp, ds.z_temp_unit_exp))
    )
    for (name, spec_dtype, general) in axes58
        spec_dtype == 20 && continue # Order
        exponents = unit_exponents(spec_dtype, false, general)
        if isnothing(exponents)
            push!(reasons, "the $name is not converted, the unit of its specific data type $spec_dtype is not known")
        elseif !iszero(exponents[3]) || unit_factor(exponents, L, F) != 1
            push!(reasons, "the $name is not converted")
        end
    end

    return reasons
end

function unconverted_quantities(ds::Dataset55, L, F)
    names = filter(name -> startswith(string(name), r"modal_mass|(real|imag)_modal"), collect(keys(ds.r8)))
    (L == F == 1 || all(name -> iszero(ds.r8[name]), names)) && return String[]
    return ["the modal mass, or the modal A and B, are not converted"]
end

apply_factors!(ds::Union{Dataset15, Dataset2411}, factor) = ds.node_coords .*= factor
apply_factors!(ds::Union{Dataset55, Dataset58}, factors) = ds.data .*= factors

function apply_factors!(ds::Dataset18, factor)
    for vectors in (ds.cs_origin, ds.cs_x, ds.cs_xz), vector in vectors
        vector .*= factor
    end
end

# The data are now in SI units, except the temperatures whose factors are kept
function apply_factors!(ds::Dataset164, _)
    ds.conversion_length = 1.
    ds.conversion_force = 1.
    si_temperature = ds.conversion_temperature == 1 && ds.conversion_temperature_offset == 273.15
    ds.units = si_temperature ? 1 : 9 # SI or user defined
    ds.description = "Meter (newton)"
end

## Units of the data
"""
    unit_exponents(spec_dtype, is_rotation, general = nothing)

Returns the exponents `(length, force, temperature)` of the unit of a specific data type, from the table "Unit Exponents" of the specification of dataset 58 (Addendum A), or `nothing` if the table does not give them.

**Inputs**
- `spec_dtype`: The specific data type.
- `is_rotation`: `true` for a rotational direction, `false` for a translational one.
- `general`: The exponents given by the dataset, for the specific data type 1 (General).
"""
function unit_exponents(spec_dtype, is_rotation, general = nothing)
    if spec_dtype == 1
        return general
    elseif spec_dtype in (0, 3, 17, 18, 19) # Unknown, strain, time, frequency, rpm
        return (0, 0, 0)
    elseif spec_dtype in (2, 15)            # Stress, pressure
        return is_rotation ? (-1, 1, 0) : (-2, 1, 0)
    elseif spec_dtype == 5                  # Temperature
        return (0, 0, 1)
    elseif spec_dtype == 6                  # Heat flux
        return (1, 1, 0)
    elseif spec_dtype in (8, 11, 12)        # Displacement, velocity, acceleration
        return is_rotation ? (0, 0, 0) : (1, 0, 0)
    elseif spec_dtype in (9, 13)            # Reaction force, excitation force
        return is_rotation ? (1, 1, 0) : (0, 1, 0)
    elseif spec_dtype == 16                 # Mass
        return is_rotation ? (1, 1, 0) : (-1, 1, 0)
    end

    return nothing
end

# The factors of dataset 164 divide the values
unit_factor((len, force, _), L, F) = 1/(float(L)^len * float(F)^force)

"""
    data_exponents(ds)

Returns the exponents `(length, force, temperature)` of the unit of the data of a Dataset55 or a Dataset58 and an empty string, or `nothing` and the reason why the data cannot be converted. For a Dataset55, there is one tuple of exponents per row of the data.
"""
function data_exponents(ds::Dataset58)
    # A direction of 4, 5 or 6 is a rotation, whatever its sign
    num = unit_exponents(ds.ord_spec_dtype, abs(ds.resp_dir) in 4:6, (ds.ord_len_unit_exp, ds.ord_force_unit_exp, ds.ord_temp_unit_exp))
    denom = unit_exponents(ds.ord_denom_spec_dtype, abs(ds.ref_dir) in 4:6, (ds.ord_denom_len_unit_exp, ds.ord_denom_force_unit_exp, ds.ord_denom_temp_unit_exp))

    if ds.ord_spec_dtype == 0
        return nothing, "the specific data type of the ordinate is unknown (0)"
    elseif isnothing(num)
        return nothing, "the unit of the specific data type $(ds.ord_spec_dtype) of the ordinate is not known"
    elseif isnothing(denom)
        return nothing, "the unit of the specific data type $(ds.ord_denom_spec_dtype) of the ordinate denominator is not known"
    end

    # Auto spectrum and power spectral density: the unit is squared.
    # The exponents of the type General are those of the function itself, so they already include the square.
    if ds.func_type in (2, 9)
        num = ds.ord_spec_dtype == 1 ? num : 2 .* num
        denom = ds.ord_denom_spec_dtype == 1 ? denom : 2 .* denom
    end

    return check_temperature(num .- denom)
end

function data_exponents(ds::Dataset55)
    # Beyond these types, the codes do not have the same meaning as in dataset 58, or the unit is not defined.
    if ds.spec_dtype == 0
        return nothing, "the specific data type is unknown (0)"
    elseif ds.spec_dtype == 1
        return nothing, "the specific data type is General (1) and a Dataset55 does not give its unit"
    elseif ds.spec_dtype == 13
        return nothing, "the specific data type 13 is a strain energy density, or an excitation force in the files of I-DEAS Test"
    elseif !(ds.spec_dtype in (2, 3, 4, 5, 8, 9, 11, 12, 15))
        return nothing, "the unit of the specific data type $(ds.spec_dtype) is not known"
    end

    # An element force (4) has the unit of a reaction force (9)
    spec_dtype = ds.spec_dtype == 4 ? 9 : ds.spec_dtype

    # 6 DOF vector: X, Y, Z, Rx, Ry, Rz
    exponents = [unit_exponents(spec_dtype, ds.data_charac == 3 && i in 4:6) for i in axes(ds.data, 1)]
    return check_temperature(exponents)
end

function check_temperature(exponents)
    temperature = exponents isa Tuple ? exponents[3] : maximum(last, exponents, init = 0)
    iszero(temperature) && return exponents, ""
    return nothing, "the conversion of temperatures is not implemented"
end
