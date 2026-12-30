"""
    readuff(filename::AbstractString) -> Vector{UFFDataset}

Reads a UFF (Universal File Format) file and parses its contents into a vector of UFFDataset objects.

**Input**
- `filename::AbstractString`: The path to the UFF file to be read.

**Output**
- `data::Vector{UFFDataset}`: A vector containing the parsed UFF datasets.
"""
function readuff(filename::AbstractString)

    check_file_extension(filename)

    # Initialize an array to hold parsed datasets
    data = Vector{UFFDataset}(undef, 0)
    # https://discourse.julialang.org/t/readline-and-end-of-file/64384/4
    open(filename, "r") do io
        while !eof(io)
            # Look for dataset delimiter, out of the datasets the other lines are ignored
            is_delimiter(readline(io)) || continue

            # Determine dataset type from the following line & mark the position
            mark(io)
            line = readline(io)
            while is_delimiter(line)
                mark(io)
                line = readline(io)
            end

            dtype = strip(first(line, 7))
            if dtype in supported_datasets()
                # Parse the block based on its dataset type
                # https://stackoverflow.com/questions/34016768/julia-invoke-a-function-by-a-given-string/34023458#34023458
                parse_function = getfield(UFFFiles, Symbol("parse_dataset", dtype))
                push!(data, parse_function(io))
            elseif !(isempty(dtype) && eof(io)) # Otherwise, isolated delimiter at the end of the file
                @warn "Unsupported dataset type: $dtype - skipping this dataset"
                while !eof(io) && !is_delimiter(readline(io))
                    # Remove the -1 from the end of this dataset
                end
            end
        end
    end

    return data
end

# FileIO integration
fileio_load(file::File{FileIO.format"UFF"}) = readuff(file.filename)

"""
    writeuff(filename::AbstractString, data::Vector{UFFDataset}; w58b)

Writes a vector of UFFDataset objects to a UFF file.

**Input**
- `filename::AbstractString`: The path to the UFF file to be written.
- `datasets::Vector{UFFDataset}`: A vector containing the UFF datasets to be written.
- `w58b::Bool`: Optional flag to indicate if Dataset58 format must be written in binary format (default: false).
"""
function writeuff(filename::AbstractString, datasets; w58b::Bool = false)
    check_file_extension(filename)

    open(filename, "w") do io
        for dataset in datasets

            # Particular handling for Dataset58b
            if dataset isa Dataset58
                write_dataset(io, dataset, w58b = w58b)
            else
                write_dataset(io, dataset)
            end
        end
    end
end

# FileIO integration
fileio_save(file::File{FileIO.format"UFF"}, data; kwargs...) = writeuff(file.filename, data; kwargs...)

function check_file_extension(filename)
    extension = lstrip(splitext(filename)[2], '.')
    if !(lowercase(extension) in supported_file_extensions())
        throw(ArgumentError("File extension .$extension may not be supported for UFF files."))
    end
end