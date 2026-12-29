#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Dataset 82: Tracelines])
#metadata((description: "Dataset 82 of the Universal File Format: tracelines.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[Dataset 82 contains trace lines, the sequences of nodes that draw the geometry of a structure.]

= Julia type

// api:begin docs Dataset82
#api("Type", tone: "blue", [== `Dataset82` <Dataset82>])[
A struct containing UFF Dataset 82 (Tracelines) data.

*Fields*

#fields(
  ([`type`], [`Symbol`], [Data set type]),
  ([`name`], [`String`], [Data set name]),
  ([`line_number`], [`Int`], [Trace line number]),
  ([`num_nodes`], [`Int`], [Number of nodes defining trace line]),
  ([`color`], [`Int`], [Color]),
  ([`id_line`], [`String`], [Identification line]),
  ([`line_nodes`], [`Vector{Int}`], [Nodes defining trace line]),
)

]
// api:end

= Specification

Original description of the format by SDRC. It is also displayed in Julia by #link("../usage/helper.html#srdc_doc")[`srdc_doc`].

// api:begin spec parse_dataset82 Universal dataset 82
#spec([Universal dataset 82])[
````text
Record 1: FORMAT(3I10)
          Field 1 -    trace line number
          Field 2 -    number of nodes defining trace line
                       (maximum of 250)
          Field 3 -    color

Record 2: FORMAT(80A1)
          Field 1 -    Identification line

Record 3: FORMAT(8I10)
          Field 1 -    nodes defining trace line
                  =    > 0 draw line to node
                  =    0 move to node (a move to the first
                       node is implied)
Notes: 1) MODAL-PLUS node numbers must not exceed 8000.
       2) Identification line may not be blank.
       3) Systan only uses the first 60 characters of the
          identification text.
       4) MODAL-PLUS does not support trace lines longer than
          125 nodes.
       5) Supertab only uses the first 40 characters of the
          identification line for a name.
       6) Repeat Datasets for each Trace_Line
````
]
// api:end
