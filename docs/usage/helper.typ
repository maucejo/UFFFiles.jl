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

# With the factors of the Dataset164 of the file, or SI factors if there is none
convert_to_si!(data)
```

If the file has no dataset 164, give the conversion factors yourself:

```julia
ds164 = Dataset164(9, "User Defined", 2, 0.3048, 4.44822, 1., 273.15)
convert_to_si!(data, ds164)

# Convert only some of the datasets
convert_to_si!.(data[1:2], Ref(ds164))
```

// api:begin docs convert_to_si!
#api("Function", tone: "purple", [== `convert_to_si!` <convert_to_si>])[
```julia
convert_to_si!(ds)
convert_to_si!(ds, ds164)
```

Converts the units of the given UFF dataset `ds` to SI units in place. Note that the mass is defined as F/a and its units will be determined by F & a

*Input*

- `ds`: A vector of UFF datasets that contains dimensional data to be converted.
- `ds164`: A Dataset164 object that provides conversion factors (default: Dataset164() with SI units).

*Notes*

`convert_to_si!(ds)` reads the last encountered 164 dataset and uses its conversion factors for converting subsequent datasets.

`convert_to_si!(ds, ds164)` provides the conversion factors directly. Worth to use when `ds` does not contain a `Dataset164` or when using broadcasting.

*Output*

- `ds`: Dataset with its data converted to SI units.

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
collect_to_mat(dataset::Vector{Dataset55})
collect_to_mat(dataset::Vector{Dataset58})
```

Converts a vector of Dataset55 objects into a matrix of data values and a vector of corresponding x-values based on the analysis type.

*Input*

#fields(
  ([`dataset`], [`Vector{Dataset55}`], [or `dataset::Vector{Dataset58}`: A vector of Dataset55 or Dataset58 objects to be converted]),
)

*Outputs*

#fields(
  ([`mat`], [`VecOrMat{dtype}`], [A matrix where each column corresponds to a dataset's data values.]),
  ([`x`], [`Vector{xtype}`], [Vector of x-values corresponding to each dataset based on its analysis type.]),
)

*Note*

- `dtype` and `xtype` depend on the dataset's `dtype` and `analysis_type` respectively.
- It is assumed that all datasets in the input vector have the same number of data points and analysis type.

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
