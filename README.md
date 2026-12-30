<p align="center">
  <img src="docs/assets/logo.svg" alt="Logo of UFFFiles.jl" width="160">
</p>

# UFFFiles.jl

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://maucejo.github.io/UFFFiles.jl/)
[![Generic badge](https://img.shields.io/badge/Version-2.0.0-cornflowerblue.svg)]()
[![MIT License](https://img.shields.io/badge/License-MIT-forestgreen)](https://github.com/maucejo/UFFFiles.jl/blob/main/LICENSE)
[![Aqua QA](https://raw.githubusercontent.com/JuliaTesting/Aqua.jl/master/badge.svg)](https://github.com/JuliaTesting/Aqua.jl)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.18504532.svg)](https://doi.org/10.5281/zenodo.18504532)

A Julia package for reading and writing Universal File Format (UFF) files, commonly used in engineering applications.

> [Notes]
> The basic read and write functionality has been tested.
>
> Unit conversions are being done on an as needed basis, please submit a PR (with tests) for your particular needs.

## Installation

Install `UFFFiles.jl` via Julia's package manager:

```julia
import Pkg
Pkg.add("UFFFiles")
```

or

```julia
(Yourenv) pkg> add UFFFiles
```

## Basic usage

```julia
using UFFFiles

data = readuff("path/to/your/file.uff")
writeuff("path/to/save/file.uff", data)
```

## Helper functions

- Converting units to SI `convert_to_si!(data)`

- Convert a series of similar datasets to a matrix (for datasets 55 or 58) `collect_to_mat(data)`

- Gather frequency response functions in an array (outputs × inputs × frequencies) `frf_matrix(data)`

- Get quantities with units if Unitful.jl is loaded `with_units(ds)`

- Plot functions, nodes and trace lines if Makie is loaded `lines(ds)`

## Supported formats

Currently, `UFFFiles.jl` supports reading and writing UFF files with the following blocks:

- Dataset 15
- Dataset 18
- Dataset 55
- Dataset 58
- Dataset 82
- Dataset 151
- Dataset 164
- Dataset 1858
- Dataset 2411
- Dataset 2412
- Dataset 2414
- Dataset 2420

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.

## License

MIT licensed

Copyright (C) 2026 Mathieu AUCEJO (maucejo)
