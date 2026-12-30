"""
    dataset_type(data::UFFDataset)

Returns the dataset type presents in a UFFDataset object.

**Input**
- `data::UFFDataset`: The UFFDataset object to extract types from.

**Output**
- `Symbol`: A vector containing the dataset types.
"""
function dataset_type(data::UFFDataset)
    # Function to get the types of UFF datasets in a vector
    return data.type
end

"""
    supported_datasets()

Returns a vector of supported UFF dataset types.
"""
function supported_datasets()
    # Returns a vector of supported UFF dataset types
    return ["15", "18", "55", "58", "58b", "82", "151", "164", "1858", "2411", "2412", "2414", "2420"]
end

"""
    supported_file_extensions()

Returns a vector of supported UFF file extensions.
"""
function supported_file_extensions()
    # Returns a vector of supported UFF file extensions
    return ["unv", "uff", "uf", "bunv", "ufb", "buf"]
end

"""
    connectivity_matrix(dataset::Dataset2412)

Returns the connectivity matrix for a Dataset2412 object, where each row corresponds to an element and each column corresponds to a node. Missing values are filled with `-1`.

**Input**
- `dataset::Dataset2412`: The Dataset2412 object to extract connectivity from.

**Output**
- `Matrix{Int}`: A matrix representing the connectivity of elements to nodes.
"""
function connectivity_matrix(dataset::Dataset2412)
    connectivity = dataset.connectivity
    max_nodes = maximum(length.(connectivity))

    mat = fill(-1, length(connectivity), max_nodes)
    for (i, conn) in enumerate(connectivity)
        mat[i, 1:length(conn)] .= conn
    end

    return mat
end

"""
    collect_to_mat(dataset::Vector{<:Dataset55})
    collect_to_mat(dataset::Vector{<:Dataset58})

Converts a vector of Dataset55 objects into a matrix of data values and a vector of corresponding x-values based on the analysis type.

**Input**
- `dataset::Vector{<:Dataset55}` or `dataset::Vector{<:Dataset58}`: A vector of Dataset55 or Dataset58 objects to be converted

**Outputs**
- `mat::VecOrMat{dtype}`: A matrix where each column corresponds to a dataset's data values.
- `x::Vector{xtype}`: Vector of x-values corresponding to each dataset based on its analysis type.

**Note**
- `dtype` and `xtype` depend on the dataset's `dtype` and `analysis_type` respectively.
- An `ArgumentError` is thrown if the datasets are not compatible: `analysis_type`, `dtype`, `node_number` and size of the data for Dataset55; `ord_dtype`, number of points, `abs_spacing_type` and abscissa for Dataset58.
"""
function collect_to_mat(dataset)
    dtype = dataset_type.(dataset)

    if all(dtype .== :Dataset55)
        return dataset55_to_mat(dataset)
    elseif all(dtype .== :Dataset58)
        return dataset58_to_mat(dataset)
    else
        throw(ArgumentError("collect_to_mat only supports Dataset55 and Dataset58 types."))
    end
end

function dataset55_to_mat(dataset)
    check_compatibility(dataset, (
        "analysis_type" => ds -> ds.analysis_type,
        "dtype" => ds -> ds.dtype,
        "node_number" => ds -> ds.node_number,
        "size of the data" => ds -> size(ds.data)
    ))

    # Convert Dataset55 to Matrix
    ndatasets = length(dataset)
    ndata_per_dataset = length(dataset[1].data)

    analysis_type = dataset[1].analysis_type
    if analysis_type == 3
        xtype = ComplexF64
    else
        xtype = Float64
    end

    dtype = if dataset[1].dtype == 5
        ComplexF64
    else
        Float64
    end

    x = Vector{xtype}(undef, ndatasets)
    mat = Matrix{dtype}(undef, ndata_per_dataset, ndatasets)
    for (i, ds) in enumerate(dataset)
        mat[:, i] .= ds.data[:]

        if analysis_type == 0 || analysis_type == 1
            x[i] = ds.r8.field1
        elseif analysis_type == 2 || analysis_type == 5
            x[i] = ds.r8.freq
        elseif analysis_type == 3
            x[i] = complex(ds.r8.real_eigval, ds.r8.imag_eigval)
        elseif analysis_type == 4
            x[i] = ds.r8.time
        elseif analysis_type == 6
            x[i] = ds.r8.eigval
        else
            throw(ArgumentError("Unsupported analysis type: $analysis_type"))
        end
    end

    return ndatasets == 1 ? vec(mat) : mat, x
end

"""
    dataset58_to_mat(dataset::Vector{<:Dataset58})

Converts a vector of Dataset58 objects into a matrix of data values and a vector of corresponding x-values based on the dataset parameters.

**Input**
- `dataset::Vector{<:Dataset58}`: A vector of Dataset58 objects to be converted

**Outputs**
- `mat::VecOrMat{dtype}`: A matrix where each row corresponds to a dataset's data values.
- `x::Vector{xtype}`: A vector of x-values corresponding to each dataset based on its parameters.

**Note**
- `dtype` and `xtype` depend on the dataset's `ord_dtype`.
- An `ArgumentError` is thrown if `ord_dtype`, the number of points, `abs_spacing_type` or the abscissa differ.
"""
function dataset58_to_mat(dataset)
    check_compatibility(dataset, (
        "ord_dtype" => ds -> ds.ord_dtype,
        "number of points" => ds -> length(ds.data),
        "abs_spacing_type" => ds -> ds.abs_spacing_type
    ))
    for (i, ds) in enumerate(dataset)
        same_abscissa(dataset[1], ds) || throw(ArgumentError("The datasets cannot be gathered: the abscissa of the dataset $i differs from that of the first one."))
    end

    # Convert Dataset58 to Matrix
    ndatasets = length(dataset)
    nx = length(dataset[1].data)
    ord_dtype = dataset[1].ord_dtype

    xtype, dtype = if ord_dtype == 2
            Float32, Float32
    elseif ord_dtype == 4
            Float64, Float64
    elseif ord_dtype == 5
            Float32, ComplexF32
    elseif ord_dtype == 6
            Float64, ComplexF64
    end

    x = if dataset[1].abs_spacing_type == 0 && !isempty(dataset[1].abscissa)
        # Uneven spacing: the abscissa is stored in the dataset
        xtype.(dataset[1].abscissa)
    else
        # Even spacing: nx points starting from abs_min
        range(xtype(dataset[1].abs_min), step = xtype(dataset[1].abs_increment), length = nx)
    end

    mat = Matrix{dtype}(undef, ndatasets, nx)
    for (i, ds) in enumerate(dataset)
        mat[i, :] .= ds.data
    end

    return ndatasets == 1 ? vec(mat) : mat, x
end

function check_compatibility(dataset, fields)
    for (name, value) in fields, (i, ds) in enumerate(dataset)
        if value(ds) != value(dataset[1])
            throw(ArgumentError("The datasets cannot be gathered: $name of the dataset $i differs from that of the first one."))
        end
    end
end

# The tolerance accounts for the rounding of the numbers in the files (six significant digits)
function same_abscissa(ds1, ds2; rtol = 1e-5)
    if ds1.abs_spacing_type == 0 && !(isempty(ds1.abscissa) && isempty(ds2.abscissa))
        length(ds1.abscissa) == length(ds2.abscissa) || return false
        atol = rtol*maximum(abs, ds1.abscissa)
        return all(isapprox(x1, x2; atol) for (x1, x2) in zip(ds1.abscissa, ds2.abscissa))
    end

    return isapprox(ds1.abs_increment, ds2.abs_increment; rtol) &&
           isapprox(ds1.abs_min, ds2.abs_min; rtol, atol = rtol*abs(ds1.abs_increment))
end
