"""
    frf_matrix(datasets; normalize_sign = false)

Gathers the frequency response functions of a vector of datasets in a three-dimensional array.

**Input**
- `datasets`: A vector of datasets. Only the `Dataset58` whose function type is 4 (Frequency Response Function) are used.
- `normalize_sign::Bool`: If `true`, the functions measured in a negative direction are expressed in the positive one: they are multiplied by the product of the signs of the response and reference directions, and the directions returned are positive. A direction of 0 (scalar) counts as positive. The datasets are not modified.

**Output**

A named tuple `(; H, freq, outputs, inputs)`:
- `H`: Array of size `(number of outputs, number of inputs, number of frequencies)`
- `freq`: Vector of frequencies
- `outputs`, `inputs`: Vectors of `(node, direction)` of the responses and of the references, sorted by node, then by axis (absolute value of the direction), the positive direction first

**Notes**

- An `ArgumentError` is thrown if the abscissas differ, or if a pair of output and input appears several times.
- If a pair is missing, the corresponding values of `H` are `NaN`, with a warning.
- The units are not converted: call `convert_to_si!` before if necessary.
"""
function frf_matrix(datasets::AbstractVector{<:UFFDataset}; normalize_sign::Bool = false)
    indices = [i for (i, ds) in enumerate(datasets) if ds isa Dataset58 && ds.func_type == 4]
    isempty(indices) && throw(ArgumentError("There is no frequency response function (Dataset58 with func_type = 4)."))
    frfs = Dataset58[datasets[i] for i in indices]

    reference = first(frfs)
    for (i, ds) in zip(indices, frfs)
        field = if length(ds.data) != length(reference.data)
            "number of points"
        elseif ds.abs_spacing_type != reference.abs_spacing_type
            "abs_spacing_type"
        elseif !same_abscissa(reference, ds)
            "abscissa"
        else
            continue
        end
        throw(ArgumentError("The frequency response functions cannot be gathered: the $field of the dataset $i differs from that of the dataset $(first(indices))."))
    end

    if !allequal((ds.ord_spec_dtype, ds.ord_denom_spec_dtype) for ds in frfs)
        @warn "The frequency response functions do not all have the same physical quantities (ord_spec_dtype, ord_denom_spec_dtype)"
    end

    direction(dir) = normalize_sign ? abs(dir) : dir
    pairs58 = [((ds.resp_node, direction(ds.resp_dir)), (ds.ref_node, direction(ds.ref_dir))) for ds in frfs]
    order((node, dir)) = (node, abs(dir), dir < 0)
    outputs = sort!(unique(first.(pairs58)); by = order)
    inputs = sort!(unique(last.(pairs58)); by = order)
    row = Dict(output => i for (i, output) in enumerate(outputs))
    column = Dict(input => j for (j, input) in enumerate(inputs))

    T = complex(float(mapreduce(ds -> eltype(ds.data), promote_type, frfs)))
    H = fill(T(NaN, NaN), length(outputs), length(inputs), length(reference.data))
    position = zeros(Int, length(outputs), length(inputs)) # Dataset of each pair
    for (index, ds, (output, input)) in zip(indices, frfs, pairs58)
        i, j = row[output], column[input]
        if position[i, j] != 0
            throw(ArgumentError("There are several frequency response functions for the output $output and the input $input: datasets $(position[i, j]) and $index."))
        end
        position[i, j] = index

        negative = normalize_sign && (ds.resp_dir < 0) != (ds.ref_dir < 0)
        H[i, j, :] .= negative ? .-ds.data : ds.data
    end

    missing_pairs = [(outputs[k[1]], inputs[k[2]]) for k in findall(iszero, position)]
    if !isempty(missing_pairs)
        n = length(missing_pairs)
        list = join(("output $output, input $input" for (output, input) in first(missing_pairs, 5)), "; ") * (n > 5 ? "; …" : "")
        @warn "$n missing frequency response function(s), replaced by NaN: $list"
    end

    return (; H, freq = abscissa_values(reference), outputs, inputs)
end

# Abscissa of a dataset 58, in double precision
function abscissa_values(ds::Dataset58)
    ds.abs_spacing_type == 0 && !isempty(ds.abscissa) && return Float64.(ds.abscissa)
    return [ds.abs_min + k*ds.abs_increment for k in 0:length(ds.data)-1]
end
