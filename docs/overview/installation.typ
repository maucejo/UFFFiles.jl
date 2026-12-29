#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Installation])
#metadata((description: "Install Julia and UFFFiles.jl.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[UFFFiles.jl is registered in the General registry of Julia and works with Julia 1.10 or later.]

= Install UFFFiles.jl

In Julia, press `]` to open the package mode, then type:

```julia
pkg> add UFFFiles
```

In a script, use `Pkg` instead:

```julia
import Pkg
Pkg.add("UFFFiles")
```

= Install Julia

If you do not have Julia yet, the recommended way to install it is `juliaup`, which also manages its versions.

== Windows

Install `juliaup` from the #link("https://www.microsoft.com/store/apps/9NJNWW8PVKMN")[Windows store], or from a terminal:

```bash
winget install julia -s msstore
```

== macOS and Linux

Install `juliaup` from a terminal:

```bash
curl -fsSL https://install.julialang.org | sh
```

or with a package manager:

```bash
# macOS
brew install juliaup

# Arch-based distributions
yay -S juliaup
```

== Latest version of Julia

Once `juliaup` is installed, get the latest version of Julia with:

```bash
juliaup add release
```

= Next step

#cards(columns: 2,
  card([Read and write files], href: "../usage/index.html", icon: "file", tone: "blue")[Read a first file and access its data.],
  card([Browse the datasets], href: "../datasets/index.html", icon: "grid", tone: "purple")[See the blocks supported by the package.],
)
