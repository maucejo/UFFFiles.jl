"""
    validate(ds)
    validate(data)

Checks the consistency of a dataset, or of all the datasets of a vector, and returns the list of the problems. No error is thrown.

**Input**
- `ds`: A dataset.
- `data`: A vector of datasets.

**Output**
- A vector of named tuples `(level, field, message)`, or `(index, level, field, message)` for a vector of datasets, where `index` is the position of the dataset. The vector is empty if no problem is found. The level is `:error` if the dataset is not consistent or cannot be written correctly, and `:warning` if it must be checked.

**Notes**

Only the following points are checked:
- `Dataset58`: number of points, spacing, abscissa and type of the data;
- vector of datasets: the nodes used in `Dataset55`, `Dataset58`, `Dataset82` and `Dataset2412` exist in a `Dataset15` or a `Dataset2411` of the vector, if there is one.
"""
validate(::UFFDataset) = Diagnostic[]

const Diagnostic = @NamedTuple{level::Symbol, field::Symbol, message::String}
const IndexedDiagnostic = @NamedTuple{index::Int, level::Symbol, field::Symbol, message::String}

function validate(ds::Dataset58)
    diagnostics = Diagnostic[]
    report(level, field, message) = push!(diagnostics, Diagnostic((level, field, message)))
    n = length(ds.data)

    ds.num_pts == n || report(:error, :num_pts, "num_pts is $(ds.num_pts), but there are $n data")

    if ds.abs_spacing_type == 1 # Even
        n <= 1 || (isfinite(ds.abs_increment) && ds.abs_increment > 0) ||
            report(:error, :abs_increment, "the abscissa increment is $(ds.abs_increment), it must be positive")
        isempty(ds.abscissa) || report(:warning, :abscissa, "the abscissa is ignored, since the spacing is even (abs_spacing_type = 1)")
    elseif ds.abs_spacing_type == 0 # Uneven
        length(ds.abscissa) == n || report(:error, :abscissa, "there are $(length(ds.abscissa)) abscissa values for $n data")
    else
        report(:error, :abs_spacing_type, "abs_spacing_type is $(ds.abs_spacing_type), it must be 0 (uneven) or 1 (even)")
    end

    if !(ds.ord_dtype in (2, 4, 5, 6))
        report(:error, :ord_dtype, "ord_dtype is $(ds.ord_dtype), it must be 2, 4, 5 or 6")
    elseif any(x -> (x isa Complex) != (ds.ord_dtype in (5, 6)), ds.data)
        expected = ds.ord_dtype in (5, 6) ? "complex" : "real"
        report(:error, :ord_dtype, "ord_dtype $(ds.ord_dtype) is for $expected data, but the data are of type $(eltype(ds.data))")
    else
        precision = ds.ord_dtype in (2, 5) ? Float32 : Float64
        other = precision == Float32 ? Float64 : Float32
        eltype(ds.data) in (other, Complex{other}) &&
            report(:warning, :ord_dtype, "ord_dtype $(ds.ord_dtype) is for $precision numbers, but the data are of type $(eltype(ds.data))")
    end

    return diagnostics
end

function validate(data::AbstractVector{<:UFFDataset})
    diagnostics = IndexedDiagnostic[]
    known = Set{Int}()
    for ds in data
        ds isa Union{Dataset15, Dataset2411} && union!(known, node_labels(ds))
    end

    for (index, ds) in pairs(IndexLinear(), data)
        for (; level, field, message) in validate(ds)
            push!(diagnostics, IndexedDiagnostic((index, level, field, message)))
        end

        isempty(known) && continue
        for (field, nodes) in cited_nodes(ds)
            # The label 0 is not a node: undefined in dataset 58, move of the pen in dataset 82
            missing_nodes = sort!(unique(node for node in nodes if node != 0 && !(node in known)))
            isempty(missing_nodes) && continue
            n = length(missing_nodes)
            list = join(first(missing_nodes, 5), ", ") * (n > 5 ? ", … ($n nodes)" : "")
            push!(diagnostics, IndexedDiagnostic((index, :warning, field, "nodes not defined in a dataset 15 or 2411: $list")))
        end
    end

    return diagnostics
end

node_labels(ds::Dataset15) = ds.node_ID
node_labels(ds::Dataset2411) = ds.nodes_ID

# Fields that contain node labels
cited_nodes(::UFFDataset) = ()
cited_nodes(ds::Dataset55) = (:node_number => ds.node_number,)
cited_nodes(ds::Dataset58) = (:resp_node => (ds.resp_node,), :ref_node => (ds.ref_node,))
cited_nodes(ds::Dataset82) = (:line_nodes => ds.line_nodes,)
cited_nodes(ds::Dataset2412) = (:connectivity => Iterators.flatten(ds.connectivity),)
