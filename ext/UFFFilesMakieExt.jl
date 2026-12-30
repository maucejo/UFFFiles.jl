module UFFFilesMakieExt

using UFFFiles, Makie
using UFFFiles: abscissa_values

const Nodes = Union{Dataset15, Dataset2411}

# Functions: `lines(ds)`, `scatter(ds)`... The modulus is plotted if the data are complex.
Makie.plottype(::Dataset58) = Lines
Makie.convert_arguments(P::Makie.PointBased, ds::Dataset58) =
    Makie.convert_arguments(P, abscissa_values(ds), eltype(ds.data) <: Complex ? abs.(ds.data) : ds.data)

# Nodes: `scatter(nodes)`
points(ds::Nodes) = [Point3f(x, y, z) for (x, y, z) in eachrow(ds.node_coords)]

Makie.plottype(::Nodes) = Scatter
Makie.convert_arguments(P::Makie.PointBased, ds::Nodes) = Makie.convert_arguments(P, points(ds))

# Trace lines: `lines(nodes, trace)`. A node 0 lifts the pen.
Makie.plottype(::Nodes, ::Dataset82) = Lines
function Makie.convert_arguments(P::Makie.PointBased, nodes::Nodes, trace::Dataset82)
    labels = nodes isa Dataset15 ? nodes.node_ID : nodes.nodes_ID
    position = Dict(zip(labels, points(nodes)))
    position[0] = Point3f(NaN)
    missing_nodes = setdiff(trace.line_nodes, keys(position))
    isempty(missing_nodes) || throw(ArgumentError("The coordinates of the nodes $(join(missing_nodes, ", ")) of the trace line are missing."))
    return Makie.convert_arguments(P, [position[node] for node in trace.line_nodes])
end

end
