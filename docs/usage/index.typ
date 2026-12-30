#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Read and write files])
#metadata((description: "Read and write universal files with readuff and writeuff, or with FileIO.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[Two functions are enough to work with universal files: `readuff` and `writeuff`.]

= Read a file <read>

```julia
using UFFFiles

data = readuff("path/to/your/file.uff")
```

`readuff` returns a vector that contains the datasets of the file, in the same order. A dataset is a Julia structure, whose fields depend on the type of the UFF dataset:

```julia
# First dataset of the file, for example a Dataset15
nodes = data[1]

# Coordinates of the nodes
nodes.node_coords
```

To read only some types of datasets, give their numbers. The other ones are skipped without being parsed:

```julia
functions = readuff("path/to/your/file.uff"; datasets = 58)
data = readuff("path/to/your/file.uff"; datasets = [15, 55])
```

`readuff` also reads any stream, for example a downloaded or compressed file:

```julia
data = open(readuff, "path/to/your/file.uff")
```

The fields of each type are described in the #link("../datasets/index.html")[pages of the datasets].

#calepin.elements.callout(kind: "note")[
  `UFFDataset` is an abstract type that represents a generic UFF dataset. Each dataset type, such as `Dataset15` or `Dataset58`, is one of its concrete subtypes.
]

// api:begin docs readuff
#api("Function", tone: "purple", [== `readuff` <readuff>])[
```julia
readuff(filename::AbstractString; keep_unknown = false, datasets = nothing) -> Vector{UFFDataset}
readuff(io::IO; keep_unknown = false, datasets = nothing) -> Vector{UFFDataset}
```

Reads a UFF (Universal File Format) file, or a stream, and parses its contents into a vector of UFFDataset objects.

*Input*

- `filename::AbstractString`: The path to the UFF file to be read.
- `io::IO`: The stream to be read, from its current position.
- `keep_unknown::Bool`: If `true`, the datasets that are not supported are returned as `RawDataset`, that `writeuff` writes without any change. Otherwise, they are skipped with a warning.
- `datasets`: The number of the datasets to be read, or a collection of numbers, for example `[55, 58]`. The other ones are skipped without being parsed. The number 58 includes the binary datasets 58b. By default, all the datasets are read.

*Output*

#fields(
  ([`data`], [`Vector{UFFDataset}`], [A vector containing the parsed UFF datasets.]),
)

If a dataset cannot be read, a `UFFParseError` gives its number and its position in the file.

]
// api:end

= Read a large file <iterate>

`eachuff` reads one dataset at a time, so that the whole file is never in memory:

```julia
for dataset in eachuff("path/to/your/file.uff"; datasets = 58)
    println(dataset.resp_node, " ", dataset.resp_dir)
end
```

// api:begin docs eachuff
#api("Function", tone: "purple", [== `eachuff` <eachuff>])[
```julia
eachuff(filename::AbstractString; keep_unknown = false, datasets = nothing)
eachuff(io::IO; keep_unknown = false, datasets = nothing)
```

Returns an iterator that reads the datasets of a file, or of a stream, one at a time. A large file can thus be processed without being entirely in memory.

The arguments are those of `readuff`. The iterator can be used only once. The file is closed once the last dataset is read, or when an error occurs. To stop before the end, use `open(io -> ..., filename)` and `eachuff(io)`, so that the file is closed.

*Example*

```julia
for dataset in eachuff("file.uff"; datasets = 58)
    println(dataset.resp_node, " ", dataset.resp_dir)
end
```

]
// api:end

= Keep the unsupported datasets <unknown>

By default, the datasets that are not #link("../datasets/index.html")[supported] are skipped with a warning, so they are lost if you write the file again. With `keep_unknown = true`, they are returned as `RawDataset` and written without any change:

```julia
data = readuff("path/to/your/file.uff"; keep_unknown = true)
# ... modify some datasets ...
writeuff("path/to/your/new_file.uff", data)
```

// api:begin docs RawDataset
#api("Type", tone: "blue", [== `RawDataset` <RawDataset>])[
A struct containing a UFF dataset that is not supported by the package. Its bytes are kept, so that `writeuff` writes it without any change.

*Fields*

#fields(
  ([`type`], [`Symbol`], [Data set type]),
  ([`name`], [`String`], [Data set name]),
  ([`number`], [`String`], [Number of the dataset, for example "2467"]),
  ([`header`], [`String`], [Whole line that contains the number, with its line break]),
  ([`content`], [`Vector{UInt8}`], [Bytes between the header and the last delimiter]),
  ([`delimiters`], [`Tuple{String, String}`], [Lines that start and end the dataset, with their line breaks]),
)

]
// api:end

= Understand a reading error <errors>

If a dataset cannot be read, the error gives its number and its position in the file:

```text
UFFParseError: the dataset 2411, line 14 of the file, cannot be read (dataset at byte 640).
Only 2 of the 3 fields could be read in the record "  1.0E+00  2.0E+00".
```

// api:begin docs UFFParseError
#api("Type", tone: "blue", [== `UFFParseError` <UFFParseError>])[
The error thrown when a dataset cannot be read.

*Fields*

#fields(
  ([`dataset`], [`String`], [Number of the dataset, for example "58b"]),
  ([`position`], [`Int`], [Position of the dataset in the file: number of bytes that precede its first delimiter]),
  ([`line`], [`Union{Int, Nothing}`], [Number of the line that was read when the error occurred, or `nothing` if it is not known]),
  ([`cause`], [`Exception`], [Original error]),
)

]
// api:end

= Create a dataset <create>

Give the fields by name. The other ones keep their default value:

```julia
H = Dataset58(
    func_type = 4, resp_node = 12, resp_dir = 3, ref_node = 1, ref_dir = 3,
    ord_dtype = 6, num_pts = length(values), abs_spacing_type = 1, abs_increment = 0.5,
    abs_spec_dtype = 18, ord_spec_dtype = 12, ord_denom_spec_dtype = 13,
    data = values,
)
validate(H) # check the consistency before writing
```

= Write a file <write>

```julia
writeuff("path/to/your/file.uff", data)
```

Functions (dataset 58) are written in ASCII by default. For large measurements, the binary format 58b is more compact:

```julia
writeuff("path/to/your/file.uff", data; w58b = true)
```

// api:begin docs writeuff
#api("Function", tone: "purple", [== `writeuff` <writeuff>])[
```julia
writeuff(filename::AbstractString, data::Vector{UFFDataset}; w58b)
```

Writes a vector of UFFDataset objects to a UFF file.

*Input*

#fields(
  ([`filename`], [`AbstractString`], [The path to the UFF file to be written.]),
  ([`datasets`], [`Vector{UFFDataset}`], [A vector containing the UFF datasets to be written.]),
  ([`w58b`], [`Bool`], [Optional flag to indicate if Dataset58 format must be written in binary format (default: false).]),
)

]
// api:end

= Use FileIO <fileio>

`UFFFiles.jl` integrates with the #link("https://github.com/JuliaIO/FileIO.jl")[FileIO.jl] package, so that `load` and `save` can be used with UFF files:

```julia
using UFFFiles, FileIO

data = load("path/to/your/file.uff")
save("path/to/your/output_file.uff", data)
```
