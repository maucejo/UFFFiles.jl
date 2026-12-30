"""
    readuff(filename::AbstractString; keep_unknown = false, datasets = nothing) -> Vector{UFFDataset}
    readuff(io::IO; keep_unknown = false, datasets = nothing) -> Vector{UFFDataset}

Reads a UFF (Universal File Format) file, or a stream, and parses its contents into a vector of UFFDataset objects.

**Input**
- `filename::AbstractString`: The path to the UFF file to be read.
- `io::IO`: The stream to be read, from its current position.
- `keep_unknown::Bool`: If `true`, the datasets that are not supported are returned as `RawDataset`, that `writeuff` writes without any change. Otherwise, they are skipped with a warning.
- `datasets`: The number of the datasets to be read, or a collection of numbers, for example `[55, 58]`. The other ones are skipped without being parsed. The number 58 includes the binary datasets 58b. By default, all the datasets are read.

**Output**
- `data::Vector{UFFDataset}`: A vector containing the parsed UFF datasets.

If a dataset cannot be read, a `UFFParseError` gives its number and its position in the file.
"""
function readuff(filename::AbstractString; kwargs...)
    check_file_extension(filename)
    return open(io -> readuff(io; kwargs...), filename)
end

readuff(io::IO; kwargs...) = collect(eachuff(io; kwargs...))

"""
    eachuff(filename::AbstractString; keep_unknown = false, datasets = nothing)
    eachuff(io::IO; keep_unknown = false, datasets = nothing)

Returns an iterator that reads the datasets of a file, or of a stream, one at a time. A large file can thus be processed without being entirely in memory.

The arguments are those of `readuff`. The iterator can be used only once. The file is closed once the last dataset is read, or when an error occurs. To stop before the end, use `open(io -> ..., filename)` and `eachuff(io)`, so that the file is closed.

**Example**
```julia
for dataset in eachuff("file.uff"; datasets = 58)
    println(dataset.resp_node, " ", dataset.resp_dir)
end
```
"""
function eachuff(filename::AbstractString; kwargs...)
    check_file_extension(filename)
    return EachUFF(open(filename); close_io = true, kwargs...)
end

eachuff(io::IO; kwargs...) = EachUFF(io; close_io = false, kwargs...)

struct EachUFF{R <: BlockReader, S}
    reader::R
    selection::S # `nothing` or numbers of the datasets
    keep_unknown::Bool
    close_io::Bool
end

function EachUFF(io::IO; close_io, keep_unknown::Bool = false, datasets = nothing)
    return EachUFF(BlockReader(io), dataset_numbers(datasets), keep_unknown, close_io)
end

dataset_numbers(::Nothing) = nothing
dataset_numbers(number::Union{Integer, AbstractString}) = [string(number)]
dataset_numbers(numbers) = String[string(number) for number in numbers]

isselected(number, ::Nothing) = true
isselected(number, selection) = number in selection || (number == "58b" && "58" in selection)

Base.IteratorSize(::Type{<:EachUFF}) = Base.SizeUnknown()
Base.eltype(::Type{<:EachUFF}) = UFFDataset

function Base.iterate(iterator::EachUFF, _ = nothing)
    (; reader, selection, keep_unknown, close_io) = iterator
    close_io && !isopen(reader.io) && return nothing

    try
        while true
            block = next_block!(reader, number -> isselected(number, selection))
            isnothing(block) && break
            dataset = parse_block(block, keep_unknown)
            isnothing(dataset) || return dataset, nothing
        end
    catch
        close_io && close(reader.io)
        rethrow()
    end

    close_io && close(reader.io)
    return nothing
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