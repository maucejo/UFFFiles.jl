"""
    readuff(filename::AbstractString; keep_unknown = false) -> Vector{UFFDataset}

Reads a UFF (Universal File Format) file and parses its contents into a vector of UFFDataset objects.

**Input**
- `filename::AbstractString`: The path to the UFF file to be read.
- `keep_unknown::Bool`: If `true`, the datasets that are not supported are returned as `RawDataset`, that `writeuff` writes without any change. Otherwise, they are skipped with a warning.

**Output**
- `data::Vector{UFFDataset}`: A vector containing the parsed UFF datasets.

If a dataset cannot be read, a `UFFParseError` gives its number and its position in the file.
"""
function readuff(filename::AbstractString; keep_unknown::Bool = false)
    check_file_extension(filename)

    # Initialize an array to hold parsed datasets
    data = Vector{UFFDataset}(undef, 0)
    open(filename, "r") do io
        reader = BlockReader(io)
        while true
            block = next_block!(reader)
            isnothing(block) && break
            dataset = parse_block(block, keep_unknown)
            isnothing(dataset) || push!(data, dataset)
        end
    end

    return data
end

# Returns `nothing` if the dataset is skipped
function parse_block(block, keep_unknown)
    if block.number in supported_datasets()
        # Parse the block based on its dataset type
        # https://stackoverflow.com/questions/34016768/julia-invoke-a-function-by-a-given-string/34023458#34023458
        parse_function = getfield(UFFFiles, Symbol("parse_dataset", block.number))
        io = block_io(block)
        # The header of a dataset 58b is read again by its parser
        mark(io)
        readline(io)
        try
            return parse_function(io)
        catch cause
            cause isa InterruptException && rethrow()
            throw(UFFParseError(block, io, cause))
        end
    elseif keep_unknown
        isempty(block.closing) && @warn "The final delimiter \"    -1\" of the dataset $(block.number) is missing"
        return RawDataset(block)
    end

    @warn "Unsupported dataset type: $(block.number) - skipping this dataset"
    return nothing
end

# FileIO integration
fileio_load(file::File{FileIO.format"UFF"}; kwargs...) = readuff(file.filename; kwargs...)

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
        for (i, dataset) in enumerate(datasets)
            # Particular handling for Dataset58b
            if dataset isa Dataset58
                write_dataset(io, dataset, w58b = w58b)
            else
                write_dataset(io, dataset)
            end

            # An unknown dataset read at the end of a file may have no final line break
            if dataset isa RawDataset && last(dataset.delimiters) == "    -1" && i < length(datasets)
                println(io)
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