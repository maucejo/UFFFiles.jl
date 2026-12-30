#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [UFFFiles.jl])
#metadata((
  layout: "layouts/site-landing.html",
  description: "Read and write Universal File Format (UFF) files in Julia.",
)) <website-metadata>

#calepin.setup(fenced-chunks: false)

// api:begin version
#let version = "1.3.0"
// api:end

#el("section", class: "uf-hero")[
  #el("div")[
    #el("a", class: "uf-version", attrs: (href: "overview/release_notes.html"))[Version #version]
    #el("h1")[Universal files, #el("span")[natively in Julia]]
    #el("p", class: "uf-tagline")[UFFFiles.jl reads and writes Universal File Format (UFF) files, the common language of modal testing and finite element software.]
    #el("div", class: "uf-actions")[
      #button("overview/installation.html", primary: true)[Get started]
      #button("datasets/index.html")[Browse the datasets]
    ]
    #el("div", class: "uf-install")[#el("span")[pkg>] #el("span")[add UFFFiles]]
  ]
  #el("div", class: "uf-hero-image")[#el("img", attrs: (src: "assets/logo.svg", alt: "Logo of UFFFiles.jl: a page with a frequency response"))[]]
]

= From a file to your analysis

#side-by-side[
  #lead[Each block of the file becomes a Julia structure with named fields. Convert the units, gather your measurements in a matrix, and write the result to a new universal file.]
][
  ```julia
  using UFFFiles

  # Read every dataset of the file
  data = readuff("measurements.unv")
  convert_to_si!(data)

  # Gather the measured functions in a matrix
  frfs = filter(d -> d isa Dataset58, data)
  H, freq = collect_to_mat(frfs)

  writeuff("measurements_si.unv", data)
  ```
]

= What you can do

#cards(
  card([Read and write], href: "usage/index.html", icon: "file", tone: "blue")[Two functions, `readuff` and `writeuff`, for ASCII and binary files.],
  card([Use FileIO], href: "usage/index.html#fileio", icon: "plug", tone: "red")[Prefer `load` and `save`? They work with universal files too.],
  card([Convert units], href: "usage/helper.html#convert_to_si", icon: "ruler", tone: "green")[Convert datasets to SI units, with the factors of the file or your own.],
  card([Build matrices], href: "usage/helper.html#collect_to_mat", icon: "grid", tone: "purple")[Gather mode shapes or frequency responses, with their abscissa.],
  card([Get the connectivity], href: "usage/helper.html#connectivity_matrix", icon: "mesh", tone: "blue")[Turn the elements of a mesh into a connectivity matrix.],
  card([Read the specification], href: "usage/helper.html#srdc_doc", icon: "book", tone: "red")[The original description of each format, in Julia or on this site.],
)

= Supported datasets

#lead[The blocks commonly used in structural dynamics and modal analysis.]

#chips(("15", "Nodes", "datasets/dataset15.html"), ("18", "Coordinate systems", "datasets/dataset18.html"), ("55", "Data at nodes", "datasets/dataset55.html"), ("58 · 58b", "Function at nodal DOF", "datasets/dataset58.html"), ("82", "Tracelines", "datasets/dataset82.html"), ("151", "Header", "datasets/dataset151.html"), ("164", "Units", "datasets/dataset164.html"), ("1858", "Dataset 58 qualifiers", "datasets/dataset1858.html"), ("2411", "Nodes, double precision", "datasets/dataset2411.html"), ("2412", "Elements", "datasets/dataset2412.html"), ("2414", "Analysis data", "datasets/dataset2414.html"), ("2420", "Coordinate systems", "datasets/dataset2420.html"))

Recognized extensions: `.unv`, `.uff`, `.uf`, `.bunv`, `.ufb` and `.buf`.

#calepin.elements.callout(kind: "warning")[
  The package is under active development. If a file cannot be read, please #link("https://github.com/maucejo/UFFFiles.jl/issues")[open an issue] and attach the file if possible.
]
