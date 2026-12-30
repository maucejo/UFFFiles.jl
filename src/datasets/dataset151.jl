"""
    Dataset151

A struct containing UFF Dataset 151 (Header) data.

**Fields**
- `type::Symbol`: Data set type
- `name::String`: Data set name
- `model_name::String`: model file name
- `description::String`: model file description
- `application::String`: Program which created the dataset
- `datetime_created::String`: dataset creation date and time
- `version::Int`: version from dataset
- `version2::Int`: version from dataset
- `file_type::Int`: file type
- `datetime_last_saved::String`: dataset last saved date and time
- `program::String`: program which created uff file
- `datetime_written::String`: uff file written date and time
"""
@show_data struct Dataset151 <: UFFDataset
    # Fields specific to Dataset151
    type::Symbol                    # Data set type
    name::String                    # Data set name
    model_name::String              # Record 1 - field 1
    description::String             # Record 2 - field 1
    application::String             # Record 3 - field 1
    datetime_created::String        # Record 4 - fields 1 and 2
    version::Int                    # Record 4 - fields 3
    version2::Int                   # Record 4 - fields 4
    file_type::Int                  # Record 4 - field 5
    datetime_last_saved::String     # Record 5 - fields 1 and 2
    program::String                 # Record 6 - field 1
    datetime_written::String        # Record 7 - fields 1 and 2

    Dataset151(
        model_name = "",
        description = "",
        application = "",
        datetime_created = "",
        version = 0,
        version2 = 0,
        file_type = 0,
        datetime_last_saved = "",
        program = "",
        datetime_written = ""
    ) = new(:Dataset151, "Header", model_name, description, application, datetime_created, version, version2, file_type, datetime_last_saved, program, datetime_written)
end

"""
Universal Dataset Number: 151

**Name:   Header**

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
"""
function parse_dataset151(io)
    # Record 1 to 3 - FORMAT(80A1)
    model_name = strip(read_record(io))
    description = strip(read_record(io))
    application = strip(read_record(io))

    # Record 4 - FORMAT(10A1,10A1,3I10)
    # Field 1 & 2: date and time created
    line_creation = extend_line(read_record(io))
    datetime_created = strip(line_creation[1:20])

    # Record 4 - Field 3
    tmp = strip(line_creation[21:30])
    version = isempty(tmp) ? 0 : parse(Int, tmp)

    # Record 4 - Field 4
    tmp = strip(line_creation[31:40])
    version2 = isempty(tmp) ? 0 : parse(Int, tmp)

    # Record 4 - Field 5
    tmp = strip(line_creation[41:50])
    file_type = isempty(tmp) ? 0 : parse(Int, tmp)

    # Record 5 - FORMAT(10A1,10A1)
    datetime_last_saved = strip(read_record(io))

    # Record 6 - FORMAT(80A1)
    program = strip(read_record(io))

    # Record 7 - FORMAT(10A1,10A1)
    datetime_written = strip(read_record(io))

    # Read trailing "    -1"
    read_delimiter(io)

    return Dataset151(
        model_name,
        description,
        application,
        datetime_created,
        version,
        version2,
        file_type,
        datetime_last_saved,
        program,
        datetime_written
    )
end

"""
    write_dataset(dataset::Dataset151) -> Vector{String}

Write a UFF Dataset 151 (Header) to a vector of strings.

**Input**
- `dataset::Dataset151`: The dataset structure containing header information

**Output**
- `Vector{String}`: Vector of formatted strings representing the UFF file content
"""
function write_dataset(io, dataset::Dataset151)
    # Write header
    println(io, "    -1")
    println(io, "   151")

    # Record 1: FORMAT(80A1) - model file name
    println(io, dataset.model_name)

    # Record 2: FORMAT(80A1) - model file description (empty line if no description)
    println(io, dataset.description)

    # Record 3: FORMAT(80A1) - program which created DB
    println(io, dataset.application)

    r4 = @sprintf("%-10s%-10s%10i%10i%10i",
                    date_and_time(dataset.datetime_created)...,
                    dataset.version,
                    dataset.version2,
                    dataset.file_type
                    )

    println(io, r4)

    # Record 5: FORMAT(10A1,10A1) - date/time last saved
    r5 = @sprintf("%-10s%-10s",
                    date_and_time(dataset.datetime_last_saved)...
                    )

    println(io, r5)

    # Record 6: FORMAT(80A1) - program which created universal file
    println(io, dataset.program)

    # Record 7: FORMAT(10A1,10A1) - date/time written
    r7 = @sprintf("%-10s%-10s",
                    Dates.format(now(), "dd-uuu-yy"),
                    Dates.format(now(), "HH:MM:SS")
                )

    println(io, r7)

    # Write footer
    println(io, "    -1")
end

# Date and time are blank if they are not defined
function date_and_time(datetime)
    fields = split(datetime)
    return get(fields, 1, ""), get(fields, 2, "")
end
