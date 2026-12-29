#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Dataset 2411: Nodes, double precision])
#metadata((description: "Dataset 2411 of the Universal File Format: nodes, double precision.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[Dataset 2411 contains node coordinates in double precision, with their coordinate systems and colors.]

= Julia type

// api:begin docs Dataset2411
#api("Type", tone: "blue", [== `Dataset2411` <Dataset2411>])[
A struct containing UFF Dataset 2411 (Nodes - Double precision) data.

*Fields*

#fields(
  ([`type`], [`Symbol`], [Data set type]),
  ([`name`], [`String`], [Data set name]),
  ([`nodes_ID`], [`Vector{Int}`], [Node IDs]),
  ([`coord_system`], [`Vector{Int}`], [Coordinate system IDs]),
  ([`disp_coord_system`], [`Vector{Int}`], [Displacement coordinate system IDs]),
  ([`color`], [`Vector{Int}`], [Color codes]),
  ([`node_coords`], [`Matrix{Float64}`], [Node coordinates]),
)

]
// api:end

= Specification

Original description of the format by SDRC. It is also displayed in Julia by #link("../usage/helper.html#srdc_doc")[`srdc_doc`].

// api:begin spec parse_dataset2411 Universal dataset 2411
#spec([Universal dataset 2411])[
````text
Record 1: FORMAT(4I10)
             Field 1       -- node label
             Field 2       -- export coordinate system number
             Field 3       -- displacement coordinate system number
             Field 4       -- color

Record 2: FORMAT(1P3D25.16)
             Fields 1-3    -- node coordinates in the part coordinate
                              system

Records 1 and 2 are repeated for each node in the model.
````
]
// api:end
