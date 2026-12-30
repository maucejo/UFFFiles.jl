#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Helper functions])
#metadata((description: "Convert units, gather datasets in matrices and inspect universal files.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[Functions to inspect the datasets and prepare them for your analyses.]

= Convert to SI units

```julia
data = readuff("path/to/your/file.uff")

# With the factors of the Dataset164 of the file
report = convert_to_si!(data)
```

The function converts what it can and leaves the other datasets unchanged, with a warning. The report tells what happened to each dataset:

```julia
report.converted     # datasets converted to SI units
report.already_si    # nothing to convert: no unit, or factors equal to 1
report.skipped       # datasets that cannot be converted, still in their original units
report.warnings      # everything that must be checked

for entry in report.skipped
    println(entry.index, " ", entry.type, ": ", entry.reason)
end
```

If all the data must be in SI units, ask for an error instead. The verification comes first: when the error is thrown, no dataset has been modified.

```julia
convert_to_si!(data; strict = true)
```

If the file has no dataset 164, give the conversion factors yourself:

```julia
ds164 = Dataset164(9, "User Defined", 2, 3.28084, 0.224809, 1., 273.15) # foot, pound-force
convert_to_si!(data, ds164)

# Convert only some of the datasets
convert_to_si!(view(data, 1:2), ds164)
```

The factors are those of the dataset 164: the values of the file are _divided_ by them. Here, 1 m = 3.28084 ft and 1 N = 0.224809 lbf.

// api:begin docs convert_to_si! ConversionReport
#api("Function", tone: "purple", [== `convert_to_si!` <convert_to_si>])[
```julia
convert_to_si!(data; strict = false)
convert_to_si!(data, ds164; strict = false)
```

Converts to SI units, in place, all the datasets of `data` that can be converted, and returns a report. The datasets that cannot be converted are left unchanged and signaled by a warning: _check the report_ before considering that all the data are in SI units.

Note that the mass is defined as F/a and its units will be determined by F & a

*Input*

- `data`: A vector of UFF datasets, or a single dataset (then `ds164` is required).
- `ds164`: A `Dataset164` that provides the conversion factors. It is not modified, unless it belongs to `data`.
- `strict`: If `true`, throws an `ArgumentError` if a dataset cannot be converted entirely. The verification is done before the conversion: when the error is thrown, no dataset has been modified.

*Output*

- `report`: A `ConversionReport`, with the fields `converted`, `already_si`, `skipped` and `warnings`.

*Notes*

The factors are those of the last `Dataset164` that precedes the dataset in `data`. Before the first one, they are those of `ds164` or, if it is not given, those of the first `Dataset164` of `data`. If there is no factor at all, the data are supposed to be in SI units, with a warning.

After the conversion, the length and force factors of each `Dataset164` of `data` are equal to 1. Converting twice, or converting a file written after a conversion, therefore does not change the data. _This does not hold for the factors given by_ `ds164`: they are applied at each call. The original factors of the skipped datasets are kept in the report only.

A `Dataset58` whose abscissa or z-axis value has a unit of length or force is _replaced_ in `data` by a converted copy, since these numbers cannot be modified in place. The original dataset is not modified: use `data[i]` after the conversion, not a variable defined before. For the same reason, convert a part of a vector with `view(data, 1:2)`, not with the copy `data[1:2]`.

The temperatures and the modal masses are not converted, nor the data whose unit is not given by the specification, such as the heat flux or the stress resultants of a `Dataset2414`. The labels of the axes are not modified.

`convert_to_si!.(data, Ref(ds164))` converts each dataset separately. The abscissa and the z-axis value are then not converted, and a `Dataset164` of `data` is not modified and its factors overwrite those of `ds164`.

]
#api("Type", tone: "blue", [== `ConversionReport` <ConversionReport>])[
The result of `convert_to_si!`: what was converted, what was not, and why.

*Fields*

#fields(
  ([`converted`], [`Vector{<:NamedTuple}`], [Datasets converted to SI units, whole or in part (see `warnings`)]),
  ([`already_si`], [`Vector{<:NamedTuple}`], [Datasets left unchanged because there is nothing to convert: no data with a unit of length or force, or conversion factors equal to 1]),
  ([`skipped`], [`Vector{<:NamedTuple}`], [Datasets that cannot be converted, left unchanged in their original units]),
  ([`warnings`], [`Vector{<:NamedTuple}`], [What must be checked: skipped datasets, quantities not converted in a converted dataset, missing conversion factors]),
)

*Note*

The named tuples are `(index, type, reason, conversion_length, conversion_force)`: position and type of the dataset, explanation, and factors that apply to its original units (to be divided by).

]
// api:end

= Gather datasets in a matrix

The function handles datasets 55 and 58. All the datasets of the vector must have the same type and the same number of points.

```julia
data = readuff("path/to/your/file.uff")

# Mode shapes or responses at nodes: one column per dataset
shapes, x = collect_to_mat(filter(d -> d isa Dataset55, data))

# Measured functions: one row per dataset
H, freq = collect_to_mat(filter(d -> d isa Dataset58, data))
```

// api:begin docs collect_to_mat
#api("Function", tone: "purple", [== `collect_to_mat` <collect_to_mat>])[
```julia
collect_to_mat(dataset::Vector{<:Dataset55})
collect_to_mat(dataset::Vector{<:Dataset58})
```

Converts a vector of Dataset55 objects into a matrix of data values and a vector of corresponding x-values based on the analysis type.

*Input*

#fields(
  ([`dataset`], [`Vector{<:Dataset55}`], [or `dataset::Vector{<:Dataset58}`: A vector of Dataset55 or Dataset58 objects to be converted]),
)

*Outputs*

#fields(
  ([`mat`], [`VecOrMat{dtype}`], [A matrix where each column corresponds to a dataset's data values.]),
  ([`x`], [`Vector{xtype}`], [Vector of x-values corresponding to each dataset based on its analysis type.]),
)

*Note*

- `dtype` and `xtype` depend on the dataset's `dtype` and `analysis_type` respectively.
- An `ArgumentError` is thrown if the datasets are not compatible: `analysis_type`, `dtype`, `node_number` and size of the data for Dataset55; `ord_dtype`, number of points, `abs_spacing_type` and abscissa for Dataset58.

]
// api:end

= Gather frequency response functions <frf>

`frf_matrix` selects the frequency response functions of a file and sorts them by output and input:

```julia
data = readuff("path/to/your/file.uff")
convert_to_si!(data) # if necessary, the units are not converted by frf_matrix

(; H, freq, outputs, inputs) = frf_matrix(data)

H[2, 1, :]   # response at outputs[2] to an excitation at inputs[1]
outputs[2]   # (node, direction)
```

By default, the functions are those of the file, even if a sensor or a force is oriented in a negative direction. With `normalize_sign = true`, they are all expressed in the positive directions:

#table(
  columns: 3,
  table.header([Response], [Reference], [Factor]),
  [+Z (`3`)], [+Z (`3`)], [+1],
  [−Z (`-3`)], [+Z (`3`)], [−1],
  [+Z (`3`)], [−Z (`-3`)], [−1],
  [−Z (`-3`)], [−Z (`-3`)], [+1],
)

// api:begin docs frf_matrix
#api("Function", tone: "purple", [== `frf_matrix` <frf_matrix>])[
```julia
frf_matrix(datasets; normalize_sign = false)
```

Gathers the frequency response functions of a vector of datasets in a three-dimensional array.

*Input*

- `datasets`: A vector of datasets. Only the `Dataset58` whose function type is 4 (Frequency Response Function) are used.
- `normalize_sign::Bool`: If `true`, the functions measured in a negative direction are expressed in the positive one: they are multiplied by the product of the signs of the response and reference directions, and the directions returned are positive. A direction of 0 (scalar) counts as positive. The datasets are not modified.

*Output*

A named tuple `(; H, freq, outputs, inputs)`:

- `H`: Array of size `(number of outputs, number of inputs, number of frequencies)`
- `freq`: Vector of frequencies
- `outputs`, `inputs`: Vectors of `(node, direction)` of the responses and of the references, sorted by node, then by axis (absolute value of the direction), the positive direction first

*Notes*

- An `ArgumentError` is thrown if the abscissas differ, or if a pair of output and input appears several times.
- If a pair is missing, the corresponding values of `H` are `NaN`, with a warning.
- The units are not converted: call `convert_to_si!` before if necessary.

]
// api:end

= Quantities with units <units>

If #link("https://github.com/JuliaPhysics/Unitful.jl")[Unitful.jl] is loaded, `with_units` returns the abscissa and the data of a `Dataset58`, or the coordinates of the nodes, with their SI units:

```julia
using UFFFiles, Unitful

data = readuff("path/to/your/file.uff")
convert_to_si!(data)

frf = data[3]
abscissa, H = with_units(frf)
```

// api:begin docs with_units
#api("Function", tone: "purple", [== `with_units` <with_units>])[
```julia
with_units(ds::Dataset58, ds164 = nothing) -> (; abscissa, data)
with_units(ds::Union{Dataset15, Dataset2411}, ds164 = nothing) -> Matrix
```

Returns the abscissa and the data of a function, or the coordinates of the nodes, as quantities of Unitful.jl in SI units. _Unitful must be loaded_: `using UFFFiles, Unitful`.

*Input*

- `ds`: The dataset. It is not modified.
- `ds164`: The `Dataset164` of the file, whose factors convert the values to SI units. Without it, the values must already be in SI units, for example after `convert_to_si!`.

*Note*

The units are those of the specific data types of the dataset, in the direction of the function: for example `m*s^-2*N^-1` for an acceleration divided by an excitation force. An `ArgumentError` is thrown if the specification does not give the unit: unknown (0) or General (1) specific data type, temperatures, heat fluxes, spectral densities, etc.

]
// api:end

= Plots <plots>

If a backend of #link("https://docs.makie.org")[Makie] is loaded, the functions, the nodes and the trace lines can be plotted directly:

```julia
using UFFFiles, CairoMakie # or GLMakie

data = readuff("path/to/your/file.uff")
frf, nodes, trace = data[3], data[4], data[5] # Dataset58, Dataset15 or Dataset2411, Dataset82

lines(frf; axis = (yscale = log10, xlabel = "Frequency (Hz)"))
scatter(nodes)
lines(nodes, trace)
```

The modulus is plotted if the data are complex. To plot something else, use the data: `lines(angle.(frf.data))`. The coordinates of the nodes are those of the file: the coordinate systems are not applied.

= Check the datasets

`validate` looks for inconsistencies, without throwing any error. The result is empty if no problem is found:

```julia
data = readuff("path/to/your/file.uff")

for problem in validate(data)
    println(problem.index, " ", problem.level, " ", problem.field, ": ", problem.message)
end
```

// api:begin docs validate
#api("Function", tone: "purple", [== `validate` <validate>])[
```julia
validate(ds)
validate(data)
```

Checks the consistency of a dataset, or of all the datasets of a vector, and returns the list of the problems. No error is thrown.

*Input*

- `ds`: A dataset.
- `data`: A vector of datasets.

*Output*

- A vector of named tuples `(level, field, message)`, or `(index, level, field, message)` for a vector of datasets, where `index` is the position of the dataset. The vector is empty if no problem is found. The level is `:error` if the dataset is not consistent or cannot be written correctly, and `:warning` if it must be checked.

*Notes*

Only the following points are checked:

- `Dataset58`: number of points, spacing, abscissa and type of the data;
- vector of datasets: the nodes used in `Dataset55`, `Dataset58`, `Dataset82` and `Dataset2412` exist in a `Dataset15` or a `Dataset2411` of the vector, if there is one.

]
// api:end

= Get the connectivity matrix

```julia
# readuff returns a vector of datasets
elements = readuff("path/to/your/file2412.uff")[1]
connectivity = connectivity_matrix(elements)
```

// api:begin docs connectivity_matrix
#api("Function", tone: "purple", [== `connectivity_matrix` <connectivity_matrix>])[
```julia
connectivity_matrix(dataset::Dataset2412)
```

Returns the connectivity matrix for a Dataset2412 object, where each row corresponds to an element and each column corresponds to a node. Missing values are filled with `-1`.

*Input*

#fields(
  ([`dataset`], [`Dataset2412`], [The Dataset2412 object to extract connectivity from.]),
)

*Output*

- `Matrix{Int}`: A matrix representing the connectivity of elements to nodes.

]
// api:end

= Get the type of a dataset

```julia
data = readuff("path/to/your/file.uff")

dataset_type(data[1])     # one dataset
dataset_type.(data)       # all the datasets of the file
```

// api:begin docs dataset_type
#api("Function", tone: "purple", [== `dataset_type` <dataset_type>])[
```julia
dataset_type(data::UFFDataset)
```

Returns the dataset type presents in a UFFDataset object.

*Input*

#fields(
  ([`data`], [`UFFDataset`], [The UFFDataset object to extract types from.]),
)

*Output*

- `Symbol`: A vector containing the dataset types.

]
// api:end

= Display the specification of a dataset

This function gives access to the documentation of the datasets, originally written by the Structural Dynamics Research Corporation (SDRC) in the late 1960s and early 1970s.

```julia
srdc_doc(Dataset15())
```

// api:begin docs srdc_doc
#api("Function", tone: "purple", [== `srdc_doc` <srdc_doc>])[
```julia
srdc_doc(data::UFFDataset)
```

Displays the documentation developed by the SRDC (Structural Dynamics Research Corporation) for a given dataset type.

*Input*

#fields(
  ([`data`], [`UFFDataset`], [An instance of a UFF dataset type (e.g., Dataset15, Dataset18, etc.).]),
)

*Output*

- Displays the documentation for the SRDC of the specified dataset type.

]
// api:end

= List the supported datasets

```julia
supported_datasets()
```

// api:begin docs supported_datasets
#api("Function", tone: "purple", [== `supported_datasets` <supported_datasets>])[
```julia
supported_datasets()
```

Returns a vector of supported UFF dataset types.

]
// api:end

= List the supported file extensions

```julia
supported_file_extensions()
```

// api:begin docs supported_file_extensions
#api("Function", tone: "purple", [== `supported_file_extensions` <supported_file_extensions>])[
```julia
supported_file_extensions()
```

Returns a vector of supported UFF file extensions.

]
// api:end
