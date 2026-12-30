"""
    RawDataset

A struct containing a UFF dataset that is not supported by the package. Its bytes are kept, so that `writeuff` writes it without any change.

**Fields**
- `type::Symbol`: Data set type
- `name::String`: Data set name
- `number::String`: Number of the dataset, for example "2467"
- `header::String`: Whole line that contains the number, with its line break
- `content::Vector{UInt8}`: Bytes between the header and the last delimiter
- `delimiters::Tuple{String, String}`: Lines that start and end the dataset, with their line breaks
"""
@show_data struct RawDataset <: UFFDataset
    # Fields specific to RawDataset
    type::Symbol                        # Data set type
    name::String                        # Data set name
    number::String                      # Number of the dataset
    header::String                      # Header line
    content::Vector{UInt8}              # Records of the dataset
    delimiters::Tuple{String, String}   # First and last lines

    RawDataset(
        number = "",
        header = lpad(number, 6) * "\n",
        content = UInt8[],
        delimiters = ("    -1\n", "    -1\n")
    ) = new(:RawDataset, "Unsupported dataset", number, header, content, delimiters)
end

RawDataset(block::Block) = RawDataset(block.number, block.header, block.content, (block.opening, block.closing))

"""
    write_dataset(io, dataset::RawDataset)

Write a dataset that is not supported as it was read. If its last delimiter is missing, because the file was truncated, it is added.
"""
function write_dataset(io, dataset::RawDataset)
    opening, closing = dataset.delimiters
    write(io, opening, dataset.header, dataset.content)

    if isempty(closing)
        isempty(dataset.content) || last(dataset.content) == UInt8('\n') || println(io)
        println(io, "    -1")
    else
        write(io, closing)
    end

    return nothing
end
