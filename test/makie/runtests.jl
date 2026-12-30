# Tests of the Makie extension, apart from the others since Makie is long to install:
#
#   julia --project=test/makie -e 'using Pkg; Pkg.develop(path = "."); Pkg.instantiate()'
#   julia --project=test/makie test/makie/runtests.jl

using UFFFiles, CairoMakie, Test

@testset "Makie extension" begin
    points(plot) = plot[1][]

    # Functions
    ds = Dataset58(func_type = 4, abs_spacing_type = 1, abs_min = 1., abs_increment = 0.5, data = ComplexF32[3+4im, 1])
    @test points(lines(ds).plot) == [Point2(1, 5), Point2(1.5, 1)]
    @test plot(ds).plot isa Lines
    @test points(scatter(Dataset58(abs_spacing_type = 0, abscissa = [1., 4.], data = [-1., 2.])).plot) == [Point2(1, -1), Point2(4, 2)]
    figure, axis = lines(ds; axis = (yscale = log10,), label = "FRF")
    @test !isempty(sprint(show, MIME("image/svg+xml"), figure))

    # Geometry
    nodes = Dataset2411(nodes_ID = [10, 20, 30], node_coords = [0. 0 0; 1 0 0; 1 1 2])
    @test points(scatter(nodes).plot) == [Point3(0, 0, 0), Point3(1, 0, 0), Point3(1, 1, 2)]
    @test plot(nodes).plot isa Scatter
    @test points(scatter(Dataset15(node_ID = [1], node_coords = [1. 2 3])).plot) == [Point3(1, 2, 3)]
    trace = Dataset82(line_number = 1, num_nodes = 4, line_nodes = [10, 20, 0, 30])
    line = points(lines(nodes, trace).plot)
    @test line[[1, 2, 4]] == [Point3(0, 0, 0), Point3(1, 0, 0), Point3(1, 1, 2)] && all(isnan, line[3])
    @test_throws Exception lines(nodes, Dataset82(line_nodes = [10, 99]))
end
