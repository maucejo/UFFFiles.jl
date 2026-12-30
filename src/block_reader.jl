# The file is first cut into blocks, one per dataset, from its delimiters only. A block is then parsed separately:
# a damaged dataset cannot disturb the reading of the next ones, and a block can be kept or skipped without being parsed.

"""
    BlockReader(io)

Reads the datasets of a stream one after the other, as blocks of bytes. The stream does not need to be seekable.
"""
mutable struct BlockReader{I <: IO}
    io::I
    position::Int # Number of bytes read
    line::Int     # Number of line breaks read, bytes of the binary data included
end

BlockReader(io::IO) = BlockReader(io, 0, 0)

"""
    Block

The bytes of a dataset.

**Fields**
- `number`: Number of the dataset, for example "15" or "58b"
- `position`: Position in the stream of the delimiter that starts the dataset (number of bytes that precede it)
- `line`: Number of the line of this delimiter
- `opening`, `header`, `closing`: First delimiter, line that contains the number and last delimiter, with their line breaks. `closing` is empty if the file is truncated.
- `content`: Bytes between the header and the last delimiter
"""
struct Block
    number::String
    position::Int
    line::Int
    opening::String
    header::String
    content::Vector{UInt8}
    closing::String
end

# Lines are read with their line break, so that nothing is lost
function read_line!(reader)
    line = readline(reader.io; keep = true)
    reader.position += ncodeunits(line)
    reader.line += endswith(line, '\n')
    return line
end

"""
    next_block!(reader, isselected = number -> true) -> Union{Block, Nothing}

Reads the next dataset whose number is selected, or returns `nothing` at the end of the stream. The lines that are not in a dataset are ignored.
"""
function next_block!(reader::BlockReader, isselected = number -> true)
    while !eof(reader.io)
        position, line = reader.position, reader.line + 1
        opening = read_line!(reader)
        is_delimiter(opening) || continue

        # Two successive delimiters: the second one starts the dataset
        header_position, header_line = reader.position, reader.line + 1
        header = read_line!(reader)
        while is_delimiter(header)
            position, line, opening = header_position, header_line, header
            header_position, header_line = reader.position, reader.line + 1
            header = read_line!(reader)
        end

        number = strip(first(header, 7))
        isempty(number) && eof(reader.io) && return nothing # Isolated delimiter at the end of the file

        selected = isselected(number)
        content = IOBuffer()
        closing = read_content!(selected ? content : nothing, reader, header)
        selected && return Block(number, position, line, opening, header, take!(content), closing)
    end

    return nothing
end

# Writes the content of the dataset in `content`, unless it is `nothing`, and returns the last delimiter
function read_content!(content, reader, header)
    keep(bytes) = isnothing(content) || write(content, bytes)

    # The size of the binary data is given by the header, since they can contain the delimiter
    sizes = binary_sizes(header)
    if !isnothing(sizes)
        nlines, nbytes = sizes
        for _ in 1:nlines
            eof(reader.io) && return ""
            keep(read_line!(reader))
        end
        bytes = read(reader.io, nbytes)
        reader.position += length(bytes)
        reader.line += count(==(UInt8('\n')), bytes)
        keep(bytes)
    end

    while !eof(reader.io)
        line = read_line!(reader)
        is_delimiter(line) && return line
        keep(line)
    end

    return ""
end

"""
    binary_sizes(header)

Returns the number of ASCII lines and the number of bytes of the data given by the header of a binary dataset, such as 58b, or `nothing` if the dataset is not binary.
"""
function binary_sizes(header)
    occursin(r"^ *\d+b", header) || return nothing
    count, _, _, _, _, nlines, nbytes = @scanf(header, "%6i%c%6i%6i%12i%12i", Int, Char, Int, Int, Int, Int)
    return count == 6 && nlines >= 0 && nbytes >= 0 ? (nlines, nbytes) : nothing
end

# The whole dataset, without the first delimiter, for the parsers
function block_io(block)
    io = IOBuffer(sizehint = ncodeunits(block.header) + length(block.content) + ncodeunits(block.closing))
    write(io, block.header, block.content, block.closing)
    return seekstart(io)
end
