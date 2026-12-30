#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Release notes])
#metadata((description: "What changes in each version of UFFFiles.jl.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

= Unreleased

- The types `Dataset58`, `Dataset55` and `Dataset2414` have parameters: the type of their data (and of the abscissa of a `Dataset58`). Julia then knows the type of `ds.data`, and a loop on the data no longer allocates memory. *This breaks the code that depends on the exact type*:
  - `Vector{Dataset58}` in the signature of a function must be replaced by `Vector{<:Dataset58}`. `ds isa Dataset58` and `f(ds::Dataset58)` do not change;
  - by default, the data and the abscissa are empty arrays of `Float64`, instead of `Any`;
  - a vector whose datasets all have the same type only accepts this type. For example, use `UFFFiles.UFFDataset[ds1, ds2]` to be able to add other datasets.

- The datasets of a file are displayed on one line each, with their main information: `Dataset58(Frequency Response Function, response 12:-3, reference 1:3, 1024 points)`. A single dataset is still displayed with all its fields. *The output of* `print(ds)` *and* `string(ds)` *changes*: use `show(stdout, MIME("text/plain"), ds)` to get the detailed display.

- New function `with_units`, available when Unitful.jl is loaded, to get the data of a `Dataset58` or the coordinates of the nodes with their SI units.

- When Makie is loaded, `lines(ds)` plots a `Dataset58`, `scatter(nodes)` the nodes of a `Dataset15` or a `Dataset2411`, and `lines(nodes, trace)` a trace line (`Dataset82`).

- Faster reading of the ASCII datasets, with the same results. For files of 20 to 40 MB: about 8 times faster for datasets 15, 55 and 2411, 13 times for dataset 2412 and up to 3 times for dataset 58.

- A dataset 15, 55 or 2411 without any node is read as an empty dataset, instead of throwing an error.

- Fix the reading of the numbers of 10 digits that follow another number without any space, in datasets 15, 18, 82, 2411 and 2412. The digits were distributed wrongly between the numbers, without any error.

- `convert_to_si!` no longer changes the data of the coherences (function types 6, 21 and 26 of a `Dataset58`), which have no unit. They were converted if their specific data types were given.

= v1.3.0

- `readuff(file; keep_unknown = true)` returns the datasets that are not supported as `RawDataset`, that `writeuff` writes without any change. By default, they are still skipped with a warning.

- `readuff(file; datasets = [55, 58])` reads only some datasets. The other ones are not parsed.

- `readuff` reads any stream, and the new function `eachuff` reads the datasets one at a time.

- The reading errors are now `UFFParseError`, that gives the number of the dataset, its position in the file and the line. *The type of the errors changes*: the code that caught `ArgumentError`, `BoundsError` or `MethodError` when reading a damaged file must be adapted. An unsupported file extension still throws an `ArgumentError`.

- New function `validate` to check the consistency of a `Dataset58` and the nodes used by the datasets of a file.

- Read the datasets 58b written in big endian.

- New function `frf_matrix` to gather the frequency response functions in an array (outputs, inputs, frequencies), with the option `normalize_sign` for the negative directions.

- New `Dataset2420` (coordinate systems, double precision): reading, writing and conversion of the origins to SI units. *These datasets are now returned by* `readuff`, whereas they were skipped.

- Every dataset can be created with keyword arguments: `Dataset58(func_type = 4, resp_node = 12, data = H)`. The positional constructors do not change.

- `convert_to_si!` converts the `Dataset2414` whose unit is given by the specification, and the energies of a `Dataset55`. *These datasets were left unchanged*.

= v1.2.3

- Fix the reading of `Dataset2414` for static non-linear analyses, whose analysis type is 9.

- Read the real numbers written with the exponent letter `D` of Fortran in every dataset. The exponent was silently ignored, along with the numbers that followed it on the line, in datasets 15, 18, 55, 1858 and 2411, and in the header of datasets 58b. The other datasets threw an error.

- Throw an error when a coordinate is missing or unreadable in datasets 15, 18 and 2411, instead of replacing it by zero.

- Fix the reading of the data of `Dataset55`. Six real numbers were always kept for each node and only the first line was read: the data are now correct when a node does not have exactly six real numbers. *The size of the data changes in these cases*: `size(data, 1)` is now the number of values per node, without the zeros or the unrelated values that were added.

- Convert the units with the exponents of the specification in `convert_to_si!`. *The results change in these cases*:
  - rotational degrees of freedom (directions 4 to 6 of a `Dataset58`, values 4 to 6 of a 6 DOF `Dataset55`): rotations were converted as displacements and moments as forces;
  - auto spectra and power spectral densities of a `Dataset58` (function types 2 and 9): the unit factor is now squared;
  - `Dataset58` whose specific data type is General (1): the exponents given by the dataset are now used, instead of being ignored;
  - stresses, heat fluxes and masses of a `Dataset58`, which were not converted;
  - data of unknown unit: they are left unchanged, whereas the denominator alone could be converted.

- `convert_to_si!` returns a `ConversionReport`: datasets converted, already in SI units, or skipped, with the reasons. The datasets that cannot be converted are left unchanged, with a warning. With `strict = true`, an error is thrown instead, before any modification.

- Fix the double conversion of `convert_to_si!`: the length and force factors of the `Dataset164` of the file are equal to 1 after the conversion. Converting again, or converting the written file, no longer changes the data.

- In `convert_to_si!`, the first `Dataset164` of a file now also applies to the datasets that precede it, the `Dataset164` given by the user is no longer modified, and any vector of datasets is accepted, for example a `Vector{Dataset58}`.

- `collect_to_mat` throws an `ArgumentError` when the datasets are not compatible (abscissa, number of points, data type, nodes, analysis type). They were gathered with the abscissa of the first one.

- Read damaged files safely:
  - a truncated dataset throws an error, whereas the reading never ended for datasets 15, 18, 55, 82, 2411, 2412 and 2414, and the end of a dataset 58b could be lost silently;
  - there is only a warning if the final `-1` of a dataset 58, 151, 164 or 1858 is missing;
  - blank or short lines between the datasets or in an unknown dataset, and a line break before the final `-1` of a dataset 58b, are accepted.

- Accept the file extensions in upper case, such as `.UNV`.

- Fix `Dataset82()` and the writing of a `Dataset151` without dates, which threw an error.

- `save` transmits its keyword arguments to `writeuff`: `save("file.uff", data; w58b = true)`.

- `readuff` and `writeuff` accept any `AbstractString`.

- Fix `Dataset2412`: the reading of the elements with more than 8 nodes, which threw an error, and the writing of the files that contain both beams and other elements.

- `convert_to_si!` converts the abscissa and the z-axis value of a `Dataset58` when they have a unit of length or force. The dataset is then replaced in the vector by a converted copy.

- Correct the fields listed in the docstrings of `Dataset15`, `Dataset18`, `Dataset58`, `Dataset151` and `Dataset2414`.

- New documentation website, built with Calepin, and new logo.

= v1.2.2

- Fix installation on Julia 1.10 by relaxing the compatibility bounds of the standard libraries `Dates`, `Printf` and `Test`.

- Fix `collect_to_mat` for `Dataset58`: the abscissa is now correct when it does not start at 0, and the stored abscissa is returned for unevenly spaced data.

- Fix `connectivity_matrix`, which always threw an error.

- Fix the reading of `Dataset2414`, which always threw an error: `int_analysis_type`, `real_analysis_type`, `data_info` and `data_value` are now correctly returned.

- Fix the reading of `Dataset2414` data values: integer data written by `writeuff` can be read back, complex data at nodes on elements or at points can span several lines, and expanded data (expansion code 2) are correctly ordered. For data at points, `data_value` now contains one row per point and one column per value, as expected by `writeuff`.

= v1.2.1

- Fix a minor issue in `fileio_save`.

= v1.2.0

*Breaking changes*

- Add FileIO integration to allow reading and writing UFF files using the `load` and `save` functions from the FileIO package.

= v1.1.0

*Breaking changes*

- Add `collect_to_mat` function to replace `dataset55_to_mat` and `dataset58_to_mat` functions. This new function can handle both `Dataset55` and `Dataset58` objects.

- Add `convert_to_si!` function that can convert units of multiple datasets at once.

- `Dataset55` struct now include `r7` and `r8` fields as named tuples to store the raw data from lines 7 and 8 of the dataset block. The previous `r7_raw` and `r8_raw` constructor fields have been removed.

- `Dataset2414` struct now include `int_analysis_type`, `real_analysis_type`, `data_info`, and `data_value` fields as named tuples and arrays to store the parsed data from the dataset block. The previous `int_analysis_type_raw`, `real_analysis_type_raw`, `data_info_raw`, and `data_value_raw` constructor fields have been removed.

= v1.0.2

- Improve internals implementation to deal with files that have inconsistent line header.

- Implementation of tests to check for correct reading and writing of the supported datasets.

= v1.0.1

- Minor changes to the internals to avoid errors when reading files.

= v1.0.0

*Breaking changes*

- Refactoring of the code to reduce the memory footprint when parsing UFF files.

- Add `supported_file_extensions` function to list supported UFF file extensions.

- Add `srdc_doc` function to access to the original documentation for supported datasets.

- `readuff` and `writeuff` functions now check the file extension and throw an error if it is not supported.

- Datasets
  - Add `Dataset1858`. Thanks to #link("https://github.com/Spectrum-Tec")[\@JakeZw] for submitting the PR.

  - `readuff` and `writeuff` now can now read and write binary `Dataset58`. Thanks to #link("https://github.com/Spectrum-Tec")[\@JakeZw] for submitting the PR.

  - `conversion_factors` field in `Dataset164` struct has been modified in favor of individual names for scaling factors. This change improves fields clarity. Thanks to #link("https://github.com/Spectrum-Tec")[\@JakeZw] for submitting the PR.

  - `node_coords` field in `Dataset15` struct has been changed from `Vector{Vector{Float64}}` to `Matrix{Float64}` for easier manipulation of node coordinates and consistency with `Dataset2411`.


= v0.2.1

*Internals changes only*

- Skipping unsupported dataset blocks during UFF file parsing, with a warning message instead of throwing an error.

- Remove `parse_dataset` function in favor of `getfield(UFFFiles, Symbol("parse_dataset", dtype))` calls in `read_uff` function. Thanks to #link("https://github.com/Spectrum-Tec")[\@JakeZw]

- Modify `parse_dataset58` to handle lines without spacing between values.

- Use multiple dispatch to write dataset blocks in a more modular way.

= v0.2.0

- Implementation of writing functionality for all the datasets in the package.

= v0.1.0

- Initial release of the package
