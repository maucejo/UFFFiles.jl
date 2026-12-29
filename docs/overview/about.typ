#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [About])
#metadata((description: "Citation, license, contributions and acknowledgements of UFFFiles.jl.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

= How to cite this package

If you use `UFFFiles.jl` in your research, please consider citing it with its DOI, #link("https://doi.org/10.5281/zenodo.18504531")[10.5281/zenodo.18504531], which always leads to the latest version:

```bibtex
@software{ufffiles,
  author    = {Aucejo, Mathieu},
  title     = {UFFFiles.jl},
  year      = {2026},
  publisher = {Zenodo},
  doi       = {10.5281/zenodo.18504531},
  url       = {https://doi.org/10.5281/zenodo.18504531}
}
```

= Contributing

Contributions are welcome! If you encounter any issues or have suggestions for improvements, please open an issue or submit a pull request on the #link("https://github.com/maucejo/UFFFiles.jl")[GitHub repository].

To make contributions easier, please provide universal files that can be used as test cases for the new features or bug fixes.

= Acknowledgements

The creation of `UFFFiles.jl` was driven by the need to handle UFF files in Julia for processing the experimental data that I collect during my research activities. This package takes some inspiration from two wonderful packages: #link("https://github.com/pyNastran/puyff")[pyuff], written in Python, and #link("https://github.com/murmlgrmpf/uff")[uff], written in Matlab. However, `UFFFiles.jl` is a completely new development, with its own design choices, which leverages Julia's strengths and provides a native solution for handling UFF files in the Julia ecosystem.

To test and validate the package, I used several UFF files that are publicly available online, including some provided by #link("https://github.com/pyNastran/puyff")[pyuff] and some coming from my own experimental campaigns. For this reason, I would like to thank all the people who made these files available. This also explains why bugs may still be present in the package, as I do not have access to all possible UFF file variations.

= Dependencies

Besides the standard libraries `Dates` and `Printf`, the package depends on #link("https://github.com/JuliaIO/FileIO.jl")[FileIO.jl], #link("https://github.com/vtjnash/Glob.jl")[Glob.jl] and #link("https://github.com/tecosaur/Scanf.jl")[Scanf.jl].

= License

This package is under the #link("https://github.com/maucejo/UFFFiles.jl/blob/main/LICENSE")[MIT License].
