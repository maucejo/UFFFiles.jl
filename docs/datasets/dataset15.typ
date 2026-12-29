#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Dataset 15: Nodes])
#metadata((description: "Dataset 15 of the Universal File Format: nodes.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[Dataset 15 contains node coordinates, with their coordinate systems and colors.]

= Julia type

// api:begin docs Dataset15
#api("Type", tone: "blue", [== `Dataset15` <Dataset15>])[
A struct containing UFF Dataset 15 (Nodes) data.

*Fields*

#fields(
  ([`type`], [`Symbol`], [Data set type]),
  ([`name`], [`String`], [Data set name]),
  ([`node_ID`], [`Vector{Int}`], [Node label]),
  ([`def_cs_num`], [`Vector{Int}`], [Definition coordinate system number]),
  ([`disp_cs_num`], [`Vector{Int}`], [Displacement coordinate system number]),
  ([`color`], [`Vector{Int}`], [Color]),
  ([`node_coords`], [`Matrix{Float64}`], [3D coordinates of node in the definition system]),
)

]
// api:end

= Specification

Original description of the format by SDRC. It is also displayed in Julia by #link("../usage/helper.html#srdc_doc")[`srdc_doc`].

// api:begin spec parse_dataset15 Universal dataset 15
#spec([Universal dataset 15])[
````text
Record 1: FORMAT(4I10,1P3E13.5)
          Field 1   -  node label
          Field 2   -  definition coordinate system number
          Field 3   -  displacement coordinate system number
          Field 4   -  color
          Field 5-7 -  3 - Dimensional coordinates of node
                       in the definition system

NOTE:  Repeat record for each node
````
]
// api:end
