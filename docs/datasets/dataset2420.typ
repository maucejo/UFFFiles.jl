#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Dataset 2420: Coordinate systems])
#metadata((description: "Dataset 2420 of the Universal File Format: coordinate systems.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[Dataset 2420 contains the coordinate systems of a part, defined by transformation matrices in double precision.]

= Julia type

// api:begin docs Dataset2420
#api("Type", tone: "blue", [== `Dataset2420` <Dataset2420>])[
A struct containing UFF Dataset 2420 (Coordinate systems) data.

*Fields*

#fields(
  ([`type`], [`Symbol`], [Data set type]),
  ([`name`], [`String`], [Data set name]),
  ([`part_UID`], [`Int`], [Part UID]),
  ([`part_name`], [`String`], [Part name]),
  ([`cs_num`], [`Vector{Int}`], [Coordinate system label]),
  ([`cs_type`], [`Vector{Int}`], [Coordinate system type (0: Cartesian, 1: cylindrical, 2: spherical)]),
  ([`color`], [`Vector{Int}`], [Coordinate system color]),
  ([`cs_name`], [`Vector{String}`], [Coordinate system name]),
  ([`cs_matrix`], [`Vector{Matrix{Float64}}`], [Transformation matrix of each coordinate system, with 4 rows and 3 columns. The last row is the origin.]),
)

]
// api:end

= Specification

Original description of the format by SDRC. It is also displayed in Julia by #link("../usage/helper.html#srdc_doc")[`srdc_doc`].

// api:begin spec parse_dataset2420 Universal dataset 2420
#spec([Universal dataset 2420])[
````text
Record 1:        FORMAT (2I10)
                 Field 1       -- Part UID

Record 2:        FORMAT (40A2)
                 Field 1       -- Part Name

Record 3:        FORMAT (4I10)
                 Field 1       -- Coordinate System Label
                 Field 2       -- Coordinate System Type
                                  = 0, Cartesian
                                  = 1, Cylindrical
                                  = 2, Spherical
                 Field 3       -- Coordinate System Color

Record 4:        FORMAT (40A2)
                 Field 1       -- Coordinate System Name

Record 5:        FORMAT (1P3D25.16)
                 Field 1-3     -- Transformation Matrix Row 1

Record 6:        FORMAT (1P3D25.16)
                 Field 1-3     -- Transformation Matrix Row 2

Record 7:        FORMAT (1P3D25.16)
                 Field 1-3     -- Transformation Matrix Row 3

Record 8:        FORMAT (1P3D25.16)
                 Field 1-3     -- Transformation Matrix Row 4

Records 3 thru 8 are repeated for each Coordinate System in the Part.
````
]
// api:end
