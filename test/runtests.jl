using UFFFiles
using Test
using Aqua
using Glob
using FileIO: load, save
using Printf
using Unitful: Unitful

cd(@__DIR__)
@show(pwd())

readpath = "datasets"
writepath = "written_datasets"

# ToDo - write a test for each dataset type

@testset "Aqua" begin
        Aqua.test_all(UFFFiles)
end

# Dataset15
@testset "dataset15" begin
        filename = "dataset15.unv"
        ds = readuff(joinpath(readpath, filename))
        writeuff(joinpath(writepath, filename), ds)
        ds1 = readuff(joinpath(writepath, filename))
        rm(joinpath(writepath, filename))

        @test ds[1].node_ID == ds1[1].node_ID
        @test ds[1].def_cs_num == ds1[1].def_cs_num
        @test ds[1].disp_cs_num == ds1[1].disp_cs_num
        @test ds[1].color == ds1[1].color
        @test ds[1].node_coords ≈ ds1[1].node_coords
end

# Dataset18
@testset "dataset18" begin
        filename = "dataset18.unv"
        ds = readuff(joinpath(readpath, filename))
        writeuff(joinpath(writepath, filename), ds)
        ds1 = readuff(joinpath(writepath, filename))
        rm(joinpath(writepath, filename))

        @test ds[1].cs_num ≈ ds1[1].cs_num
        @test ds[1].cs_type ≈ ds1[1].cs_type
        @test ds[1].ref_cs_num ≈ ds1[1].ref_cs_num
        @test ds[1].color ≈ ds1[1].color
        @test ds[1].method_def ≈ ds1[1].method_def
        @test ds[1].cs_name == ds1[1].cs_name
        @test ds[1].cs_origin ≈ ds1[1].cs_origin
        @test ds[1].cs_x ≈ ds1[1].cs_x
        @test ds[1].cs_xz ≈ ds1[1].cs_xz
end

# Dataset55
@testset "dataset55" begin
        filename = "dataset55.unv"
        ds = readuff(joinpath(readpath, filename))
        writeuff(joinpath(writepath, filename), ds)
        ds1 = readuff(joinpath(writepath, filename))
        rm(joinpath(writepath, filename))

        @test ds[1].id1 == ds1[1].id1
        @test ds[1].id2 == ds1[1].id2
        @test ds[1].id3 == ds1[1].id3
        @test ds[1].id4 == ds1[1].id4
        @test ds[1].id5 == ds1[1].id5
        @test ds[1].model_type == ds1[1].model_type
        @test ds[1].analysis_type == ds1[1].analysis_type
        @test ds[1].data_charac == ds1[1].data_charac
        @test ds[1].spec_dtype == ds1[1].spec_dtype
        @test ds[1].dtype == ds1[1].dtype
        @test ds[1].ndv_per_node == ds1[1].ndv_per_node
        @test ds[1].r7 == ds1[1].r7
        @test ds[1].r8 == ds1[1].r8
        @test ds[1].node_number == ds1[1].node_number
        @test ds[1].data ≈ ds1[1].data

end

# Dataset58
# read in an ASCII file write out as binary and read in and write out as ASCII
# test that the data is good
@testset "dataset58_ASCII2binary" begin
    readname = "dataset58_nospacing.uff"
    writename = splitext(readname)[1] * ".ufb"
    writename1 = splitext(readname)[1] * ".unv"
    writename2 = splitext(readname)[1] * "_dp.ufb"
    ds = readuff(joinpath(readpath, readname))
    writeuff(joinpath(writepath, writename), ds; w58b=true)
    ds1 = readuff(joinpath(writepath, writename))
    writeuff(joinpath(writepath, writename1), ds1; w58b=false)
    ds2 = readuff(joinpath(writepath, writename1))
    rm(joinpath(writepath, writename))
    rm(joinpath(writepath, writename1))

    @test ds[1].data ≈ ds1[1].data ≈ ds2[1].data
end


# Test all the cases in dataset58
@testset "Dataset58" begin
    readpath = "datasets"
    writepath = "written_datasets"
    filenames = glob("dataset58_*.unv", "datasets")
    for filename in filenames
        # println("Start $filename")
        filename = splitpath(filename)[end]
        ds = readuff(joinpath(readpath, filename))
        writeuff(joinpath(writepath, filename), ds)
        ds1 = readuff(joinpath(writepath, filename))
        rm(joinpath(writepath, filename))
        ab = ds[1].abscissa ≈ ds1[1].abscissa
        or = ds[1].data ≈ ds1[1].data
        # println("$filename: abscissa match $ab; data match $or")
        # all other fields could be matched as well
        @test ds[1].id1 == ds1[1].id1
        @test ds[1].id2 == ds1[1].id2
        @test ds[1].id3 == ds1[1].id3
        @test ds[1].id4 == ds1[1].id4
        @test ds[1].id5 == ds1[1].id5
        @test ds[1].abscissa ≈ ds1[1].abscissa
        @test ds[1].data ≈ ds1[1].data
        @test ds[1].abs_len_unit_exp ≈ ds1[1].abs_len_unit_exp
        @test ds[1].abs_force_unit_exp ≈ ds1[1].abs_force_unit_exp
        @test ds[1].abs_temp_unit_exp ≈ ds1[1].abs_temp_unit_exp
        @test ds[1].abs_axis_label == ds1[1].abs_axis_label
        @test ds[1].abs_axis_unit_label == ds1[1].abs_axis_unit_label
        @test ds[1].ord_spec_dtype ≈ ds1[1].ord_spec_dtype
        @test ds[1].ord_len_unit_exp ≈ ds1[1].ord_len_unit_exp
        @test ds[1].ord_force_unit_exp ≈ ds1[1].ord_force_unit_exp
        @test ds[1].ord_temp_unit_exp ≈ ds1[1].ord_temp_unit_exp
        @test ds[1].ord_axis_label == ds1[1].ord_axis_label
        @test ds[1].ord_axis_unit_label == ds1[1].ord_axis_unit_label
        @test ds[1].ord_denom_spec_dtype ≈ ds1[1].ord_denom_spec_dtype
        @test ds[1].ord_denom_len_unit_exp ≈ ds1[1].ord_denom_len_unit_exp
        @test ds[1].ord_denom_force_unit_exp ≈ ds1[1].ord_denom_force_unit_exp
        @test ds[1].ord_denom_temp_unit_exp ≈ ds1[1].ord_denom_temp_unit_exp
        @test ds[1].ord_denom_axis_label == ds1[1].ord_denom_axis_label
        @test ds[1].ord_denom_axis_unit_label == ds1[1].ord_denom_axis_unit_label
        @test ds[1].z_spec_dtype ≈ ds1[1].z_spec_dtype
        @test ds[1].z_len_unit_exp ≈ ds1[1].z_len_unit_exp
        @test ds[1].z_force_unit_exp ≈ ds1[1].z_force_unit_exp
        @test ds[1].z_temp_unit_exp ≈ ds1[1].z_temp_unit_exp
        @test ds[1].z_axis_label == ds1[1].z_axis_label
        @test ds[1].z_axis_unit_label == ds1[1].z_axis_unit_label
    end
end

# Dataset82
@testset "dataset82" begin
        filename = "dataset82.unv"
        ds = readuff(joinpath(readpath, filename))
        writeuff(joinpath(writepath, filename), ds)
        ds1 = readuff(joinpath(writepath, filename))
        rm(joinpath(writepath, filename))

        @test ds[1].line_number == ds1[1].line_number
        @test ds[1].num_nodes == ds1[1].num_nodes
        @test ds[1].color == ds1[1].color
        @test ds[1].id_line == ds1[1].id_line
        @test all(ds[1].line_nodes .== ds1[1].line_nodes)
end

# Dataset151
@testset "dataset151" begin
        filename = "dataset151.unv"
        ds = readuff(joinpath(readpath, filename))
        writeuff(joinpath(writepath, filename), ds)
        ds1 = readuff(joinpath(writepath, filename))
        rm(joinpath(writepath, filename))

        @test ds[1].model_name == ds1[1].model_name
        @test ds[1].description == ds1[1].description
        @test ds[1].application == ds1[1].application
        @test ds[1].datetime_created[1] == ds1[1].datetime_created[1]
        @test ds[1].datetime_created[2] == ds1[1].datetime_created[2]
        @test ds[1].version == ds1[1].version
        @test ds[1].version2 == ds1[1].version2
        @test ds[1].file_type == ds1[1].file_type
        @test ds[1].datetime_last_saved[1] == ds1[1].datetime_last_saved[1]
        @test ds[1].datetime_last_saved[2] == ds1[1].datetime_last_saved[2]

end

# Dataset164
@testset "dataset164" begin
        filename = "dataset164.unv"
        ds = readuff(joinpath(readpath, filename))
        writeuff(joinpath(writepath, filename), ds)
        ds1 = readuff(joinpath(writepath, filename))
        rm(joinpath(writepath, filename))

        @test ds[1].units == ds1[1].units
        @test ds[1].description == ds1[1].description
        @test ds[1].temperature_mode == ds1[1].temperature_mode
        @test ds[1].conversion_length == ds1[1].conversion_length
        @test ds[1].conversion_force == ds1[1].conversion_force
        @test ds[1].conversion_temperature == ds1[1].conversion_temperature
        @test ds[1].conversion_temperature_offset == ds1[1].conversion_temperature_offset
end

# Dataset1858
@testset "dataset1858" begin
        filename = "dataset1858.unv"
        ds = readuff(joinpath(readpath, filename))
        writeuff(joinpath(writepath, filename), ds)
        ds1 = readuff(joinpath(writepath, filename))
        rm(joinpath(writepath, filename))

        @test ds[1].set_record_number == ds1[1].set_record_number
        @test ds[1].octave_format == ds1[1].octave_format
        @test ds[1].meas_run == ds1[1].meas_run
        @test ds[1].octave_weighting == ds1[1].octave_weighting
        @test ds[1].window == ds1[1].window
        @test ds[1].amp_scaling == ds1[1].amp_scaling
        @test ds[1].normalization == ds1[1].normalization
        @test ds[1].abs_data_type_qual == ds1[1].abs_data_type_qual
        @test ds[1].ord_num_data_type_qual == ds1[1].ord_num_data_type_qual
        @test ds[1].ord_denom_data_type_qual == ds1[1].ord_denom_data_type_qual
        @test ds[1].z_axis_data_type_qual == ds1[1].z_axis_data_type_qual
        @test ds[1].sampling_type == ds1[1].sampling_type
        @test ds[1].z_rpm_value ≈ ds1[1].z_rpm_value
        @test ds[1].z_time_value ≈ ds1[1].z_time_value
        @test ds[1].z_order_value ≈ ds1[1].z_order_value
        @test ds[1].num_samples ≈ ds1[1].num_samples
        @test ds[1].uv1 ≈ ds1[1].uv1
        @test ds[1].uv2 ≈ ds1[1].uv2
        @test ds[1].uv3 ≈ ds1[1].uv3
        @test ds[1].uv4 ≈ ds1[1].uv4
        @test ds[1].exp_window_damping ≈ ds1[1].exp_window_damping
        @test ds[1].resp_dir == ds1[1].resp_dir
        @test ds[1].ref_dir == ds1[1].ref_dir
end


# Dataset2411
@testset "dataset2411" begin
        filename = "dataset2411.unv"
        ds = readuff(joinpath(readpath, filename))
        writeuff(joinpath(writepath, filename), ds)
        ds1 = readuff(joinpath(writepath, filename))
        rm(joinpath(writepath, filename))

        @test ds[1].nodes_ID == ds1[1].nodes_ID
        @test ds[1].coord_system == ds1[1].coord_system
        @test ds[1].disp_coord_system == ds1[1].disp_coord_system
        @test ds[1].color == ds1[1].color
        @test ds[1].node_coords ≈ ds1[1].node_coords
end


# Dataset2412
@testset "dataset2412" begin
        filename = "dataset2412.unv"
        ds = readuff(joinpath(readpath, filename))
        writeuff(joinpath(writepath, filename), ds)
        ds1 = readuff(joinpath(writepath, filename))
        rm(joinpath(writepath, filename))

        @test ds[1].elements_ID == ds1[1].elements_ID
        @test ds[1].fe_descriptor_id == ds1[1].fe_descriptor_id
        @test ds[1].phys_property == ds1[1].phys_property
        @test ds[1].mat_property == ds1[1].mat_property
        @test ds[1].color == ds1[1].color
        @test ds[1].nodes_per_elt == ds1[1].nodes_per_elt
        @test ds[1].connectivity == ds1[1].connectivity
        @test ds[1].beam_info == ds1[1].beam_info
end


# Helpers
@testset "connectivity_matrix" begin
        ds = readuff(joinpath(readpath, "dataset2412.unv"))[1]
        mat = connectivity_matrix(ds)
        @test size(mat) == (length(ds.connectivity), maximum(length, ds.connectivity))
        for (row, conn) in zip(eachrow(mat), ds.connectivity)
            @test row[1:length(conn)] == conn
            @test all(==(-1), row[length(conn)+1:end])
        end
end

@testset "collect_to_mat dataset58 abscissa" begin
        # Dataset58 is immutable: rebuild it from the default values and the given fields
        function make58(; kwargs...)
            default = Dataset58()
            fields = (; ord_dtype = 4, num_pts = 5, data = collect(1.0:5.0), kwargs...)
            # The first two fields (type and name) are set by the constructor
            names = fieldnames(Dataset58)[3:end]
            return Dataset58((get(fields, n, getfield(default, n)) for n in names)...)
        end

        # Even spacing, with zero, positive and negative starting points
        for xmin in (0.0, 10.0, -4.0)
            ds = make58(abs_spacing_type = 1, abs_min = xmin, abs_increment = 2.0)
            mat, x = collect_to_mat([ds, ds])
            @test size(mat) == (2, 5)
            @test x == xmin .+ 2.0 .* (0:4)
        end

        # Uneven spacing: the stored abscissa is returned
        absc = [10.0, 11.0, 15.0, 16.0, 20.0]
        _, x = collect_to_mat([make58(abs_spacing_type = 0, abs_min = 10.0, abscissa = absc)])
        @test x == absc
end

# Dataset2414
@testset "dataset2414" begin
        ntd(t) = Dict(zip(keys(t), values(t)))
        filenames = glob("dataset2414*.unv", readpath)
        for filename in filenames
            filename = splitpath(filename)[end]
            ds = readuff(joinpath(readpath, filename))
            writeuff(joinpath(writepath, filename), ds)
            ds1 = readuff(joinpath(writepath, filename))
            rm(joinpath(writepath, filename))

            @test ds[1].analysis_dlabel == ds1[1].analysis_dlabel
            @test ds[1].analysis_dname == ds1[1].analysis_dname
            @test ds[1].dataset_location == ds1[1].dataset_location
            @test ds[1].id_line1 == ds1[1].id_line1
            @test ds[1].id_line2 == ds1[1].id_line2
            @test ds[1].id_line3 == ds1[1].id_line3
            @test ds[1].id_line4 == ds1[1].id_line4
            @test ds[1].id_line5 == ds1[1].id_line5
            @test ds[1].model_type == ds1[1].model_type
            @test ds[1].analysis_type == ds1[1].analysis_type
            @test ds[1].data_characteristic == ds1[1].data_characteristic
            @test ds[1].result_type == ds1[1].result_type
            @test ds[1].dtype == ds1[1].dtype
            @test ds[1].num_data_values == ds1[1].num_data_values
            @test ntd(ds[1].int_analysis_type) == ntd(ds1[1].int_analysis_type)
            @test ntd(ds[1].real_analysis_type) == ntd(ds1[1].real_analysis_type)
            @test ntd(ds[1].data_info) == ntd(ds1[1].data_info)
            @test ntd(ds[1].data_value) == ntd(ds1[1].data_value)
        end
end

# Dataset2414 - integer and real analysis type fields for each analysis type
@testset "dataset2414 analysis types" begin
        real_fields = Dict(
            0 => NamedTuple(),
            1 => NamedTuple(),
            2 => (frequency = 2.0, modal_mass = 4.0, modal_visc_dr = 5.0, modal_hyst_dr = 6.0),
            3 => (real_eigenvalue = 7.0, imag_eigenvalue = 8.0, real_modalA = 9.0, imag_modalA = 10.0, real_modalB = 11.0, imag_modalB = 12.0),
            4 => (time = 1.0,),
            5 => (frequency = 2.0,),
            6 => (eigenvalue = 3.0,),
            7 => (real_eigenvalue = 7.0, imag_eigenvalue = 8.0, real_modalA = 9.0, imag_modalA = 10.0, real_modalB = 11.0, imag_modalB = 12.0),
            9 => (time = 1.0,)
        )

        lines = readlines(joinpath(readpath, "dataset2414_node.unv"))
        # Records 10 to 13: each value is equal to its position
        lines[12] = join(lpad.(1:8, 10))
        lines[13] = join(lpad.(9:10, 10))
        lines[14] = join(lpad.(Float64.(1:6), 13))
        lines[15] = join(lpad.(Float64.(7:12), 13))

        for analysis_type in sort(collect(keys(real_fields)))
            # Record 9 - field 2
            lines[11] = lines[11][1:10] * lpad(analysis_type, 10) * lines[11][21:end]

            mktempdir() do dir
                file = joinpath(dir, "in.unv")
                file1 = joinpath(dir, "out.unv")
                write(file, join(lines, "\n") * "\n")
                ds = readuff(file)[1]
                writeuff(file1, [ds])
                ds1 = readuff(file1)[1]

                @test ds.analysis_type == analysis_type
                @test ds.real_analysis_type === real_fields[analysis_type]
                @test ds1.real_analysis_type === ds.real_analysis_type
                @test ds.int_analysis_type.design_set_ID == 1
                @test ds.int_analysis_type.number_retained == 10
                @test ds1.int_analysis_type === ds.int_analysis_type
            end
        end
end

# Dataset2414 - data values for each data location and data type
@testset "dataset2414 data values" begin
        header = readlines(joinpath(readpath, "dataset2414_node.unv"))[1:15]

        function roundtrip2414(location, dtype, nval, records)
            lines = copy(header)
            lines[5] = lpad(location, 10)
            lines[11] = lines[11][1:40] * lpad(dtype, 10) * lpad(nval, 10)

            mktempdir() do dir
                file = joinpath(dir, "in.unv")
                file1 = joinpath(dir, "out.unv")
                write(file, join([lines; records; "    -1"], "\n") * "\n")
                ds = readuff(file)[1]
                writeuff(file1, [ds])
                return ds, readuff(file1)[1]
            end
        end

        nloc = 3
        nval = 4
        for dtype in (1, 2, 4, 5, 6)
            iscplx = dtype >= 5
            # One row per node or point, one column per value
            expected = [iscplx ? complex(10.0i + j, -j) : 10.0i + j for i in 1:nloc, j in 1:nval]
            to_records(v) = begin
                vals = iscplx ? collect(Iterators.flatten((real(x), imag(x)) for x in v)) : v
                vals = dtype == 1 ? Int.(vals) : vals
                [join(lpad.(p, 13)) for p in Iterators.partition(vals, 6)]
            end

            # Data at nodes
            ds, ds1 = roundtrip2414(1, dtype, nval, [lpad(7, 10); to_records(expected[1, :])])
            @test ds.data_value == expected[1:1, :]
            @test ds1.data_value == ds.data_value

            # Data on elements
            ds, ds1 = roundtrip2414(2, dtype, nval, [join(lpad.((7, nval), 10)); to_records(expected[1, :])])
            @test ds.data_value == [expected[1, :]]
            @test ds1.data_value == ds.data_value

            # Data at nodes on elements (3) and data at points (5), two elements each
            for location in (3, 5), exp_code in (1, 2)
                r14(id) = join(lpad.(location == 3 ? (id, exp_code, nloc, nval) : (id, exp_code, nloc, nval, 1), 10))
                values = exp_code == 1 ? vec(permutedims(expected)) : expected[1, :]
                mat = exp_code == 1 ? expected : repeat(expected[1:1, :], nloc)

                records = [r14(7); to_records(values); r14(8); to_records(values)]
                ds, ds1 = roundtrip2414(location, dtype, nval, records)
                @test ds.data_value == [mat, mat]
                @test ds1.data_value == ds.data_value
                @test ds1.data_info == ds.data_info
            end
        end
end

@testset "convert_to_si" begin
        # the dataset 55 is displacement
        filename = "dataset151_164_58_55.unv"
        ds = readuff(joinpath(readpath, filename))
        ds55data = 0.0254 .* ds[4].data
        dss = deepcopy(ds)
        convert_to_si!(dss)

        # a single test there are many more cases
        @test ds55data ≈ dss[4].data

        ds58data = 0.0254/4.4482216152605 .* ds[3].data
        @test ds58data ≈ dss[3].data
end

@testset "FileIO" begin
        file = joinpath(readpath, "dataset15.unv")
        ds = load(file)
        @test ds[1] isa Dataset15
        @test ds[1].node_coords == readuff(file)[1].node_coords

        mktempdir() do dir
            for extension in ("unv", "uff")
                output = joinpath(dir, "output.$extension")
                save(output, ds)
                ds1 = load(output)
                @test ds1[1].node_ID == ds[1].node_ID
                @test ds1[1].node_coords ≈ ds[1].node_coords
            end
        end
end

# Real numbers with the exponent letter D of Fortran
@testset "Fortran D exponents" begin
        fields_of(ds) = [getfield(ds, n) for n in fieldnames(typeof(ds))]
        to_fortran(str) = replace(str, r"(\d\.\d+)[Ee]([+-]\d\d)" => s"\1D\2")

        # Values of the specification: 1P3D25.16
        coords = [1.5 0.25 3.0; -1.2345678901234567e3 6.02e23 -7.5e-12]
        mktempdir() do dir
            for letter in ('E', 'D', 'e', 'd')
                file = joinpath(dir, "nodes.unv")
                records = map(1:2) do i
                    reals = [lpad(replace(@sprintf("%.16E", x), 'E' => letter), 25) for x in coords[i, :]]
                    lpad(i, 10) * "         1         1        11\n" * join(reals) * "\n"
                end
                write(file, "    -1\n  2411\n" * join(records) * "    -1\n")
                @test readuff(file)[1].node_coords == coords
            end
        end

        # Every dataset with real numbers gives the same result with both letters
        names = ["dataset15", "dataset18", "dataset55", "dataset164", "dataset1858", "dataset2411",
                 "dataset2414_node", "dataset2414_elt", "dataset2414_node_elt",
                 ("dataset58_case$(i)_ascii" for i in 1:8)...]
        mktempdir() do dir
            for name in names
                source = read(joinpath(readpath, name * ".unv"), String)
                fortran = to_fortran(source)
                @test fortran != source || name == "dataset164" # Already written with D
                file = joinpath(dir, name * ".unv")
                write(file, fortran)
                expected = readuff(joinpath(readpath, name * ".unv"))
                @test isequal(fields_of.(readuff(file)), fields_of.(expected))
            end

            # Dataset 58b: only the ASCII header contains formatted numbers
            name = "dataset58_case1_binary.unv"
            bytes = read(joinpath(readpath, name))
            ends = findall(==(UInt8('\n')), bytes)
            header = String(bytes[1:ends[13]])
            @test to_fortran(header) != header
            file = joinpath(dir, name)
            write(file, [codeunits(to_fortran(header)); bytes[ends[13]+1:end]])
            @test isequal(fields_of.(readuff(file)), fields_of.(readuff(joinpath(readpath, name))))
        end
end

@testset "incomplete coordinates" begin
        # A missing or unreadable coordinate must not be replaced by zero
        blocks = (
            "  2411\n         1         1         1        11\n   1.5000000000000000E+00   2.5000000000000000E-01\n",
            "  2411\n         1         1         1        11\n   1.5000000000000000E+00              abcdefghijk   2.5000000000000000E-01\n",
            "    15\n         1         1         1        11  1.50000E+00  2.50000E-01\n",
            "    18\n         1         0         0         8         1\nCS\n  1.00000E+00  1.00000E+00  1.00000E+00  1.00000E+00  1.00000E+00\n  1.00000E+00  1.00000E+00  1.00000E+00\n",
            "    18\n         1         0         0         8         1\nCS\n  1.00000E+00  1.00000E+00  1.00000E+00  1.00000E+00  1.00000E+00  1.00000E+00\n  1.00000E+00  1.00000E+00\n",
        )
        mktempdir() do dir
            for block in blocks
                file = joinpath(dir, "nodes.unv")
                write(file, "    -1\n" * block * "    -1\n")
                @test_throws UFFParseError readuff(file)
            end
        end
end

# Dataset55 - number of values per node: record 10 has at most 6 real numbers per line
@testset "dataset55 values per node" begin
        for dtype in (2, 5), ndv in (1, 2, 3, 6, 9)
            nnodes = 2
            # The values are all different
            value(i, n) = dtype == 2 ? 100.0n + i : complex(100.0n + i, -(100.0n + i + 0.5))
            expected = [value(i, n) for i in 1:ndv, n in 1:nnodes]

            io = IOBuffer()
            println(io, "    -1\n    55\nNONE\nNONE\nNONE\nNONE\nNONE")
            println(io, join(lpad.((1, 2, 2, 8, dtype, ndv), 10)))
            println(io, join(lpad.((2, 4, 0, 1), 10)))
            println(io, join(lpad.((10.0, 1.0, 0.0, 0.0), 13)))
            for n in 1:nnodes
                println(io, lpad(n, 10))
                reals = dtype == 2 ? expected[:, n] : collect(Iterators.flatten(reim.(expected[:, n])))
                for line in Iterators.partition(reals, 6)
                    println(io, join(@sprintf("%13.5E", x) for x in line))
                end
            end
            println(io, "    -1")

            mktempdir() do dir
                file = joinpath(dir, "in.unv")
                file1 = joinpath(dir, "out.unv")
                write(file, take!(io))
                ds = readuff(file)
                @test ds[1].node_number == 1:nnodes
                @test ds[1].data == expected
                writeuff(file1, ds)
                ds1 = readuff(file1)
                @test ds1[1].node_number == 1:nnodes
                @test ds1[1].data == expected
            end
        end
end

# Copy of a dataset with other values in some fields
function with(ds::T; fields...) where {T <: UFFFiles.UFFDataset}
        return Base.typename(T).wrapper((get(fields, n, deepcopy(getfield(ds, n))) for n in fieldnames(T)[3:end])...)
end

# Expected values computed from the Unit Exponents table of the specification (dataset 58, Addendum A)
@testset "convert_to_si units exponents" begin
        L, F = 39.37, 0.2248
        ds164 = Dataset164(9, "Test", 2, L, F, 1., 273.15)
        factor(ds) = (convert_to_si!(ds, ds164); only(unique(ds.data)))

        ds58 = with(Dataset58(); func_type = 4, resp_dir = 1, ref_dir = 1, num_pts = 3, data = ones(3),
                    ord_spec_dtype = 12, ord_denom_spec_dtype = 13)

        # Direction of the response and of the reference
        for sign in (1, -1), dir in 1:3
            @test factor(with(ds58; resp_dir = sign*dir, ref_dir = sign*dir)) ≈ F/L
            @test factor(with(ds58; resp_dir = sign*(dir + 3))) ≈ F
            @test factor(with(ds58; ref_dir = sign*(dir + 3))) ≈ F
            @test factor(with(ds58; resp_dir = sign*(dir + 3), ref_dir = sign*(dir + 3))) ≈ L*F
        end
        @test factor(with(ds58)) ≈ 0.0057099 rtol=1e-4
        @test factor(with(ds58; resp_dir = 0, ref_dir = 0)) ≈ F/L

        # Specific data types: (translational, rotational)
        for (spec_dtype, translation, rotation) in (
            (2, L^2/F, L/F), (3, 1, 1), (6, 1/(L*F), 1/(L*F)), (8, 1/L, 1), (9, 1/F, 1/(L*F)), (11, 1/L, 1),
            (12, 1/L, 1), (13, 1/F, 1/(L*F)), (15, L^2/F, L/F), (16, L/F, 1/(L*F)), (17, 1, 1), (18, 1, 1), (19, 1, 1))
            @test factor(with(ds58; ord_spec_dtype = spec_dtype, ord_denom_spec_dtype = 0)) ≈ translation
            @test factor(with(ds58; ord_spec_dtype = spec_dtype, ord_denom_spec_dtype = 0, resp_dir = 4)) ≈ rotation
            @test factor(with(ds58; ord_spec_dtype = 3, ord_denom_spec_dtype = spec_dtype)) ≈ 1/translation
            @test factor(with(ds58; ord_spec_dtype = 3, ord_denom_spec_dtype = spec_dtype, ref_dir = 4)) ≈ 1/rotation
        end

        # General: the exponents are given by the dataset, whatever the direction
        general = with(ds58; ord_spec_dtype = 1, ord_len_unit_exp = 1, ord_denom_spec_dtype = 0)
        @test factor(with(general)) ≈ 1/L
        @test factor(with(general)) ≈ 0.0254001 rtol=1e-5
        @test factor(with(general; resp_dir = 5)) ≈ 1/L
        @test factor(with(general; ord_force_unit_exp = 1)) ≈ 1/(L*F)
        @test factor(with(general; ord_denom_spec_dtype = 1, ord_denom_force_unit_exp = 2)) ≈ F^2/L
        # Exponents are only relevant for the type General
        @test factor(with(ds58; ord_len_unit_exp = 3, ord_denom_force_unit_exp = 5)) ≈ F/L

        # Auto spectrum (2) and power spectral density (9): square of the unit factor
        spectrum = with(ds58; ord_denom_spec_dtype = 0)
        @test factor(with(spectrum; func_type = 1)) ≈ 1/L
        @test factor(with(spectrum; func_type = 2)) ≈ 1/L^2
        @test factor(with(spectrum; func_type = 9)) ≈ 1/L^2
        for func_type in setdiff(0:27, (2, 9))
            @test factor(with(spectrum; func_type)) ≈ (func_type in (6, 21, 26) ? 1 : 1/L) # The coherences have no unit
        end
        # General: the exponents are those of the function itself, the square is already included
        @test factor(with(general; func_type = 9, ord_len_unit_exp = 2)) ≈ 1/L^2

        # Dataset 55: the values 4 to 6 of a node are rotations when there are 6 degrees of freedom
        ds55 = with(Dataset55(); analysis_type = 5, r8 = (freq = 1.,), data_charac = 3, spec_dtype = 8, dtype = 2,
                    ndv_per_node = 6, node_number = [1, 2], data = ones(6, 2))
        for (spec_dtype, translation, rotation) in ((3, 1, 1), (4, 1/F, 1/(L*F)), (8, 1/L, 1), (9, 1/F, 1/(L*F)),
                                                    (11, 1/L, 1), (12, 1/L, 1))
            ds = with(ds55; spec_dtype)
            convert_to_si!(ds, ds164)
            @test ds.data ≈ repeat([fill(translation, 3); fill(rotation, 3)], 1, 2)
            ds = with(ds55; spec_dtype, data_charac = 2, ndv_per_node = 3, data = ones(ComplexF64, 3, 2))
            convert_to_si!(ds, ds164)
            @test ds.data ≈ fill(translation, 3, 2)
        end
        for spec_dtype in (2, 15)
            @test factor(with(ds55; spec_dtype, data_charac = 4)) ≈ L^2/F
        end
end

@testset "convert_to_si report and factors" begin
        L, F = 39.37, 0.2248
        units(; L = L, F = F) = Dataset164(9, "Test", 2, L, F, 1.8, 459.67)
        values_of(data) = [getfield(ds, n) for ds in data for n in fieldnames(typeof(ds))]
        nodes() = Dataset2411([1], [1], [1], [1], [1. 2. 3.])
        frf(; fields...) = with(Dataset58(); func_type = 4, resp_dir = 1, ref_dir = 1, ord_dtype = 4, num_pts = 3,
                                abs_spacing_type = 1, abs_increment = 1., data = ones(3), ord_spec_dtype = 12,
                                ord_denom_spec_dtype = 13, fields...)
        # The unit of this result type is unknown
        elements = with(readuff(joinpath(readpath, "dataset2414_node.unv"))[1]; result_type = 94)
        indices(entries) = getfield.(entries, :index)
        quietly(f) = Base.CoreLogging.with_logger(f, Base.CoreLogging.NullLogger())

        # Two successive calls give the same result as one, also after writing and reading
        data = UFFFiles.UFFDataset[units(), nodes(), frf()]
        report = convert_to_si!(data)
        @test indices(report.converted) == [1, 2, 3]
        @test isempty(report.skipped) && isempty(report.warnings) && isempty(report.already_si)
        @test data[2].node_coords ≈ [1. 2. 3.]/L
        @test data[3].data ≈ fill(F/L, 3)
        @test (data[1].conversion_length, data[1].conversion_force) == (1, 1)
        # The temperatures are not converted
        @test (data[1].units, data[1].temperature_mode, data[1].conversion_temperature, data[1].conversion_temperature_offset) == (9, 2, 1.8, 459.67)
        once = deepcopy(data)
        report = convert_to_si!(data)
        @test isequal(values_of(data), values_of(once))
        @test isempty(report.converted) && indices(report.already_si) == [1, 2, 3]
        mktempdir() do dir
            file = joinpath(dir, "si.unv")
            writeuff(file, once)
            data = readuff(file)
            read_once = deepcopy(data)
            convert_to_si!(data)
            @test isequal(values_of(data), values_of(read_once))
            @test data[2].node_coords ≈ [1. 2. 3.]/L
        end
        # Standard temperatures: the units are those of the code 1 of the specification
        ds164 = Dataset164(7, "Inch (pound f)", 2, L, F, 1., 273.15)
        convert_to_si!([ds164])
        @test (ds164.units, ds164.description) == (1, "Meter (newton)")

        # The factors given by the user are not modified, those of the file take over
        given = units(L = 10., F = 5.)
        data = UFFFiles.UFFDataset[nodes(), units(), nodes()]
        @test_logs (:warn, r"Dataset164") convert_to_si!(data, given)
        @test isequal(values_of([given]), values_of([units(L = 10., F = 5.)]))
        @test data[1].node_coords ≈ [1. 2. 3.]/10
        @test data[3].node_coords ≈ [1. 2. 3.]/L
        # The dataset 164 of the vector can be given by the user
        data = UFFFiles.UFFDataset[units(), nodes()]
        convert_to_si!(data, data[1])
        @test data[2].node_coords ≈ [1. 2. 3.]/L

        # Without given factors, the first dataset 164 also applies to the previous datasets
        data = UFFFiles.UFFDataset[nodes(), units(), nodes(), units(L = 100.), nodes()]
        convert_to_si!(data)
        @test [data[i].node_coords[1] for i in (1, 3, 5)] ≈ [1/L, 1/L, 1/100]

        # Any vector of datasets
        data = [frf(), frf(resp_dir = 4)]
        @test data isa Vector{<:Dataset58}
        convert_to_si!(data, given)
        @test data[1].data ≈ fill(5/10, 3)
        @test data[2].data ≈ fill(5, 3)
        data = [frf(), frf()]
        convert_to_si!(view(data, 1:1), given)
        @test data[1].data ≈ fill(5/10, 3) && data[2].data == ones(3)
        data = [frf(), frf()]
        reports = convert_to_si!.(data, Ref(given))
        @test all(d -> d.data ≈ fill(5/10, 3), data)
        @test all(r -> length(r.converted) == 1, reports)

        # Datasets that cannot be converted: warning and unchanged data
        mixed() = UFFFiles.UFFDataset[units(), nodes(), deepcopy(elements), frf(ord_spec_dtype = 0), frf(ord_spec_dtype = 21),
                                      frf(ord_spec_dtype = 5), frf(data = [1, 1, 1]), Dataset82(1, 1, 1, "", [1]),
                                      frf(ord_denom_spec_dtype = 8), frf()]
        data, before = mixed(), mixed()
        report = quietly(() -> convert_to_si!(data))
        @test indices(report.converted) == [1, 2, 10]
        @test indices(report.already_si) == [8, 9]
        @test indices(report.skipped) == 3:7
        @test isequal(values_of(data[3:9]), values_of(before[3:9]))
        @test getfield.(report.skipped, :type) == [:Dataset2414; fill(:Dataset58, 4)]
        @test all(e -> !isempty(e.reason), [report.skipped; report.already_si])
        # The factors of the skipped datasets are not lost
        @test all(e -> (e.conversion_length, e.conversion_force) == (L, F), report.skipped)
        @test issubset(report.skipped, report.warnings)
        @test_logs (:warn, r"2414") match_mode=:any convert_to_si!(mixed())
        @test occursin("2414", sprint(show, MIME("text/plain"), report))
        # They are still not converted, even though the factors are now equal to 1
        @test indices(quietly(() -> convert_to_si!(data)).skipped) == 3:7

        # Strict: an error and nothing is modified
        data = mixed()
        @test_throws ArgumentError convert_to_si!(data; strict = true)
        @test isequal(values_of(data), values_of(before))
        data = UFFFiles.UFFDataset[units(), nodes(), frf()]
        @test indices(convert_to_si!(data; strict = true).converted) == [1, 2, 3]

        # Partial conversion: abscissa of unknown direction, modal mass
        partial = (frf(abs_spec_dtype = 8, ref_dir = 4),
                   with(readuff(joinpath(readpath, "dataset55.unv"))[1]; analysis_type = 2,
                        r8 = (freq = 1., modal_mass = 2., modal_visc_dr = 0., modal_hyst_dr = 0.)))
        for ds in partial
            data = UFFFiles.UFFDataset[units(), deepcopy(ds)]
            report = quietly(() -> convert_to_si!(data))
            @test indices(report.converted) == [1, 2]
            @test indices(report.warnings) == [2]
            @test isempty(report.skipped)
            data = UFFFiles.UFFDataset[units(), deepcopy(ds)]
            @test_throws ArgumentError convert_to_si!(data; strict = true)
            @test data[2].data == ds.data
        end

        # Without any factor, the data are supposed to be in SI units: it must be said
        data = [nodes()]
        report = @test_logs (:warn, r"factors") convert_to_si!(data)
        @test data[1].node_coords == [1. 2. 3.]
        @test length(report.already_si) == 1 && length(report.warnings) == 1

        # Meaningless factors
        for bad in (0., -1., NaN, Inf)
            data = UFFFiles.UFFDataset[units(L = bad), nodes()]
            report = quietly(() -> convert_to_si!(data))
            @test indices(report.skipped) == [1, 2]
            @test data[2].node_coords == [1. 2. 3.]
            @test data[1].conversion_length === bad
        end
end

@testset "collect_to_mat compatibility" begin
        function58(; fields...) = with(Dataset58(); ord_dtype = 4, num_pts = 3, abs_spacing_type = 1, abs_min = 0.,
                                       abs_increment = 0.5, data = [1., 2., 3.], fields...)
        uneven(abscissa; fields...) = function58(; abs_spacing_type = 0, abs_increment = 0., abscissa, fields...)
        mode(; fields...) = with(Dataset55(); analysis_type = 2, dtype = 2, r8 = (freq = 10.,), node_number = [1, 2],
                                 data = [1. 2.; 3. 4.], fields...)

        # Compatible datasets, up to the rounding of the file
        @test size(collect_to_mat([function58(), function58(abs_increment = 0.5000001)])[1]) == (2, 3)
        @test size(collect_to_mat([uneven([0., 1., 3.]), uneven([0., 1.0000001, 3.])])[1]) == (2, 3)
        @test collect_to_mat([mode(), mode(r8 = (freq = 20.,))])[2] == [10., 20.]

        for (reference, others) in (
            function58() => (
                "ord_dtype" => function58(ord_dtype = 6, data = complex([1., 2., 3.])),
                "number of points" => function58(num_pts = 1, data = [1.]),
                "abs_spacing_type" => uneven([0., 0.5, 1.]),
                "abscissa" => function58(abs_increment = 0.6),
                "abscissa" => function58(abs_min = 0.1)),
            uneven([0., 1., 3.]) => ("abscissa" => uneven([0., 1.1, 3.]), "abscissa" => uneven([0., 1.])),
            mode() => (
                "analysis_type" => mode(analysis_type = 5),
                "dtype" => mode(dtype = 5, data = complex([1. 2.; 3. 4.])),
                "node_number" => mode(node_number = [1, 3]),
                "size of the data" => mode(data = [1. 2.])))
            for (field, other) in others
                error = try collect_to_mat([reference, reference, other]) catch e; e end
                @test error isa ArgumentError
                # The message gives the field and the position of the dataset
                @test error isa ArgumentError && occursin(field, error.msg) && occursin("3", error.msg)
            end
        end
end

# The tests of truncated files are run in another process, since an endless loop cannot be interrupted
@testset "truncated files" begin
        script = """
        using UFFFiles, Test
        for file in ARGS
            logger = Test.TestLogger()
            result = try
                data = Base.CoreLogging.with_logger(() -> readuff(file), logger)
                string(length(data), any(l -> occursin("-1", l.message), logger.logs) ? " warning" : " silent")
            catch e
                e isa UFFParseError && occursin("nexpected end of file", e.cause.msg) ? "unexpected end" : "other error: " * sprint(showerror, e)
            end
            println(basename(file), "|", result)
            flush(stdout)
        end
        """
        endless = ["dataset15", "dataset18", "dataset82", "dataset2411", "dataset2412", "dataset2414_node", "dataset2414_elt",
                   "dataset2414_node_elt", "dataset55"]
        finite = ["dataset151", "dataset164", "dataset1858", ("dataset58_case$(i)_ascii" for i in 1:8)...,
                  ("dataset58_case$(i)_binary" for i in 1:8)...]
        mktempdir() do dir
            expected = Dict{String, String}()
            files = String[]
            for name in [finite; endless]
                bytes = read(joinpath(readpath, name * ".unv"))
                last_delimiter = last(findlast(codeunits("    -1"), bytes)) - 6
                # Without the final delimiter
                write(joinpath(dir, name * "_delimiter.unv"), bytes[1:last_delimiter])
                expected[name * "_delimiter.unv"] = name in endless ? "unexpected end" : "1 warning"
                push!(files, joinpath(dir, name * "_delimiter.unv"))
                # Without the last record
                newline = UInt8('\n')
                stop = endswith(name, "binary") ? last_delimiter - 8 : findprev(==(newline), bytes, last_delimiter - 1)
                write(joinpath(dir, name * "_record.unv"), bytes[1:stop])
                expected[name * "_record.unv"] = "unexpected end"
                push!(files, joinpath(dir, name * "_record.unv"))
            end

            output = joinpath(dir, "output.txt")
            command = `$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $(joinpath(dir, "script.jl")) $files`
            write(joinpath(dir, "script.jl"), script)
            process = run(pipeline(command; stdout = output); wait = false)
            timer = Timer(_ -> kill(process, Base.SIGKILL), 120)
            wait(process)
            close(timer)
            @test success(process)
            results = Dict(split(line, "|"; limit = 2) for line in eachline(output))
            for (file, result) in expected
                @test (file, get(results, file, "endless")) == (file, result)
            end
        end
end

@testset "robust reading" begin
        source = read(joinpath(readpath, "dataset15.unv"), String)
        expected = readuff(joinpath(readpath, "dataset15.unv"))[1].node_coords
        mktempdir() do dir
            function check(content; extension = "unv", n = 1)
                file = joinpath(dir, "file.$extension")
                write(file, content)
                data = readuff(file)
                @test length(data) == n
                @test all(ds -> ds isa Dataset15 && ds.node_coords == expected, data)
            end

            # Blank or short lines out of the datasets
            for blank in ("\n", "\n\n", "  \n", "abc\n", "\r\n")
                check(source * blank)
                check(blank * source * blank * source; n = 2)
            end
            # Isolated delimiter at the end of the file
            check(source * "    -1\n")

            # Short and blank lines in an unknown dataset, spaces after the delimiter
            unknown = "    -1\n  9999\nabc\n\n    -1  12\n    -1   \n"
            check(unknown * source)
            check(source * unknown * source; n = 2)
            check(replace(source, "\n" => "\r\n"))
            # Unknown truncated dataset
            check(source * "    -1\n  9999\nabc\n")

            # Extension in upper case
            for extension in ("UNV", "Uff")
                check(source; extension)
                file = joinpath(dir, "output.$extension")
                writeuff(file, readuff(joinpath(readpath, "dataset15.unv")))
                @test readuff(file)[1].node_coords ≈ expected
            end
            @test_throws ArgumentError readuff(joinpath(dir, "file.txt"))
            @test_throws ArgumentError readuff(joinpath(dir, "file"))

            # Dataset 58b: line break between the data and the delimiter
            for i in 1:8
                bytes = read(joinpath(readpath, "dataset58_case$(i)_binary.unv"))
                reference = readuff(joinpath(readpath, "dataset58_case$(i)_binary.unv"))[1].data
                position = last(findlast(codeunits("    -1"), bytes)) - 6
                for newline in ("", "\n", "\r\n")
                    file = joinpath(dir, "binary.unv")
                    write(file, [bytes[1:position]; codeunits(newline); codeunits("    -1\n"); codeunits(source)])
                    data = readuff(file)
                    @test length(data) == 2
                    @test data[1].data == reference
                    @test data[2].node_coords == expected
                end
            end
        end
end

@testset "default datasets and keyword arguments" begin
        mktempdir() do dir
            file = joinpath(dir, "default.unv")
            writeuff(file, [Dataset82(), Dataset151()])
            ds = readuff(file)
            @test (ds[1].line_number, ds[1].num_nodes, ds[1].color, ds[1].id_line, ds[1].line_nodes) == (0, 0, 0, "", Int[])
            @test (ds[2].datetime_created, ds[2].datetime_last_saved) == ("", "")
            # A date without time
            writeuff(file, [Dataset151("", "", "", "17-Oct-25", 0, 0, 0, "18-Oct-25")])
            ds = readuff(file)
            @test (ds[1].datetime_created, ds[1].datetime_last_saved) == ("17-Oct-25", "18-Oct-25")

            # save transmits the keyword arguments to writeuff
            data = readuff(joinpath(readpath, "dataset58_case1_ascii.unv"))
            save(file, data; w58b = true)
            @test occursin("58b", String(read(file)[1:20]))
            @test load(file)[1].data == data[1].data
            save(file, data)
            @test !occursin("58b", String(read(file)[1:20]))

            # Any type of string
            name = SubString(file * "...", 1, ncodeunits(file))
            writeuff(name, data)
            @test readuff(name)[1].data ≈ data[1].data

            # Floating point format of a dataset 58b that is not supported
            bytes = read(joinpath(readpath, "dataset58_case1_binary.unv"))
            header = findfirst(codeunits("    58b     1     2"), bytes)
            bytes[last(header)] = UInt8('3')
            write(file, bytes)
            error = try readuff(file) catch e; e end
            @test error isa UFFParseError && occursin("floating point", error.cause.msg)
        end
end

# Connectivity: at most 8 nodes per line. Beam information: one entry per beam, not per element
@testset "dataset2412 long connectivity and beams" begin
        row(values) = join(lpad.(values, 10)) * "\n"
        # (fe descriptor, number of nodes)
        elements = [(118, 10), (21, 2), (116, 20), (115, 8), (94, 4), (24, 3), (21, 9), (117, 16)]
        nodes = [100i .+ (1:n) for (i, (_, n)) in enumerate(elements)]
        beams = [[i, 2i, 3i] for (i, (fe, _)) in enumerate(elements) if fe in (21, 24)]

        content = "    -1\n  2412\n"
        for (i, (fe, n)) in enumerate(elements)
            content *= row((i, fe, 1, 1, 7, n))
            fe in (21, 24) && (content *= row((i, 2i, 3i)))
            content *= join(row(line) for line in Iterators.partition(nodes[i], 8))
        end
        content *= "    -1\n"

        mktempdir() do dir
            file = joinpath(dir, "elements.unv")
            write(file, content)
            ds = readuff(file)
            @test length(ds) == 1
            @test ds[1].elements_ID == eachindex(elements)
            @test ds[1].connectivity == nodes
            @test ds[1].beam_info == beams
            @test connectivity_matrix(ds[1])[1, :] == [nodes[1]; fill(-1, 10)]
            writeuff(file, ds)
            @test read(file, String) == content
        end
end

@testset "convert_to_si abscissa and z-axis" begin
        L, F = 39.37, 0.2248
        units() = Dataset164(9, "Test", 2, L, F, 1., 273.15)
        quietly(f) = Base.CoreLogging.with_logger(f, Base.CoreLogging.NullLogger())
        # Force as a function of the displacement
        curve(; fields...) = with(Dataset58(); id1 = "curve", resp_dir = 1, ref_dir = 1, ord_dtype = 4, num_pts = 3,
                                  abs_spacing_type = 1, abs_min = 2., abs_increment = 0.5, abscissa = Float32[], data = ones(3),
                                  ord_spec_dtype = 13, abs_spec_dtype = 8, fields...)
        uneven(; fields...) = curve(; abs_spacing_type = 0, abs_min = 0., abs_increment = 0., abscissa = Float32[1, 2, 4], fields...)
        values_of(ds) = [getfield(ds, n) for n in fieldnames(typeof(ds))]
        convert_one(ds; strict = true) = (data = [units(), ds]; report = convert_to_si!(data; strict); (data[2], report))

        # Even spacing
        original = curve()
        ds, report = convert_one(original)
        @test (ds.abs_min, ds.abs_increment) == (2. * (1/L), 0.5 * (1/L))
        @test ds.data ≈ fill(1/F, 3)
        @test isempty(report.warnings) && getfield.(report.converted, :index) == [1, 2]
        changed = (:abs_min, :abs_increment, :data)
        @test all(n -> n in changed || getfield(ds, n) == getfield(original, n), fieldnames(Dataset58))
        # The dataset is replaced: the original one is entirely unchanged
        @test ds !== original
        @test values_of(original) == values_of(curve())

        # Uneven spacing, the type of the numbers is kept
        ds, _ = convert_one(uneven())
        @test ds.abscissa ≈ [1, 2, 4]/L
        @test eltype(ds.abscissa) == Float32

        # z-axis, General, and data without unit
        ds, _ = convert_one(curve(abs_spec_dtype = 18, zval = 3., z_spec_dtype = 13))
        @test ds.zval ≈ 3/F
        @test (ds.abs_min, ds.abs_increment) == (2., 0.5)
        ds, _ = convert_one(curve(abs_spec_dtype = 1, abs_len_unit_exp = 1, abs_force_unit_exp = 1))
        @test ds.abs_increment ≈ 0.5/(L*F)
        ds, report = convert_one(curve(ord_spec_dtype = 3))
        @test ds.abs_increment ≈ 0.5/L && ds.data == ones(3)
        @test getfield.(report.converted, :index) == [1, 2]

        # Nothing to convert on the axes: the dataset is modified in place
        original = curve(abs_spec_dtype = 18)
        ds, _ = convert_one(original)
        @test ds === original

        # Twice, also after writing and reading
        for original in (curve(), uneven())
            data = UFFFiles.UFFDataset[units(), original]
            convert_to_si!(data)
            once = data[2]
            convert_to_si!(data)
            @test data[2] === once
            mktempdir() do dir
                file = joinpath(dir, "curve.unv")
                writeuff(file, data)
                data = readuff(file)
                convert_to_si!(data)
                @test [data[2].abs_min, data[2].abs_increment] ≈ [once.abs_min, once.abs_increment] rtol=1e-4
                @test data[2].abscissa ≈ once.abscissa rtol=1e-4
            end
        end

        # A view converts a part of a vector
        data = [curve(), curve()]
        convert_to_si!(view(data, 2:2), units())
        @test data[1].abs_increment == 0.5 && data[2].abs_increment ≈ 0.5/L

        # A single dataset cannot be replaced: the abscissa is signaled
        ds = curve()
        report = quietly(() -> convert_to_si!(ds, units()))
        @test ds.data ≈ fill(1/F, 3) && ds.abs_increment == 0.5
        @test length(report.converted) == 1 && occursin("abscissa", only(report.warnings).reason)
        ds = curve(ord_spec_dtype = 3)
        @test length(quietly(() -> convert_to_si!(ds, units())).skipped) == 1
        ds = curve()
        @test_throws ArgumentError convert_to_si!(ds, units(); strict = true)
        @test values_of(ds) == values_of(curve())

        # Cannot be converted: rotation or translation, unknown type, temperature
        for fields in ((resp_dir = 4,), (ref_dir = -5,), (abs_spec_dtype = 21,), (abs_spec_dtype = 5,))
            ds, report = quietly(() -> convert_one(curve(; fields...); strict = false))
            @test (ds.abs_min, ds.abs_increment) == (2., 0.5)
            @test occursin("abscissa", only(report.warnings).reason)
            @test_throws ArgumentError convert_one(curve(; fields...))
        end
        # The unit of a frequency does not depend on the direction
        @test isempty(convert_one(curve(resp_dir = 4, abs_spec_dtype = 18))[2].warnings)
end

@testset "unknown datasets" begin
        nodes = read(joinpath(readpath, "dataset15.unv"))
        text(str) = Vector{UInt8}(codeunits(str))
        # Spaces and line breaks of all kinds, characters that are not UTF-8, and binary data that contain the delimiter
        binary = [text("\n    -1\n    15\n"); 0x00:0xff; text("\n    -1\n")]
        unknown = [
            "2467" => text("    -1\n  2467\n         1\nPart é \n  1.0E+00   \n\n abc\n    -1\n"),
            "9999" => text("    -1  \r\n  9999 more   \r\nabc\r\n    -1   \r\n"),
            "123" => [text("    -1\n   123\n"); 0xff; 0xfe; 0x00; text("\n    -1\n")],
            "77" => text("    -1\n    77\n    -1\n"),
            "151b" => [text("    -1\n   151b     1     2" * lpad(2, 12) * lpad(length(binary), 12) * "\nline 1\n    -1\n"); binary; text("    -1\n")]
        ]
        blocks = last.(unknown)
        mktempdir() do dir
            file, copy = joinpath(dir, "file.unv"), joinpath(dir, "copy.unv")
            content = [blocks[1]; nodes; blocks[2]; blocks[3]; blocks[5]; blocks[4]]
            write(file, content)

            # By default, nothing changes
            data = @test_logs (:warn, r"2467") (:warn, r"9999") (:warn, r"123") (:warn, r"151b") (:warn, r"77") readuff(file)
            @test dataset_type.(data) == [:Dataset15]

            data = @test_logs readuff(file; keep_unknown = true)
            @test dataset_type.(data) == [:RawDataset, :Dataset15, :RawDataset, :RawDataset, :RawDataset, :RawDataset]
            @test [ds.number for ds in data if ds isa RawDataset] == ["2467", "9999", "123", "151b", "77"]
            @test data[1].header == "  2467\n"
            @test startswith(String(collect(data[1].content)), "         1\nPart é \n")

            # Each block is written to the byte
            for (_, block) in unknown
                write(file, block)
                writeuff(copy, readuff(file; keep_unknown = true))
                @test read(copy) == block
            end
            # The written file contains all the blocks
            writeuff(copy, data)
            written = read(copy)
            @test all(block -> !isnothing(findfirst(block, written)), blocks)
            @test load(copy; keep_unknown = true)[2].node_coords ≈ data[2].node_coords

            # No line break at the end of the file, or truncated dataset
            write(file, blocks[1][1:end-1])
            data = readuff(file; keep_unknown = true)
            writeuff(copy, data)
            @test read(copy) == blocks[1][1:end-1]
            writeuff(copy, [data; data])
            @test read(copy) == [blocks[1]; blocks[1][1:end-1]]
            write(file, text("    -1\n  2467\nabc"))
            data = @test_logs (:warn, r"delimiter") readuff(file; keep_unknown = true)
            writeuff(copy, data)
            @test read(copy, String) == "    -1\n  2467\nabc\n    -1\n"

            # A dataset built by the user, and the other functions
            raw = RawDataset("2467", "  2467\n", text("abc\n"))
            writeuff(copy, [raw])
            @test read(copy, String) == "    -1\n  2467\nabc\n    -1\n"
            @test occursin("2467", sprint(show, raw))
            report = Base.CoreLogging.with_logger(() -> convert_to_si!([raw]), Base.CoreLogging.NullLogger())
            @test length(report.skipped) == 1
        end
end

@testset "located errors" begin
        nodes = read(joinpath(readpath, "dataset15.unv"), String)
        nlines = count("\n", nodes)
        function parse_error(content)
            mktempdir() do dir
                file = joinpath(dir, "file.unv")
                write(file, content)
                try readuff(file) catch e; e end
            end
        end

        # Dataset, position of its first delimiter, line of the record that cannot be read, cause
        bad = "    -1\n  2411\n         1         1         1        11\n  1.0E+00  2.0E+00\n    -1\n"
        error = parse_error(nodes * bad)
        @test error isa UFFParseError
        @test (error.dataset, error.position, error.line) == ("2411", ncodeunits(nodes), nlines + 4)
        @test error.cause isa ArgumentError
        message = sprint(showerror, error)
        @test all(occursin(message), ("2411", "line $(nlines + 4)", "2 of the 3 fields"))
        # The position can be used to read the dataset again
        @test String(codeunits(nodes * bad)[error.position .+ (1:6)]) == "    -1"
        # Windows line breaks
        error = parse_error(replace(nodes * bad, "\n" => "\r\n"))
        @test (error.position, error.line) == (ncodeunits(nodes) + nlines, nlines + 4)

        # Truncated dataset: the end of the file
        error = parse_error(nodes * "    -1\n  2411\n         1         1         1        11\n")
        @test (error.dataset, error.line) == ("2411", nlines + 3)

        # The line has no meaning in the binary data
        bytes = read(joinpath(readpath, "dataset58_case1_binary.unv"))
        error = parse_error(bytes[1:end-1000])
        @test error isa UFFParseError && error.dataset == "58b" && isnothing(error.line)
        @test occursin("58b", sprint(showerror, error))

        # Codes that are not in the specification
        ascii = read(joinpath(readpath, "dataset58_case1_ascii.unv"), String)
        record7 = split(ascii, "\n")[9]
        for (content, reason) in (
            replace(ascii, record7 => "         3" * record7[11:end]) => "ordinate data type",
            replace(ascii, record7 => record7[1:20] * "         7" * record7[31:end]) => "spacing",
            replace(read(joinpath(readpath, "dataset55.unv"), String), "         8         5         3" => "         8         9         3") => "data type")
            error = parse_error(content)
            @test error isa UFFParseError && occursin(reason, sprint(showerror, error))
        end

        # Short records: no BoundsError for the user
        for content in ("    -1\n    58\nNONE\n    -1\n", replace(ascii, r"\n[^\n]*\n    -1\s*$" => "\n 1.0\n    -1\n"))
            @test parse_error(content) isa UFFParseError
        end
end

# In another process, since an endless loop cannot be interrupted
@testset "files truncated anywhere" begin
        script = """
        using UFFFiles
        ncases = 0
        for file in ARGS, keep_unknown in (false, true)
            bytes = read(file)
            small = length(bytes) < 300_000
            stops = [round.(Int, range(0, length(bytes); length = small ? 25 : 4)); small ? (length(bytes) .- (1:12)) : Int[]]
            for stop in stops
                try
                    Base.CoreLogging.with_logger(Base.CoreLogging.NullLogger()) do
                        write(joinpath(dirname(@__FILE__), "truncated.unv"), bytes[1:stop])
                        readuff(joinpath(dirname(@__FILE__), "truncated.unv"); keep_unknown)
                    end
                catch error
                    error isa UFFParseError || println(basename(file), " at ", stop, ": ", typeof(error))
                    isempty(sprint(showerror, error)) && println(basename(file), ": no message")
                end
                global ncases += 1
            end
        end
        println("done: ", ncases > 1000)
        """
        mktempdir() do dir
            path, output = joinpath(dir, "script.jl"), joinpath(dir, "output.txt")
            write(path, script)
            files = filter(isfile, abspath.(readdir(readpath; join = true)))
            command = `$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $path $files`
            process = run(pipeline(command; stdout = output); wait = false)
            timer = Timer(_ -> kill(process, Base.SIGKILL), 180)
            wait(process)
            close(timer)
            @test success(process)
            @test readlines(output) == ["done: true"]
        end
end

# Stream that can only be read forward
struct ForwardOnly <: IO
        io::IOBuffer
end
Base.eof(s::ForwardOnly) = eof(s.io)
Base.read(s::ForwardOnly, ::Type{UInt8}) = read(s.io, UInt8)

@testset "streams, filtering and iteration" begin
        fields_of(data) = [getfield(ds, n) for ds in data for n in fieldnames(typeof(ds))]
        same(a, b) = isequal(fields_of(a), fields_of(b))
        files = ["dataset15.unv", "dataset151_164_58_55.unv", "dataset58_case1_binary.unv", "unsupported_dataset.unv", "dataset58_case8_ascii.unv"]
        unknown = Vector{UInt8}(codeunits("    -1\n  2467\nabc\n    -1\n"))
        # Some files have no final line break
        bytes = [reduce(vcat, [read(joinpath(readpath, file)); UInt8('\n')] for file in files[[1, 2, 3, 5]]); unknown]
        expected = readuff(IOBuffer(bytes); keep_unknown = true)
        @test dataset_type.(expected) == [:Dataset15, :Dataset151, :Dataset164, :Dataset58, :Dataset55, :Dataset58, :Dataset58, :RawDataset]

        # Streams
        for name in files
            file = joinpath(readpath, name)
            quietly(f) = Base.CoreLogging.with_logger(f, Base.CoreLogging.NullLogger())
            reference = quietly(() -> readuff(file))
            @test same(quietly(() -> open(readuff, file)), reference)
            @test same(quietly(() -> readuff(IOBuffer(read(file)))), reference)
            @test same(quietly(() -> readuff(ForwardOnly(IOBuffer(read(file))))), reference)
        end
        # The position is that of the stream
        io = IOBuffer("abcd    -1\n    15\nabc\n    -1\n")
        skip(io, 4)
        error = try readuff(io) catch e; e end
        @test error isa UFFParseError && error.position == 4

        # Selection of the datasets
        select(datasets; keep_unknown = false) = readuff(IOBuffer(bytes); datasets, keep_unknown)
        @test dataset_type.(@test_logs select([55, 58])) == [:Dataset58, :Dataset55, :Dataset58, :Dataset58]
        @test same(select([55, 58]), filter(ds -> ds isa Union{Dataset55, Dataset58}, expected))
        @test length(select(58)) == length(select((58,))) == length(select("58")) == length(select(["58"])) == 3
        @test length(select("58b")) == 1
        @test isempty(@test_logs select(Int[]))
        @test dataset_type.(@test_logs select([15, 2467]; keep_unknown = true)) == [:Dataset15, :RawDataset]
        @test length(@test_logs (:warn, r"2467") select([15, 2467])) == 1
        @test length(readuff(joinpath(readpath, files[2]); datasets = [164])) == 1
        @test length(load(joinpath(readpath, files[2]); datasets = [164])) == 1
        # The other datasets are not parsed: their errors do not matter
        bad = "    -1\n  2411\nabc\n    -1\n"
        content = [codeunits(bad); bytes]
        @test_throws UFFParseError readuff(IOBuffer(content))
        @test same(readuff(IOBuffer(content); datasets = 58), select(58))

        # Iteration
        @test same(collect(eachuff(IOBuffer(bytes); keep_unknown = true)), expected)
        @test eltype(eachuff(IOBuffer(bytes))) == UFFFiles.UFFDataset
        @test same([ds for ds in eachuff(IOBuffer(bytes); datasets = 58)], select(58))
        mktempdir() do dir
            file = joinpath(dir, "file.unv")
            write(file, bytes)
            iterator = eachuff(file; keep_unknown = true)
            @test same(collect(iterator), expected)
            @test !isopen(iterator.reader.io)
            # One dataset at a time: the error comes after the first ones
            write(file, [bytes; codeunits(bad)])
            n = 0
            iterator = eachuff(file; keep_unknown = true)
            @test_throws UFFParseError for _ in iterator
                n += 1
            end
            @test n == length(expected)
            @test !isopen(iterator.reader.io)
            # A stream given by the user is not closed
            open(file) do io
                @test dataset_type(first(eachuff(io))) == :Dataset15
                @test isopen(io)
            end
            @test_throws ArgumentError eachuff(joinpath(dir, "file.txt"))
        end
end

@testset "validate" begin
        fields_of(diagnostics) = [(d.level, d.field) for d in diagnostics]
        function58(; fields...) = with(Dataset58(); ord_dtype = 4, num_pts = 3, abs_spacing_type = 1, abs_increment = 0.5,
                                       abscissa = Float64[], data = [1., 2., 3.], fields...)

        # Dataset 58
        @test isempty(validate(function58()))
        @test isempty(validate(function58(abs_spacing_type = 0, abs_increment = 0., abscissa = [0., 1., 3.])))
        for (diagnostic, ds) in (
            (:error, :num_pts) => function58(num_pts = 4),
            (:error, :abs_increment) => function58(abs_increment = 0.),
            (:error, :abs_increment) => function58(abs_increment = -1.),
            (:error, :abs_increment) => function58(abs_increment = NaN),
            (:error, :abs_spacing_type) => function58(abs_spacing_type = 2),
            (:error, :abscissa) => function58(abs_spacing_type = 0, abscissa = [0., 1.]),
            (:warning, :abscissa) => function58(abscissa = [0., 1., 2.]),
            (:error, :ord_dtype) => function58(ord_dtype = 3),
            (:error, :ord_dtype) => function58(ord_dtype = 6),
            (:error, :ord_dtype) => function58(data = complex([1., 2., 3.])),
            (:warning, :ord_dtype) => function58(ord_dtype = 2),
            (:warning, :ord_dtype) => function58(data = Float32[1, 2, 3]))
            @test fields_of(validate(ds)) == [diagnostic]
            @test all(d -> !isempty(d.message), validate(ds))
        end
        # All the problems are returned
        @test length(validate(function58(num_pts = 4, abs_increment = 0., ord_dtype = 6))) == 3
        # A single point has no step
        @test isempty(validate(function58(num_pts = 1, abs_increment = 0., data = [1.])))

        # Nodes cited by the other datasets
        nodes = Dataset2411([1, 2], [1, 1], [1, 1], [1, 1], [0. 0. 0.; 1. 0. 0.])
        others = Dataset15([3], [1], [1], [1], [2. 0. 0.])
        shape(ids) = with(Dataset55(); node_number = ids, data = zeros(1, length(ids)))
        elements(ids) = Dataset2412([1], [94], [1], [1], [1], [length(ids)], [ids], Vector{Int}[])
        valid = [nodes, others, shape([1, 3]), function58(resp_node = 2, ref_node = 0), Dataset82(1, 3, 1, "", [1, 0, 3]), elements([1, 2, 3])]
        @test isempty(validate(valid))
        for (field, ds) in (:node_number => shape([1, 7]), :resp_node => function58(resp_node = 7), :ref_node => function58(ref_node = 7),
                            :line_nodes => Dataset82(1, 3, 1, "", [1, 0, 7]), :connectivity => elements([1, 7]))
            diagnostic = only(validate([valid; ds]))
            @test (diagnostic.index, diagnostic.level, diagnostic.field) == (7, :warning, field)
            @test occursin("7", diagnostic.message)
            # Without any node in the file, nothing can be verified
            @test isempty(validate([ds]))
        end
        # The diagnostics of each dataset are included, with its position
        @test [(d.index, d.field) for d in validate([nodes, function58(num_pts = 4)])] == [(2, :num_pts)]
        # Vector of any type, other datasets
        @test isempty(validate([function58()])) && isempty(validate(UFFFiles.UFFDataset[])) && isempty(validate(RawDataset()))
        # A wide file is summarized
        @test length(only(validate([nodes, shape(collect(1:1000))])).message) < 200
end

@testset "dataset 58b big endian" begin
        be(x::Real) = collect(reinterpret(UInt8, [hton(x)]))
        be(z::Complex) = [be(real(z)); be(imag(z))]
        mktempdir() do dir
            file = joinpath(dir, "big.unv")
            for i in 1:8
                bytes = read(joinpath(readpath, "dataset58_case$(i)_binary.unv"))
                reference = readuff(joinpath(readpath, "dataset58_case$(i)_binary.unv"))[1]
                start = findall(==(UInt8('\n')), bytes)[13]
                uneven = reference.abs_spacing_type == 0
                # The abscissa of the uneven double precision data has one or the other precision
                for T in (uneven && reference.ord_dtype in (4, 6) ? (Float32, Float64) : (Float32,))
                    data = reduce(vcat, uneven ? [be(T(reference.abscissa[k])); be(reference.data[k])] : be(reference.data[k]) for k in eachindex(reference.data))
                    header = split(String(bytes[1:start]), "\n"; keepempty = true)
                    header[2] = @sprintf("%6i%c%6i%6i%12i%12i%6i%6i%12i%12i", 58, 'b', 2, 2, 11, length(data), 0, 0, 0, 0)
                    write(file, [codeunits(join(header, "\n")); data; codeunits("    -1\n")])
                    ds = readuff(file)[1]
                    @test ds.data == reference.data && eltype(ds.data) == eltype(reference.data)
                    @test ds.abscissa ≈ reference.abscissa
                    # The other fields are the same, and the file is written in little endian
                    @test (ds.resp_node, ds.num_pts, ds.ord_dtype) == (reference.resp_node, reference.num_pts, reference.ord_dtype)
                    writeuff(file, [ds]; w58b = true)
                    @test readuff(file)[1].data == reference.data
                end
            end

            # Unknown byte order
            bytes = read(joinpath(readpath, "dataset58_case1_binary.unv"))
            position = last(findfirst(codeunits("    58b     1"), bytes))
            bytes[position] = UInt8('3')
            write(file, bytes)
            error = try readuff(file) catch e; e end
            @test error isa UFFParseError && occursin("byte order", sprint(showerror, error))
        end
end

@testset "frf_matrix" begin
        quietly(f) = Base.CoreLogging.with_logger(f, Base.CoreLogging.NullLogger())
        value(output, input, k) = complex(100output[1] + 10output[2] + input[1] + k/10, -(input[2] + k))
        frf(output, input; fields...) = with(Dataset58(); func_type = 4, resp_node = output[1], resp_dir = output[2],
                                             ref_node = input[1], ref_dir = input[2], ord_dtype = 6, num_pts = 4,
                                             abs_spacing_type = 1, abs_min = 5., abs_increment = 0.5, abscissa = Float64[],
                                             abs_spec_dtype = 18, ord_spec_dtype = 12, ord_denom_spec_dtype = 13,
                                             data = [value(output, input, k) for k in 1:4], fields...)

        # 3 outputs and 2 inputs in any order, with other datasets
        outputs, inputs = [(2, 3), (10, 1), (10, 3)], [(1, 3), (2, 3)]
        frfs = [frf(o, i) for o in outputs for i in inputs][[4, 1, 6, 3, 2, 5]]
        coherence = with(frfs[1]; func_type = 6)
        data = UFFFiles.UFFDataset[Dataset151(); frfs[1:3]; coherence; frfs[4:6]]
        result = @test_logs frf_matrix(data)
        @test propertynames(result) == (:H, :freq, :outputs, :inputs)
        @test size(result.H) == (3, 2, 4)
        @test result.H isa Array{ComplexF64, 3}
        @test result.freq == [5., 5.5, 6., 6.5]
        @test (result.outputs, result.inputs) == (outputs, inputs)
        @test result.H == [value(o, i, k) for o in outputs, i in inputs, k in 1:4]
        @test frf_matrix(frfs).H == result.H

        # Order: node, axis, then positive direction first
        dofs = [(1, 0), (1, 1), (1, -1), (1, 2), (1, -3), (1, 4), (2, 1)]
        @test frf_matrix([frf(o, (1, 1)) for o in reverse(dofs)]).outputs == dofs

        # Uneven spacing, single precision
        uneven = [frf(o, (1, 3); abs_spacing_type = 0, abscissa = Float32[1, 2, 4, 8], ord_dtype = 5, data = ComplexF32[1, 2, 3, 4im]) for o in outputs]
        result = frf_matrix(uneven)
        @test result.freq == [1, 2, 4, 8] && result.H isa Array{ComplexF32, 3}
        @test result.H[2, 1, :] == [1, 2, 3, 4im]

        # Missing channel
        result = @test_logs (:warn, r"\(10, 1\).*\(1, 3\)") frf_matrix(filter(ds -> (ds.resp_node, ds.resp_dir, ds.ref_node) != (10, 1, 1), frfs))
        @test all(z -> isnan(real(z)) && isnan(imag(z)), result.H[2, 1, :])
        @test count(isnan, result.H) == 4

        # Datasets that cannot be gathered
        for (reason, others) in ("abscissa" => [frf((3, 1), (1, 3); abs_increment = 0.6)],
                                 "number of points" => [frf((3, 1), (1, 3); num_pts = 1, data = [1im])],
                                 "abs_spacing_type" => [frf((3, 1), (1, 3); abs_spacing_type = 0, abscissa = [5., 5.5, 6., 6.5])],
                                 "several" => [frf((2, 3), (1, 3))])
            error = try frf_matrix([frfs; others]) catch e; e end
            @test error isa ArgumentError && occursin(reason, error.msg) && occursin("7", error.msg)
        end
        @test_throws ArgumentError frf_matrix([coherence])
        @test_throws ArgumentError frf_matrix(Dataset58[])
        # No implicit conversion: different quantities are signaled
        @test_logs (:warn, r"quantit") frf_matrix([frfs[1:5]; with(frfs[6]; ord_spec_dtype = 8)])

        # Signs of the directions
        z = [1. + 2im, -3. + 4im, 5. - 6im, 7im]
        for (response, reference, factor) in ((3, 3, 1), (-3, 3, -1), (3, -3, -1), (-3, -3, 1), (0, 3, 1), (0, -3, -1), (3, 0, 1), (-3, 0, -1), (-5, 1, -1))
            ds = frf((1, response), (2, reference); data = copy(z))
            before = deepcopy(ds)
            result = frf_matrix([ds])
            @test result.H[1, 1, :] == z
            @test (result.outputs, result.inputs) == ([(1, response)], [(2, reference)])
            result = frf_matrix([ds]; normalize_sign = true)
            @test result.H[1, 1, :] == factor .* z
            @test (result.outputs, result.inputs) == ([(1, abs(response))], [(2, abs(reference))])
            # The datasets are not modified
            @test all(n -> getfield(ds, n) == getfield(before, n), fieldnames(Dataset58))
        end
        # Opposite directions are two channels, or the same one once normalized
        opposite = [frf((1, 3), (2, 3)), frf((1, -3), (2, 3))]
        @test frf_matrix(opposite).outputs == [(1, 3), (1, -3)]
        @test_throws ArgumentError frf_matrix(opposite; normalize_sign = true)
end

@testset "dataset2420" begin
        matrices = [[1. 0. 0.; 0. 1. 0.; 0. 0. 1.; 0. 0. 0.], [0. 1. 0.; -1. 0. 0.; 0. 0. 1.; 10. -20. 1.2345678901234567e3]]
        rows(matrix, letter) = join((join(lpad(replace(@sprintf("%.16E", x), 'E' => letter), 25) for x in row) * "\n" for row in eachrow(matrix)))
        content(letter) = "    -1\n  2420\n         3\nPlate\n" *
                          "         1         0         8\nGlobal\n" * rows(matrices[1], letter) *
                          "         2         1         7\n\n" * rows(matrices[2], letter) * "    -1\n"
        mktempdir() do dir
            file, copy = joinpath(dir, "in.unv"), joinpath(dir, "out.unv")
            for letter in ('D', 'E')
                write(file, content(letter))
                ds = only(readuff(file))
                @test ds isa Dataset2420
                @test (ds.part_UID, ds.part_name) == (3, "Plate")
                @test (ds.cs_num, ds.cs_type, ds.color, ds.cs_name) == ([1, 2], [0, 1], [8, 7], ["Global", ""])
                @test ds.cs_matrix == matrices
                writeuff(copy, [ds])
                @test read(copy, String) == content('e')
            end
            # Default dataset, damaged datasets
            writeuff(copy, [Dataset2420()])
            @test isempty(only(readuff(copy)).cs_num)
            write(file, replace(content('E'), r" *\S+\n    -1\n$" => "\n    -1\n"))
            @test_throws UFFParseError readuff(file)
            write(file, content('E')[1:end-10])
            @test_throws UFFParseError readuff(file)
        end

        # Only the origin has a unit
        ds = Dataset2420(1, "", [1, 2], [0, 1], [8, 7], ["", ""], deepcopy(matrices))
        report = convert_to_si!([ds], Dataset164(9, "Test", 2, 10., 5., 1., 273.15))
        @test length(report.converted) == 1
        @test ds.cs_matrix[1] == matrices[1]
        @test ds.cs_matrix[2][1:3, :] == matrices[2][1:3, :]
        @test ds.cs_matrix[2][4, :] ≈ matrices[2][4, :]/10
end

@testset "keyword constructors" begin
        types = (Dataset15, Dataset18, Dataset55, Dataset58, Dataset82, Dataset151, Dataset164, Dataset1858,
                 Dataset2411, Dataset2412, Dataset2414, Dataset2420, RawDataset)
        same(a, b) = all(n -> isequal(getfield(a, n), getfield(b, n)) && typeof(getfield(a, n)) == typeof(getfield(b, n)), fieldnames(typeof(a)))
        for T in types
            names = fieldnames(T)[3:end]
            default = T()
            @test default isa T
            @test getfield(default, :type) == nameof(T)
            values = [getfield(default, n) for n in names]
            # Positional arguments, all or a part of them, still work
            @test same(T(values...), default)
            @test same(T(values[1]), default)
            # Each field, and all the fields in another order
            @test all(n -> same(T(; n => getfield(default, n)), default), names)
            @test same(T(; reverse([n => getfield(default, n) for n in names])...), default)
            # Unknown fields, or fields that cannot be chosen
            for name in (:unknown, :type, :name)
                error = try T(; name => 1) catch e; e end
                @test error isa ArgumentError && occursin(string(name), error.msg) && occursin(string(nameof(T)), error.msg)
            end
        end

        ds = Dataset58(func_type = 4, resp_node = 12, resp_dir = -3, data = [1., 2.])
        @test (ds.func_type, ds.resp_node, ds.resp_dir, ds.data, ds.ref_node) == (4, 12, -3, [1., 2.], 0)
        ds = Dataset164(conversion_length = 1000)
        @test (ds.conversion_length, ds.conversion_force, ds.units) == (1000., 1., 1)
        @test RawDataset(number = "2467").header == "  2467\n"
        # The default arrays are not shared
        push!(Dataset82().line_nodes, 1)
        push!(Dataset15(color = [1]).node_ID, 1)
        @test isempty(Dataset82().line_nodes) && isempty(Dataset15().node_ID)
end

@testset "convert_to_si dataset2414" begin
        L, F = 39.37, 0.2248
        ds164() = Dataset164(9, "Test", 2, L, F, 1., 273.15)
        quietly(f) = Base.CoreLogging.with_logger(f, Base.CoreLogging.NullLogger())
        nodal(; fields...) = Dataset2414(; dataset_location = 1, data_characteristic = 2, result_type = 8, dtype = 4,
                                         num_data_values = 3, data_info = (node_ID = [1, 2],), data_value = ones(2, 3), fields...)
        convert_one(ds; strict = true) = convert_to_si!([ds], ds164(); strict)

        # Result types of the specification: (translational, rotational)
        for (types, translation, rotation) in (
            ((8, 11, 12), 1/L, 1), ((4, 9, 32), 1/F, 1/(L*F)), ((2, 15, 19, 37, 47, 301), L^2/F, L/F), ((3, 20, 34, 35), 1, 1),
            ((7, 10), 1/(L*F), 1/(L*F)), ((28,), 1/L, 1/L), ((29,), 1/L^2, 1/L^2), ((30,), 1/L^3, 1/L^3), ((31,), L/F, 1/(L*F)))
            for result_type in types
                ds = nodal(; result_type)
                convert_one(ds)
                @test ds.data_value ≈ fill(translation, 2, 3)
                ds = nodal(; result_type, data_characteristic = 3, num_data_values = 6, dtype = 5, data_value = ones(ComplexF32, 2, 6))
                convert_one(ds)
                @test ds.data_value ≈ [fill(translation, 2, 3) fill(rotation, 2, 3)]
            end
        end

        # Elements, with two layers: vectors of values
        expected = [fill(1/L, 3); ones(3)]
        ds = nodal(dataset_location = 2, data_characteristic = 3, num_data_values = 6, data_info = (elt_ID = [1, 2], ndv_per_elt = [12, 6]),
                   data_value = [ones(12), ones(6)])
        @test length(convert_one(ds).converted) == 1
        @test ds.data_value ≈ [[expected; expected], expected]
        # Nodes on elements and points: one row per node, with two layers
        for location in (3, 5)
            ds = nodal(dataset_location = location, data_characteristic = 3, num_data_values = 6, data_value = [ones(4, 12), ones(2, 6)])
            convert_one(ds)
            @test ds.data_value ≈ [repeat([expected; expected]', 4), repeat(expected', 2)]
        end

        # Not converted: unknown units, temperatures, stress resultants (forces and moments per length), integers
        for fields in ((result_type = 94,), (result_type = 1001,), (result_type = 5,), (result_type = 13,), (result_type = 27,),
                       (data_characteristic = 6, result_type = 4), (dtype = 1, data_value = ones(Int, 2, 3)),
                       (dataset_location = 2, dtype = 1, data_value = [ones(Int, 3)]))
            ds = nodal(; fields...)
            before = deepcopy(ds.data_value)
            report = quietly(() -> convert_one(ds; strict = false))
            @test length(report.skipped) == 1 && !isempty(only(report.skipped).reason)
            @test ds.data_value == before
            @test_throws ArgumentError convert_one(ds)
        end
        # Modal mass
        ds = nodal(analysis_type = 2, real_analysis_type = (frequency = 1., modal_mass = 2., modal_visc_dr = 0., modal_hyst_dr = 0.))
        report = quietly(() -> convert_one(ds; strict = false))
        @test length(report.converted) == 1 && occursin("modal mass", only(report.warnings).reason)
        @test ds.real_analysis_type.modal_mass == 2

        # Files, twice
        for name in ("dataset2414_node", "dataset2414_elt", "dataset2414_node_elt")
            data = [ds164(); readuff(joinpath(readpath, name * ".unv"))]
            report = quietly(() -> convert_to_si!(data))
            once = deepcopy(data[2].data_value)
            quietly(() -> convert_to_si!(data))
            @test data[2].data_value == once
        end
        # Energies of a dataset 55
        ds = Dataset55(spec_dtype = 7, dtype = 2, data = ones(1, 2))
        convert_one(ds)
        @test ds.data ≈ fill(1/(L*F), 1, 2)
end

@testset "parametric types" begin
        # The type of the data is known by the compiler
        energy(ds) = (s = 0.; for x in ds.data; s += abs2(x); end; s)
        for (file, T) in ("dataset58_case1_ascii.unv" => Dataset58, "dataset58_case8_binary.unv" => Dataset58, "dataset55.unv" => Dataset55)
            ds = readuff(joinpath(readpath, file))[1]
            @test ds isa T && isconcretetype(typeof(ds))
            @test isconcretetype(fieldtype(typeof(ds), :data)) && ds.data isa DenseArray
            @test (@inferred energy(ds)) > 0
            @test (@allocated energy(ds)) <= 16 # The result, whatever the number of data
        end
        ds = readuff(joinpath(readpath, "dataset2414_node.unv"))[1]
        @test isconcretetype(fieldtype(typeof(ds), :data_value))
        @test isconcretetype(typeof(Dataset58()))

        # Vectors of datasets with different types of data
        single, double = Dataset58(data = Float32[1, 2]), Dataset58(data = [1., 2.])
        @test [single, double] isa Vector{<:Dataset58}
        @test dataset_type.([single, double]) == [:Dataset58, :Dataset58]

        # A converted copy must be allowed in the vector, otherwise nothing is modified
        curve(abscissa) = Dataset58(func_type = 1, ord_spec_dtype = 13, abs_spec_dtype = 8, num_pts = 2, abscissa = abscissa, data = [1., 2.])
        ds164 = Dataset164(conversion_length = 10., conversion_force = 5.)
        data = [curve([1., 2.])]
        convert_to_si!(data, ds164)
        @test data[1].abscissa ≈ [0.1, 0.2] && data[1].data ≈ [0.2, 0.4]
        data = [curve([1, 2])]
        @test_throws ArgumentError convert_to_si!(data, ds164; strict = true)
        @test data[1].abscissa == [1, 2] && data[1].data == [1., 2.]
        report = Base.CoreLogging.with_logger(() -> convert_to_si!(data, ds164), Base.CoreLogging.NullLogger())
        @test occursin("abscissa", only(report.warnings).reason)
        data = UFFFiles.UFFDataset[curve([1, 2])]
        convert_to_si!(data, ds164; strict = true)
        @test data[1].abscissa ≈ [0.1, 0.2]
end

@testset "display" begin
        detailed(ds) = sprint(show, MIME("text/plain"), ds)
        ds = Dataset58(func_type = 4, resp_node = 12, resp_dir = -3, ref_node = 1, ref_dir = 3, data = ones(ComplexF32, 20))
        @test string(ds) == "Dataset58(Frequency Response Function, response 12:-3, reference 1:3, 20 points)"
        @test string(Dataset58(func_type = 99, data = [1.])) == "Dataset58(function type 99, response 0:0, reference 0:0, 1 point)"
        @test string(Dataset55(analysis_type = 2, ndv_per_node = 3, node_number = [1, 2])) == "Dataset55(Normal mode, 2 nodes, 3 values per node)"

        # One line for each dataset of a file, all the fields for a single one
        for file in readdir(readpath, join = true)
            data = Base.CoreLogging.with_logger(() -> try readuff(file) catch; [] end, Base.CoreLogging.NullLogger())
            for ds in data
                line = string(ds)
                @test startswith(line, "$(nameof(typeof(ds)))(") && !occursin('\n', line) && length(line) < 200
                text = detailed(ds)
                @test all(name -> occursin("    $name: ", text), fieldnames(typeof(ds))) && !endswith(text, '\n')
            end
            isempty(data) || @test count('\n', detailed(data)) == length(data)
        end
        raw = readuff(IOBuffer("    -1\n  2467\n         1\n    -1\n"); keep_unknown = true)[1]
        @test string(raw) == "RawDataset(number 2467, 11 bytes)"

        # Large named tuples are shortened
        ds = Dataset2414(int_analysis_type = (a = 1, b = 2, c = 3, d = 4, e = 5, f = 6))
        @test occursin("d: Int64 4", detailed(ds)) && occursin("... (2 more fields)", detailed(ds))
end

@testset "fast reading of the numbers" begin
        read_fields, append_fields! = UFFFiles.read_fields, UFFFiles.append_fields!
        I10, E13, D25 = UFFFiles.I10, UFFFiles.E13, UFFFiles.D25

        # The same values as Scanf, or nothing: the line is then read by Scanf
        for line in ("         1         2         3", "1 2 3", "+5 -3 007", "         1         2         3  \t", "1\t2 3",
                     "1234567890         2         3", "1 2", "", "1 2 x", "1 2.5 3", "1 2 0x1F", "1 é 3", "- 1 2")
            values = read_fields(line, (I10, I10, I10))
            @test isnothing(values) || (3, values...) === (UFFFiles.@scanf(line, "%10d%10d%10d", Int, Int, Int))
        end
        for line in ("  1.00000E+00 -2.50000E-10", "1 2", ".5 5.", "-0.0 1e400", "1.0e5 1.E-400", "1.00000E+00-1.00000E+00", "1.0+10 2", "1.5D3 2",
                     "NaN Inf", "0x1p3 1", "1.0", "1.0 .", "1.23456789012345 1")
            values = read_fields(line, (E13, E13))
            @test isnothing(values) || (2, values...) === (UFFFiles.@scanf(line, "%13e%13e", Float64, Float64))
        end
        @test read_fields("         1         2         3", (I10, I10, I10)) === (1, 2, 3)
        @test read_fields("        12  1.00000E+00", (I10, E13)) === (12, 1.)
        @test read_fields(SubString("x 12 -2.5D", 2, 9), (I10, E13)) === (12, -2.5)
        @test read_fields("  123456781234567890", (I10, I10)) === (12345678, 1234567890)
        values = [0.]
        @test append_fields!(values, " 1.0 2.0 3.0", E13, 2) && values == [0, 1, 2]
        @test !append_fields!(values, " 1.0 x", E13, 2) && values == [0, 1, 2]
        @test !append_fields!(values, " 1.0", E13, 2) && values == [0, 1, 2]

        # Lines that are not written as usual
        ds(number, lines...) = only(readuff(IOBuffer(join(("    -1", lpad(number, 6), lines..., "    -1", ""), "\n"))))
        @test ds(15, "1 2 3 4 1.5D+01 2.5 -3", "         5         6         7         8  1.00000E+00-2.00000E+00  3.00000E+00").node_coords == [15 2.5 -3; 1 -2 3]
        @test ds(2411, "1 2 3 4", "   1.0000000000000000D+00   2.0000000000000000d-01   3.0000000000000000E+00").node_coords == [1 0.2 3]
        elements = ds(2412, "1 115 1 1 7 9", "1 2 3 4 5 6 7 8", "9", "2 21 1 1 7 2", "0 1 2", "3 4")
        @test elements.connectivity == [1:9, [3, 4]] && elements.beam_info == [[0, 1, 2]]
        header = ("a", "b", "c", "d", "e", "1 5 3 8 5 4", "2 1 1 1 0 0 0 0", " 0.0"^6)
        nodal = ds(55, header..., "7", "1.0 2.0 3.0 4.0 5.0 6.0", "7.0 8.0D0", "9", "  1.00000E+00-1.00000E+00  0.00000E+00  0.00000E+00  0.00000E+00  0.00000E+00", " 1. 2.")
        @test nodal.node_number == [7, 9] && nodal.data == [1+2im 1-1im; 3+4im 0; 5+6im 0; 7+8im 1+2im]

        # Number of allocations: a few ones per line
        n = 5000
        writeuff(joinpath(writepath, "fast.unv"), [Dataset55(analysis_type = 5, r7 = (field1 = 2, field2 = 1, load_case_num = 1, freq_step_num = 1),
            r8 = (freq = 1.,), dtype = 5, ndv_per_node = 3, node_number = collect(1:n), data = rand(ComplexF64, 3, n))])
        bytes = read(joinpath(writepath, "fast.unv"))
        readuff(IOBuffer(bytes))
        @test Base.gc_alloc_count((@timed readuff(IOBuffer(bytes))).gcstats) < 10*2n
end

@testset "with_units" begin
        # The message tells what is missing
        code = "using UFFFiles; try; with_units(Dataset58()); catch e; showerror(stdout, e); end"
        script = joinpath(mktempdir(), "hint.jl")
        write(script, code)
        output = read(`$(Base.julia_cmd()) --startup-file=no --project=$(Base.active_project()) $script`, String)
        @test occursin("Unitful must be loaded", output)
end

@testset "with_units values" begin
        u = Unitful
        frf(; fields...) = Dataset58(; func_type = 4, resp_dir = 1, ref_dir = 1, abs_spacing_type = 1, abs_min = 1., abs_increment = 0.5,
            abs_spec_dtype = 18, ord_spec_dtype = 12, ord_denom_spec_dtype = 13, data = ComplexF32[1, 2im], fields...)
        abscissa, data = with_units(frf())
        @test abscissa == [1., 1.5]*u.Hz && data == ComplexF32[1, 2im]*(u.m/u.s^2/u.N)
        @test real(eltype(data).parameters[1]) == Float32

        # Every specific data type has the dimension given by the table of the specification
        for spec in (2, 3, 8, 9, 11, 12, 13, 15, 16), dir in (1, 5)
            ds = frf(func_type = 1, resp_dir = dir, ord_spec_dtype = spec, ord_denom_spec_dtype = 0)
            unit = u.unit(first(with_units(ds).data))
            len, force, _ = UFFFiles.unit_exponents(spec, dir == 5)
            # A force is a mass times a length divided by the square of a time
            exponent(name) = sum((d.power for d in typeof(u.dimension(unit)).parameters[1] if u.name(d) == name), init = 0//1)
            @test (exponent(:Mass), exponent(:Length)) == (force, len + force)
        end

        # Conversion with the factors of the dataset 164, the same as convert_to_si!
        ds164 = Dataset164(conversion_length = 1000., conversion_force = 2.)
        for fields in ((;), (func_type = 2, ord_denom_spec_dtype = 0), (resp_dir = -4,), (ref_dir = 6,), (abs_spec_dtype = 8,),
                       (abs_spacing_type = 0, abscissa = Float32[1, 3]), (ord_spec_dtype = 2, ord_denom_spec_dtype = 0, func_type = 12))
            ds = frf(; fields...)
            quantities = with_units(ds, ds164)
            converted = UFFFiles.UFFDataset[ds]
            convert_to_si!(converted, deepcopy(ds164))
            @test quantities.data ≈ with_units(converted[1]).data
            @test collect(quantities.abscissa) ≈ collect(with_units(converted[1]).abscissa)
        end
        @test with_units(frf(func_type = 2)).data[1] == 1f0*(u.m/u.s^2/u.N)^2
        @test with_units(frf(func_type = 6, ord_spec_dtype = 0)).data == [1, 2im]

        # Unknown units
        for fields in ((ord_spec_dtype = 0,), (ord_spec_dtype = 1,), (ord_spec_dtype = 5,), (ord_denom_spec_dtype = 6,), (func_type = 9,),
                       (abs_spec_dtype = 0,), (abs_spec_dtype = 8, resp_dir = 4))
            @test_throws ArgumentError with_units(frf(; fields...))
        end
        @test_throws ArgumentError with_units(frf(), Dataset164(conversion_length = 0.))

        nodes = Dataset2411(nodes_ID = [1], node_coords = [1000. 2000. 0.])
        @test with_units(nodes, ds164) == [1. 2. 0.]*u.m && nodes.node_coords == [1000. 2000. 0.]
end

@testset "numbers that fill their field" begin
        ds(number, lines...) = only(readuff(IOBuffer(join(("    -1", lpad(number, 6), lines..., "    -1", ""), "\n"))))
        record(values...) = join(lpad.(values, 10))
        big = 1234567890
        elements = ds(2412, record(big, 115, big, 1, 7, 3), record(12345678, big, big), record(5, 21, 1, big, 7, 9), record(0, big, 1),
            record(1, big, 3, 4, big, 6, 7, big), record(9))
        @test elements.connectivity == [[12345678, big, big], [1, big, 3, 4, big, 6, 7, big, 9]]
        @test elements.phys_property == [big, 1] && elements.mat_property == [1, big] && elements.beam_info == [[0, big, 1]]
        @test ds(2411, record(1, big, 2, 3), "   1.0000000000000000D+00"^3).coord_system == [big]
        @test ds(15, record(1, big, 2, 3) * "  1.00000E+00"^3).def_cs_num == [big]
        @test ds(82, record(1, 11, 3), "", record(1, big, 0, 4, 5, 6, 7, big), record(12, big, 3)).line_nodes == [1, big, 0, 4, 5, 6, 7, big, 12, big, 3]
        @test ds(18, record(1, 0, big, 8, 1), "CS", "  0.00000E+00"^6, "  0.00000E+00"^3).ref_cs_num == [big]
end

@testset "convert_to_si coherence" begin
        ds164 = Dataset164(conversion_length = 10., conversion_force = 5.)
        for func_type in (6, 21, 26), spec in (0, 1, 12) # Coherence, partial and multiple coherences
            ds = Dataset58(func_type = func_type, resp_dir = 1, ref_dir = 1, ord_spec_dtype = spec, ord_len_unit_exp = 1, ord_denom_spec_dtype = 13,
                abs_spec_dtype = 18, data = [1., 0.5])
            report = convert_to_si!([ds], deepcopy(ds164))
            @test ds.data == [1, 0.5] && isempty(report.converted) && isempty(report.skipped) && length(report.already_si) == 1
        end
end
