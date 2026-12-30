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

To keep the datasets of a given type, filter the vector:

```julia
functions = filter(d -> d isa Dataset58, data)
```

The fields of each type are described in the #link("../datasets/index.html")[pages of the datasets].

#calepin.elements.callout(kind: "note")[
  `UFFDataset` is an abstract type that represents a generic UFF dataset. Each dataset type, such as `Dataset15` or `Dataset58`, is one of its concrete subtypes.
]

// api:begin docs readuff
#api("Function", tone: "purple", [== `readuff` <readuff>])[
```julia
readuff(filename::AbstractString) -> Vector{UFFDataset}
```

Reads a UFF (Universal File Format) file and parses its contents into a vector of UFFDataset objects.

*Input*

#fields(
  ([`filename`], [`AbstractString`], [The path to the UFF file to be read.]),
)

*Output*

#fields(
  ([`data`], [`Vector{UFFDataset}`], [A vector containing the parsed UFF datasets.]),
)

]
// api:end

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
