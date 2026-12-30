# Keyword constructors: Dataset58(func_type = 4, resp_node = 12, data = H)
#
# The positional constructors give the default values. Their first argument has no default value, since a method without
# argument would be the same as the method with keyword arguments only.
for (T, first_value) in (
    (:Dataset15, :(Int[])),
    (:Dataset18, :(Int[])),
    (:Dataset55, ""),
    (:Dataset58, ""),
    (:Dataset82, 0),
    (:Dataset151, ""),
    (:Dataset164, 1),
    (:Dataset1858, 0),
    (:Dataset2411, :(Int[])),
    (:Dataset2412, :(Int[])),
    (:Dataset2414, 0),
    (:Dataset2420, 1)
)
    @eval $T(; fields...) = with_fields($T($first_value), values(fields))
end

# The default header depends on the number
RawDataset(; number = "", fields...) = with_fields(RawDataset(number), values(fields))

# Copy of a dataset with other values in some fields. The parameters of its type can change, hence the use of `wrapper`.
function with_fields(default::T, fields::NamedTuple) where {T <: UFFDataset}
    names = fieldnames(T)[3:end] # Without `type` and `name`, that are always the same
    unknown = setdiff(keys(fields), names)
    if !isempty(unknown)
        throw(ArgumentError("$(nameof(T)) has no field $(join(unknown, ", ")) that can be chosen. Fields: $(join(names, ", "))."))
    end

    isempty(fields) && return default
    return Base.typename(T).wrapper((get(fields, name, getfield(default, name)) for name in names)...)
end
