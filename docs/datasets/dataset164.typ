#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Dataset 164: Units])
#metadata((description: "Dataset 164 of the Universal File Format: units.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[Dataset 164 contains the units of the file and the factors that convert its data to SI units.]

= Julia type

// api:begin docs Dataset164
#api("Type", tone: "blue", [== `Dataset164` <Dataset164>])[
A struct containing UFF Dataset 164 (Units) data.

*Fields*

#fields(
  ([`type`], [`Symbol`], [Data set type]),
  ([`name`], [`String`], [Data set name]),
  ([`units`], [`Int`], [Units code]),
  ([`description`], [`String`], [Units description]),
  ([`temperature_mode`], [`Int`], [Temperature mode]),
  ([`conversion_length`], [`Float64`], [Units factors for converting to SI units]),
  ([`conversion_force`], [`Float64`], [Units factors for converting to SI units]),
  ([`conversion_temperature`], [`Float64`], [Units factors for converting to SI units]),
  ([`conversion_temperature_offset`], [`Float64`], [Units factors for converting to SI units]),
)

]
// api:end

= Specification

Original description of the format by SDRC. It is also displayed in Julia by #link("../usage/helper.html#srdc_doc")[`srdc_doc`].

// api:begin spec parse_dataset164 Universal dataset 164
#spec([Universal dataset 164])[
````text
Record 1: FORMAT(I10,20A1,I10)
            Field 1      -- units code
                            = 1 - SI: Meter (newton)
                            = 2 - BG: Foot (pound f)
                            = 3 - MG: Meter (kilogram f)
                            = 4 - BA: Foot (poundal)
                            = 5 - MM: mm (milli newton)
                            = 6 - CM: cm (centi newton)
                            = 7 - IN: Inch (pound f)
                            = 8 - GM: mm (kilogram f)
                            = 9 - US: USER_DEFINED
            Field 2      -- units description (used for
                            documentation only)
            Field 3      -- temperature mode
                            = 1 - absolute
                            = 2 - relative

Record 2: FORMAT(3D25.17)
            Unit factors for converting universal file units to SI.
            To convert from universal file units to SI divide by
            the appropriate factor listed below.
            Field 1      -- length
            Field 2      -- force
            Field 3      -- temperature
            Field 4      -- temperature offset
````
]
// api:end
