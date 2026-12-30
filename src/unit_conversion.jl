"""
    convert_to_si!(ds)
    convert_to_si!(ds, ds164)

Converts the units of the given UFF dataset `ds` to SI units in place.
Note that the mass is defined as F/a and its units will be determined by F & a

**Input**
- `ds`: A vector of UFF datasets that contains dimensional data to be converted.
- `ds164`: A Dataset164 object that provides conversion factors (default: Dataset164() with SI units).

**Notes**

`convert_to_si!(ds)` reads the last encountered 164 dataset and uses its conversion factors for converting subsequent datasets.

`convert_to_si!(ds, ds164)` provides the conversion factors directly. Worth to use when `ds` does not contain a `Dataset164` or when using broadcasting.

**Output**
- `ds`: Dataset with its data converted to SI units.
"""
function convert_to_si!(datasets::Vector{UFFDataset}, ds164::Dataset164 = Dataset164())
    for ds in datasets
        if replace(string(ds.type), "Dataset" => "") in supported_datasets()
            convert_to_si!(ds, ds164)
        else
            @warn "File type $(ds.type) not support for unit conversions"
        end
    end
end

function convert_to_si!(ds::Dataset15, ds164::Dataset164)
    ds.node_coords ./= ds164.conversion_length
end

function convert_to_si!(ds::Dataset18, ds164::Dataset164)
    ds.cs_origin ./= ds164.conversion_length
    ds.cs_x ./= ds164.conversion_length
    ds.cs_xz ./= ds164.conversion_length
end

function convert_to_si!(ds::Dataset82, ds164::Dataset164) end

function convert_to_si!(ds::Dataset151, ds164::Dataset164) end

function convert_to_si!(ds::Dataset55, ds164::Dataset164)
    exponents, reason = data_exponents(ds)
    if isnothing(exponents)
        @warn "Dataset55 not converted: $reason"
        return
    end

    L, F = ds164.conversion_length, ds164.conversion_force
    ds.data .*= unit_factor.(exponents, L, F)
end

function convert_to_si!(ds::Dataset58, ds164::Dataset164)
    exponents, reason = data_exponents(ds)
    if isnothing(exponents)
        @warn "Dataset58 not converted: $reason"
        return
    end

    # z-axis unit conversion not implemented
    # if abscissa has odd units then complain
    abs_exponents = unit_exponents(ds.abs_spec_dtype, false, (ds.abs_len_unit_exp, ds.abs_force_unit_exp, ds.abs_temp_unit_exp))
    if !isnothing(abs_exponents) && any(!iszero, abs_exponents)
        @warn "Unit Conversion not implemented for abscissa"
    end

    ds.data .*= unit_factor(exponents, ds164.conversion_length, ds164.conversion_force)
end

function convert_to_si!(ds::Dataset164, ds164::Dataset164)
    if ds === ds164
        return
    end

    @warn "A Dataset164 was encountered during unit conversion. Overriding the current values with the new ones."
    ds164.units = ds.units
    ds164.description = ds.description
    ds164.temperature_mode = ds.temperature_mode
    ds164.conversion_length = ds.conversion_length
    ds164.conversion_force = ds.conversion_force
    ds164.conversion_temperature = ds.conversion_temperature
    ds164.conversion_temperature_offset = ds.conversion_temperature_offset
end

function convert_to_si!(ds::Dataset1858, ds164::Dataset164) end

function convert_to_si!(ds::Dataset2411, ds164::Dataset164)
    ds.node_coords ./= ds164.conversion_length
end

function convert_to_si!(ds::Dataset2412, ds164::Dataset164) end

function convert_to_si!(ds::Dataset2414, ds164::Dataset164)
    # To Do

    @warn "Not yet implemented"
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
