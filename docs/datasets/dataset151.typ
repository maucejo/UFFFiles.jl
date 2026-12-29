#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Dataset 151: Header])
#metadata((description: "Dataset 151 of the Universal File Format: header.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[Dataset 151 contains the header of a model file: name, description, application, dates and versions.]

= Julia type

// api:begin docs Dataset151
#api("Type", tone: "blue", [== `Dataset151` <Dataset151>])[
A struct containing UFF Dataset 151 (Header) data.

*Fields*

#fields(
  ([`type`], [`Symbol`], [Data set type]),
  ([`name`], [`String`], [Data set name]),
  ([`model_name`], [`String`], [model file name]),
  ([`description`], [`String`], [model file description]),
  ([`application`], [`String`], [Program which created the dataset]),
  ([`datetime_created`], [`String`], [dataset creation date and time]),
  ([`version`], [`Int`], [version from dataset]),
  ([`version2`], [`Int`], [version from dataset]),
  ([`file_type`], [`Int`], [file type]),
  ([`datetime_last_saved`], [`String`], [dataset last saved date and time]),
  ([`program`], [`String`], [program which created uff file]),
  ([`datetime_written`], [`String`], [uff file written date and time]),
)

]
// api:end

= Specification

Original description of the format by SDRC. It is also displayed in Julia by #link("../usage/helper.html#srdc_doc")[`srdc_doc`].

// api:begin spec parse_dataset151 Universal dataset 151
#spec([Universal dataset 151])[
````text
Record 1: FORMAT(80A1)
            Field 1      -- model file name

Record 2: FORMAT(80A1)
            Field 1      -- model file description

Record 3: FORMAT(80A1)
            Field 1      -- program which created DB

Record 4: FORMAT(10A1,10A1,3I10)
            Field 1      -- date database created (DD-MMM-YY)
            Field 2      -- time database created (HH:MM:SS)
            Field 3      -- Version from database
            Field 4      -- Version from database
            Field 5      -- File type
                            =0  Universal
                            =1  Archive
                            =2  Other

Record 5: FORMAT(10A1,10A1)
            Field 1      -- date database last saved (DD-MMM-YY)
            Field 2      -- time database last saved (HH:MM:SS)

Record 6: FORMAT(80A1)
            Field 1      -- program which created universal file

Record 7: FORMAT(10A1,10A1)
            Field 1      -- date universal file written (DD-MMM-YY)
            Field 2      -- time universal file written (HH:MM:SS)
````
]
// api:end
