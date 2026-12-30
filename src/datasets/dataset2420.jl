"""
    Dataset2420

A struct containing UFF Dataset 2420 (Coordinate systems) data.

**Fields**
- `type::Symbol`: Data set type
- `name::String`: Data set name
- `part_UID::Int`: Part UID
- `part_name::String`: Part name
- `cs_num::Vector{Int}`: Coordinate system label
- `cs_type::Vector{Int}`: Coordinate system type (0: Cartesian, 1: cylindrical, 2: spherical)
- `color::Vector{Int}`: Coordinate system color
- `cs_name::Vector{String}`: Coordinate system name
- `cs_matrix::Vector{Matrix{Float64}}`: Transformation matrix of each coordinate system, with 4 rows and 3 columns. The last row is the origin.
"""
@show_data struct Dataset2420 <: UFFDataset
    # Fields specific to Dataset2420
    type::Symbol                        # Data set type
    name::String                        # Data set name
    part_UID::Int                       # Record 1 - field 1
    part_name::String                   # Record 2 - field 1
    cs_num::Vector{Int}                 # Record 3 - field 1
    cs_type::Vector{Int}                # Record 3 - field 2
    color::Vector{Int}                  # Record 3 - field 3
    cs_name::Vector{String}             # Record 4 - field 1
    cs_matrix::Vector{Matrix{Float64}}  # Records 5 to 8 - fields 1 to 3

    Dataset2420(
        part_UID = 1,
        part_name = "",
        cs_num = Int[],
        cs_type = Int[],
        color = Int[],
        cs_name = String[],
        cs_matrix = Matrix{Float64}[]
    ) = new(:Dataset2420, "Coordinate systems", part_UID, part_name, cs_num, cs_type, color, cs_name, cs_matrix)
end

"""
Universal Dataset Number: 2420

**Name:   Coordinate Systems**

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
"""
function parse_dataset2420(io)
    # Record 1 - FORMAT(2I10)
    r1 = read_record(io)
    nfields, part_UID = @scanf(r1, "%10d", Int)
    check_field_count(nfields, 1, r1)

    # Record 2 - FORMAT(40A2)
    part_name = strip(read_record(io))

    cs_num = Int[]
    cs_type = Int[]
    color = Int[]
    cs_name = String[]
    cs_matrix = Matrix{Float64}[]
    while (r3 = rstrip(read_record(io))) |> !is_delimiter
        # Record 3 - FORMAT(4I10)
        nfields, label, type, col = @scanf(r3, "%10d%10d%10d", Int, Int, Int)
        check_field_count(nfields, 3, r3)
        push!(cs_num, label)
        push!(cs_type, type)
        push!(color, col)

        # Record 4 - FORMAT(40A2)
        push!(cs_name, strip(read_record(io)))

        # Records 5 to 8 - FORMAT(1P3D25.16)
        matrix = Matrix{Float64}(undef, 4, 3)
        for i in 1:4
            row = fortran_reals(read_record(io))
            nfields, x, y, z = @scanf(row, "%25e%25e%25e", Float64, Float64, Float64)
            check_field_count(nfields, 3, row)
            matrix[i, :] .= (x, y, z)
        end
        push!(cs_matrix, matrix)
    end

    return Dataset2420(part_UID, part_name, cs_num, cs_type, color, cs_name, cs_matrix)
end

"""
    write_dataset(io, dataset::Dataset2420)

Write a UFF Dataset 2420 (Coordinate systems).

**Input**
- `io`: The IO stream to write to.
- `dataset::Dataset2420`: The dataset structure containing the coordinate systems
"""
function write_dataset(io, dataset::Dataset2420)
    # Header
    println(io, "    -1")
    println(io, "  2420")

    # Records 1 and 2: part
    println(io, @sprintf("%10d", dataset.part_UID))
    println(io, dataset.part_name)

    for i in eachindex(dataset.cs_num)
        # Record 3: FORMAT(4I10)
        println(io, @sprintf("%10d%10d%10d", dataset.cs_num[i], dataset.cs_type[i], dataset.color[i]))

        # Record 4: FORMAT(40A2)
        println(io, dataset.cs_name[i])

        # Records 5 to 8: FORMAT(1P3D25.16)
        for row in eachrow(dataset.cs_matrix[i])
            println(io, @sprintf("%25.16e%25.16e%25.16e", row[1], row[2], row[3]))
        end
    end

    # Footer
    println(io, "    -1")

    return nothing
end
