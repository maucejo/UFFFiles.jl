#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Dataset 18: Coordinate systems])
#metadata((description: "Dataset 18 of the Universal File Format: coordinate systems.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[Dataset 18 contains coordinate systems, defined by an origin and two points in a reference system.]

= Julia type

// api:begin docs Dataset18
#api("Type", tone: "blue", [== `Dataset18` <Dataset18>])[
A struct containing UFF Dataset 18 (Coordinate systems) data.

*Fields*

#fields(
  ([`type`], [`Symbol`], [Data set type]),
  ([`name`], [`String`], [Data set name]),
  ([`cs_num`], [`Vector{Int}`], [Coordinate system number]),
  ([`cs_type`], [`Vector{Int}`], [Coordinate system type]),
  ([`ref_cs_num`], [`Vector{Int}`], [Reference coordinate system number]),
  ([`color`], [`Vector{Int}`], [Color]),
  ([`method_def`], [`Vector{Int}`], [Method of definition]),
  ([`cs_name`], [`Vector{String}`], [Coordinate system name]),
  ([`cs_origin`], [`Vector{Vector{Float64}}`], [Origin of new system specified in reference system]),
  ([`cs_x`], [`Vector{Vector{Float64}}`], [Point on +x axis of the new system specified in reference system]),
  ([`cs_xz`], [`Vector{Vector{Float64}}`], [Point on +xz plane of the new system specified in reference system]),
)

]
// api:end

= Specification

Original description of the format by SDRC. It is also displayed in Julia by #link("../usage/helper.html#srdc_doc")[`srdc_doc`].

// api:begin spec parse_dataset18 Universal dataset 18
#spec([Universal dataset 18])[
````text
            Record 1: FORMAT(5I10)
                 Field 1       -- coordinate system number
                 Field 2       -- coordinate system type
                 Field 3       -- reference coordinate system number
                 Field 4       -- color
                 Field 5       -- method of definition
                               = 1 - origin, +x axis, +xz plane

            Record 2: FORMAT(20A2)
                 Field 1       -- coordinate system name

            Record 3: FORMAT(1P6E13.5)
                 Total of 9 coordinate system definition parameters.
                 Fields 1-3    -- origin of new system specified in
                                  reference system
                 Fields 4-6    -- point on +x axis of the new system
                                  specified in reference system
                 Fields 7-9    -- point on +xz plane of the new system
                                  specified in reference system

Records 1 thru 3 are repeated for each coordinate system in the model.
````
]
// api:end
