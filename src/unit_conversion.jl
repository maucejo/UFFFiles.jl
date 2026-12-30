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

A `Dataset58` whose abscissa or z-axis value has a unit of length or force is *replaced* in `data` by a converted copy, since these numbers cannot be modified in place. The original dataset is not modified: use `data[i]` after the conversion, not a variable defined before. For the same reason, convert a part of a vector with `view(data, 1:2)`, not with the copy `data[1:2]`.

The temperatures and the modal masses are not converted, nor the data whose unit is not given by the specification, such as the heat flux or the stress resultants of a `Dataset2414`. The labels of the axes are not modified.

`convert_to_si!.(data, Ref(ds164))` converts each dataset separately. The abscissa and the z-axis value are then not converted, and a `Dataset164` of `data` is not modified and its factors overwrite those of `ds164`.
"""
function convert_to_si!(data::AbstractVector{<:UFFDataset}, ds164::Union{Dataset164, Nothing} = nothing; strict::Bool = false)
    return convert_datasets!(data, ds164, strict, true)
end

# `replaceable`: the elements of `data` can be replaced, which is required to convert the abscissa and the z-axis
function convert_datasets!(data, ds164, strict, replaceable)
    report = ConversionReport(ReportEntry[], ReportEntry[], ReportEntry[], ReportEntry[])
    incomplete = ReportEntry[]
    conversions = Tuple{Int, UFFDataset, Any, Any}[]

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
        axes_exponents, issues = convertible_axes(ds)
        if isnothing(exponents)
            push!(report.skipped, entry(reason))
        elseif !has_unit(exponents) && !has_unit(axes_exponents) && isempty(issues)
            push!(report.already_si, entry("no data with a unit of length or force"))
        elseif !all(x -> isfinite(x) && x > 0, (L, F))
            push!(report.skipped, entry("the conversion factors are not valid"))
        else
            factors = exponents isa Tuple ? unit_factor(exponents, L, F) : unit_factor.(exponents, L, F)
            axes_factors = unit_factor.(axes_exponents, L, F)
            convert_axes = any(!isone, axes_factors)
            if convert_axes && !replaceable
                push!(issues, "the abscissa or the z-axis value is not converted, only the datasets of a vector can be converted entirely")
                convert_axes = false
            end
            copy_si = convert_axes ? converted_copy(ds, factors, axes_factors) : nothing
            if convert_axes && !(copy_si isa eltype(data))
                push!(issues, "the abscissa or the z-axis value is not converted, since the vector cannot contain a dataset of type $(typeof(copy_si)): use a Vector{UFFFiles.UFFDataset}")
                convert_axes = false
            end
            append!(issues, unconverted_quantities(ds))

            if unknown_factors
                push!(report.already_si, entry("no conversion factors: the data are supposed to be in SI units"))
                push!(report.warnings, last(report.already_si))
            elseif L == F == 1
                push!(report.already_si, entry("the conversion factors are equal to 1"))
            elseif ds isa Dataset164 || convert_axes || any(!isone, factors)
                push!(report.converted, entry(""))
                push!(conversions, (index, ds, factors, convert_axes ? copy_si : nothing))
                append!(incomplete, entry.(issues))
            elseif isempty(issues)
                push!(report.already_si, entry("the conversion factors are equal to 1"))
            else
                push!(report.skipped, entry(join(issues, ", ")))
            end
        end
    end

    append!(report.warnings, report.skipped, incomplete)
    sort!(report.warnings, by = e -> e.index)

    if strict && !(isempty(report.skipped) && isempty(incomplete))
        messages = summarize(sort!([report.skipped; incomplete], by = e -> e.index))
        throw(ArgumentError("Conversion to SI units impossible, nothing was modified:\n  " * join(messages, "\n  ")))
    end

    # Step 2: conversion
    for (index, ds, factors, copy_si) in conversions
        if isnothing(copy_si)
            apply_factors!(ds, factors)
        else
            data[index] = copy_si
        end
    end

    isempty(report.warnings) || @warn "Conversion to SI units, to be checked:\n" * join(summarize(report.warnings), "\n")

    return report
end

convert_to_si!(ds::UFFDataset, ds164::Dataset164; strict::Bool = false) = convert_datasets!([ds], ds164, strict, false)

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
conversion_exponents(::Union{Dataset15, Dataset18, Dataset2411, Dataset2420}) = (1, 0, 0), ""
conversion_exponents(::Dataset164) = (1, 1, 0), ""
conversion_exponents(::UFFDataset) = nothing, "this type of dataset is not supported"

function conversion_exponents(ds::Union{Dataset55, Dataset58, Dataset2414})
    exponents, reason = data_exponents(ds)
    if !isnothing(exponents) && has_unit(exponents)
        for array in data_arrays(ds)
            if eltype(array) <: Union{Integer, Rational, Complex{<:Integer}} || array isa AbstractRange
                return nothing, "the data, of type $(typeof(array)), cannot be modified in place"
            end
        end
    end

    return exponents, reason
end

"""
    convertible_axes(ds)

Returns the exponents of the units of the abscissa and of the z-axis value, and the reasons why some of them cannot be converted. The exponents are zero if there is nothing to convert.
"""
convertible_axes(::UFFDataset) = [(0, 0, 0), (0, 0, 0)], String[]

function convertible_axes(ds::Dataset58)
    rotation = any(dir -> abs(dir) in 4:6, (ds.resp_dir, ds.ref_dir))
    issues = String[]
    axes58 = (
        ("abscissa", ds.abs_spec_dtype, (ds.abs_len_unit_exp, ds.abs_force_unit_exp, ds.abs_temp_unit_exp)),
        ("z-axis value", iszero(ds.zval) ? 0 : ds.z_spec_dtype, (ds.z_len_unit_exp, ds.z_force_unit_exp, ds.z_temp_unit_exp))
    )
    exponents = map(axes58) do (name, spec_dtype, general)
        spec_dtype == 20 && return (0, 0, 0) # Order
        axis = unit_exponents(spec_dtype, false, general)
        if isnothing(axis)
            push!(issues, "the $name is not converted, the unit of its specific data type $spec_dtype is not known")
        elseif !iszero(axis[3])
            push!(issues, "the $name is not converted, the conversion of temperatures is not implemented")
        elseif rotation && axis != unit_exponents(spec_dtype, true, general)
            # The direction of an axis is not given
            push!(issues, "the $name is not converted, it can be a translation or a rotation")
        else
            return axis
        end
        return (0, 0, 0)
    end

    return collect(exponents), issues
end

# Arrays of numbers of a dataset. Those of a Dataset2414 are gathered in a vector if the data are not at nodes
data_arrays(ds::Union{Dataset55, Dataset58}) = (ds.data,)
data_arrays(ds::Dataset2414) = eltype(ds.data_value) <: AbstractArray ? ds.data_value : (ds.data_value,)

# Other quantities of a converted dataset that remain in their original units
unconverted_quantities(::UFFDataset) = String[]

unconverted_quantities(ds::Dataset55) = unconverted_modal_quantities(ds.r8)
unconverted_quantities(ds::Dataset2414) = unconverted_modal_quantities(ds.real_analysis_type)

function unconverted_modal_quantities(record)
    names = filter(name -> startswith(string(name), r"modal_mass|(real|imag)_modal"), collect(keys(record)))
    all(name -> iszero(record[name]), names) && return String[]
    return ["the modal mass, or the modal A and B, are not converted"]
end

# The structure is immutable: the numbers of the axes can only be changed in a copy
function converted_copy(ds::Dataset58, factor, (abs_factor, z_factor))
    scale(x, a) = float(eltype(x)) == eltype(x) ? convert.(eltype(x), x .* a) : x .* a
    converted = (
        abs_min = ds.abs_min*abs_factor,
        abs_increment = ds.abs_increment*abs_factor,
        zval = ds.zval*z_factor,
        abscissa = isempty(ds.abscissa) ? copy(ds.abscissa) : scale(ds.abscissa, abs_factor),
        data = isone(factor) ? copy(ds.data) : scale(ds.data, factor)
    )
    return with_fields(ds, converted)
end

apply_factors!(ds::Union{Dataset15, Dataset2411}, factor) = ds.node_coords .*= factor
apply_factors!(ds::Union{Dataset55, Dataset58}, factors) = ds.data .*= factors

# The factors are given for each component. If there are several layers, the components are repeated.
function apply_factors!(ds::Dataset2414, factors)
    for array in data_arrays(ds), (j, column) in enumerate(axes(array, ndims(array)))
        factor = factors[mod1(j, length(factors))]
        selectdim(array, ndims(array), column:column) .*= factor
    end
end

function apply_factors!(ds::Dataset18, factor)
    for vectors in (ds.cs_origin, ds.cs_x, ds.cs_xz), vector in vectors
        vector .*= factor
    end
end

# Only the origin has a unit, the other rows are direction cosines
function apply_factors!(ds::Dataset2420, factor)
    for matrix in ds.cs_matrix
        matrix[4, :] .*= factor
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

# Coherence, partial coherence and multiple coherence: no unit, whatever the specific data types
const COHERENCES = (6, 21, 26)

# The factors of dataset 164 divide the values
unit_factor((len, force, _), L, F) = 1/(float(L)^len * float(F)^force)

"""
    data_exponents(ds)

Returns the exponents `(length, force, temperature)` of the unit of the data of a Dataset55 or a Dataset58 and an empty string, or `nothing` and the reason why the data cannot be converted. For a Dataset55, there is one tuple of exponents per row of the data.
"""
function data_exponents(ds::Dataset58)
    ds.func_type in COHERENCES && return (0, 0, 0), ""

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
    elseif !(ds.spec_dtype in (2, 3, 4, 5, 7, 8, 9, 10, 11, 12, 15))
        return nothing, "the unit of the specific data type $(ds.spec_dtype) is not known"
    end

    # 6 DOF vector: X, Y, Z, Rx, Ry, Rz
    exponents = [result_exponents(ds.spec_dtype, ds.data_charac == 3 && i in 4:6) for i in axes(ds.data, 1)]
    return check_temperature(exponents)
end

function data_exponents(ds::Dataset2414)
    if ds.data_characteristic == 6 # Fx, Fy, Fxy, Mx, My, Mxy, Vx, Vy
        return nothing, "the unit of the stress resultants is not known"
    elseif isnothing(result_exponents(ds.result_type, false))
        return nothing, "the unit of the result type $(ds.result_type) is not known"
    end

    # 6 DOF vector: X, Y, Z, Rx, Ry, Rz, for each layer
    ncomponents = ds.data_characteristic == 3 ? 6 : 1
    return check_temperature([result_exponents(ds.result_type, i > 3) for i in 1:ncomponents])
end

"""
    result_exponents(result_type, is_rotation)

Returns the exponents `(length, force, temperature)` of the unit of a result type of dataset 2414, or `nothing` if it is not known. The types 2 to 12 and 15 are also those of dataset 55.
"""
function result_exponents(result_type, is_rotation)
    if result_type in (7, 10)                         # Strain energy, kinetic energy
        return (1, 1, 0)                              # Force * length, see dataset 58, Addendum A
    elseif result_type in (28, 29, 30)                # Length, area, volume
        return (result_type - 27, 0, 0)
    end

    # Specific data type of dataset 58 for the same quantity
    spec_dtype = if result_type in (2, 19, 37, 47)    # Stress, ply stress, dynamic stress at nodes, stress component
        2
    elseif result_type in (3, 20, 34, 35)             # Strain, ply strain, plastic strain, creep strain
        3
    elseif result_type in (4, 9, 32)                  # Element force, reaction force, constraint forces
        9
    elseif result_type in (5, 8, 11, 12)              # Temperature, displacement, velocity, acceleration
        result_type
    elseif result_type in (15, 301)                   # Hydro-static pressure, sound pressure
        15
    elseif result_type == 31                          # Mass
        16
    else
        return nothing
    end

    return unit_exponents(spec_dtype, is_rotation)
end

function check_temperature(exponents)
    temperature = exponents isa Tuple ? exponents[3] : maximum(last, exponents, init = 0)
    iszero(temperature) && return exponents, ""
    return nothing, "the conversion of temperatures is not implemented"
end
