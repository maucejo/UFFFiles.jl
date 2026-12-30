# Compact display of the datasets, for example in a vector: the type, followed by the main information.
# The detailed display is defined by `@show_data`.

Base.show(io::IO, ds::UFFDataset) = print(io, nameof(typeof(ds)), "(", join(filter(!isempty, main_information(ds)), ", "), ")")

const FUNCTION_TYPES = (
    "General or Unknown", "Time Response", "Auto Spectrum", "Cross Spectrum", "Frequency Response Function", "Transmissibility",
    "Coherence", "Auto Correlation", "Cross Correlation", "Power Spectral Density", "Energy Spectral Density",
    "Probability Density Function", "Spectrum", "Cumulative Frequency Distribution", "Peaks Valley", "Stress/Cycles", "Strain/Cycles",
    "Orbit", "Mode Indicator Function", "Force Pattern", "Partial Power", "Partial Coherence", "Eigenvalue", "Eigenvector",
    "Shock Response Spectrum", "Finite Impulse Response Filter", "Multiple Coherence", "Order Function"
)

const ANALYSIS_TYPES = Dict(
    0 => "Unknown", 1 => "Static", 2 => "Normal mode", 3 => "Complex eigenvalue first order", 4 => "Transient",
    5 => "Frequency response", 6 => "Buckling", 7 => "Complex eigenvalue second order", 9 => "Static non-linear"
)

count_items(n, singular) = "$n $singular" * (n == 1 ? "" : "s")
count_items(values::AbstractVector, singular) = count_items(length(values), singular)
analysis_name(code) = get(ANALYSIS_TYPES, code, "analysis type $code")

main_information(::UFFDataset) = ()
main_information(ds::Dataset15) = (count_items(ds.node_ID, "node"),)
main_information(ds::Dataset18) = (count_items(ds.cs_num, "coordinate system"),)
main_information(ds::Dataset55) = (analysis_name(ds.analysis_type), count_items(ds.node_number, "node"), count_items(ds.ndv_per_node, "value") * " per node")
main_information(ds::Dataset58) = (
    get(FUNCTION_TYPES, ds.func_type + 1, "function type $(ds.func_type)"),
    "response $(ds.resp_node):$(ds.resp_dir)",
    "reference $(ds.ref_node):$(ds.ref_dir)",
    count_items(ds.data, "point")
)
main_information(ds::Dataset82) = ("line $(ds.line_number)", count_items(ds.num_nodes, "node"))
main_information(ds::Dataset151) = (ds.model_name,)
main_information(ds::Dataset164) = (ds.description, "length factor $(ds.conversion_length)", "force factor $(ds.conversion_force)")
main_information(ds::Dataset2411) = (count_items(ds.nodes_ID, "node"),)
main_information(ds::Dataset2412) = (count_items(ds.elements_ID, "element"),)
main_information(ds::Dataset2414) = (ds.analysis_dname, analysis_name(ds.analysis_type))
main_information(ds::Dataset2420) = (ds.part_name, count_items(ds.cs_num, "coordinate system"))
main_information(ds::RawDataset) = ("number $(ds.number)", count_items(length(ds.content), "byte"))
