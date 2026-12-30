"""
    extend_line(line::String) -> String

Extends a line to 80 characters by adding spaces if it is shorter than 80 characters and trim to 80 if req'd.

**Input**
- `line::String`: The line to be extended.

**Output**
- `extended_line::String`: The line extended to 80 characters.
"""
function extend_line(line)
    # Function to extend a line to 80 characters by adding spaces
    nl = length(line)
    if nl < 80
        line *= " "^(80 - nl)
    end

    line = length(line) > 80 ? line[1:80] : line

    return line
end

"""
    fortran_reals(line) -> String

Replaces the exponent letter `D` of Fortran by `E` in a record that only contains numbers, since Julia and Scanf do not read it.

**Input**
- `line`: The record to be converted.

**Output**
- The record, whose numbers can be parsed.
"""
fortran_reals(line) = replace(line, 'D' => 'E', 'd' => 'e')

"""
    check_field_count(count, expected, record)

Throws an error if a record has fewer readable fields than expected. Otherwise, Scanf replaces the missing ones by zero.

**Inputs**
- `count`: The number of fields read by `@scanf`.
- `expected`: The number of fields of the record.
- `record`: The record, for the error message.
"""
function check_field_count(count, expected, record)
    count >= expected && return nothing
    throw(ArgumentError("Only $(max(count, 0)) of the $expected fields could be read in the record \"$record\"."))
end

"""
    check_code(value, allowed, name)

Throws an error if a code read in a dataset is not one of the values of the specification.
"""
function check_code(value, allowed, name)
    value in allowed && return nothing
    throw(ArgumentError("The $name $value is not supported (allowed values: $(join(allowed, ", ")))."))
end

"""
    is_delimiter(line) -> Bool

Tells if a line is the delimiter `    -1` that starts and ends a dataset, whatever the spaces that follow it.
"""
is_delimiter(line) = rstrip(line) == "    -1"

"""
    read_record(io) -> String

Reads the next line of a dataset. Throws an error at the end of the file, where `readline` returns an empty line endlessly.
"""
function read_record(io)
    eof(io) && throw(ArgumentError("Unexpected end of file or dataset: some records are missing."))
    return readline(io)
end

"""
    read_delimiter(io)

Reads the delimiter `    -1` that ends a dataset, once all its records are read. Blank lines can precede it.
"""
function read_delimiter(io)
    ignored = 0
    while !eof(io)
        line = readline(io)
        if is_delimiter(line)
            ignored > 0 && @warn "$ignored unexpected line(s) ignored at the end of a dataset"
            return
        end
        ignored += !all(isspace, line)
    end

    @warn "The final delimiter \"    -1\" of a dataset is missing, or some of its records"
    return
end

## Macro
"""
    @show_struct struct StructName
        field1::Type1
        field2::Type2
        ...
    end

    Or for NamedTuples:
    @show_struct NamedTuple{(:field1, :field2, ...), Tuple{Type1, Type2, ...}}

Macro that automatically generates an enhanced display method for a structure or a NamedTuple type.

This macro applies to a structure definition or a NamedTuple type and overloads the `Base.show`
function for `MIME"text/plain"` (detailed display of a single object) to provide formatted output that includes the type name and, for each field,
its name, type, and value.

**Display Format**
- For simple types (Number, String, Symbol): displays the value directly
- For arrays (AbstractArray):
  - If elements are simple types and the array contains 10 elements or less:
    displays all elements
  - If elements are simple types and the array contains more than 10 elements:
    displays the first 5 elements followed by "..."
  - Always includes an array summary (dimensions and type)
- For other types: displays the type and standard representation

**Example**
```julia
@show_data struct MyStruct
    x::Int
    y::String
end

@show_data NamedTuple{(:x, :y), Tuple{Int, String}}

s = MyStruct(1, "hello")
t = (x = 1, y = "hello")
"""
macro show_data(expr)
    # Check if we have a struct definition or a type expression
    if expr.head == :struct
        # Handle struct definition as before
        struct_def = expr.args[2]

        # Extract the base type name without parameters
        base_name = nothing
        if isa(struct_def, Symbol)
            # Simple case: struct Name
            base_name = struct_def
        elseif isa(struct_def, Expr)
            if struct_def.head == :<:
                # Case: struct Name <: Parent or struct Name{T} <: Parent
                subtype_expr = struct_def.args[1]
                if isa(subtype_expr, Symbol)
                    base_name = subtype_expr
                elseif isa(subtype_expr, Expr) && subtype_expr.head == :curly
                    # Handle parametric type: struct Name{T}
                    base_name = subtype_expr.args[1]
                end
            elseif struct_def.head == :curly
                # Case: struct Name{T}
                base_name = struct_def.args[1]
            end
        end

        if base_name === nothing
            error("Unsupported struct definition format")
        end

        # Create the show method for the struct
        show_def = create_show_method(base_name)

        # Combine the structure definition and the show method
        return quote
            $(esc(:($Base.@__doc__ $expr)))
            $show_def
        end
    else
        # Handle type expression (for NamedTuple)
        base_type = expr
        show_def = create_show_method(base_type)

        return show_def
    end
end

# Helper function to create the show method. The compact display, `show(io, obj)`, is defined in show.jl.
function create_show_method(type_expr)
    quote
        function Base.show(io::IO, ::MIME"text/plain", obj::T) where {T <: $(esc(type_expr))}
            print(io, "  $(typeof(obj))")

            for field in fieldnames(typeof(obj))
                value = getfield(obj, field)
                value_type = typeof(value)

                if value_type <: Number || value_type <: Symbol
                    print(io, "\n", "  "^(2) * "$field: $value_type $value")
                elseif value_type <: AbstractString
                    # Display strings with quotes
                    print(io, "\n", "  "^(2) * "$field: $value_type \"$value\"")
                elseif value_type <: NamedTuple
                    # Display NamedTuple with its fields
                    nt_fields = keys(value)
                    n_fields = length(nt_fields)

                    if n_fields == 0
                        print(io, "\n", "  "^(2) * "$field: NamedTuple ()")
                    elseif n_fields <= 4
                        # Display all fields
                        print(io, "\n", "  "^(2) * "$field: NamedTuple")
                        for (k, v) in pairs(value)
                            v_str = if v isa AbstractString
                                "\"$v\""
                            else
                                "$v"
                            end
                            print(io, "\n", "  "^(3) * "$k: $(typeof(v)) $v_str")
                        end
                    else
                        # Display first 4 fields and truncate
                        print(io, "\n", "  "^(2) * "$field: NamedTuple")
                        for (i, (k, v)) in enumerate(pairs(value))
                            if i <= 4
                                v_str = if v isa AbstractString
                                    "\"$v\""
                                else
                                    "$v"
                                end
                                print(io, "\n", "  "^(3) * "$k: $(typeof(v)) $v_str")
                            else
                                print(io, "\n", "  "^(3) * "... ($(n_fields - 4) more fields)")
                                break
                            end
                        end
                    end
                elseif value_type <: AbstractArray
                    val_str = "..."
                    if !isempty(value) && (eltype(value) <: Number || eltype(value) <: AbstractString || eltype(value) <: Symbol)
                        if length(value) <= 10
                            val_str = "$value"
                        else
                            val_str = string(value[1:5]) * "..."
                        end
                    end
                    print(io, "\n", "  "^(2) * "$field: $(summary(value)) $val_str")
                elseif isstructtype(value_type)
                    # For structures, display only the type, not the value
                    print(io, "\n", "  "^(2) * "$field: $value_type")
                else
                    print(io, "\n", "  "^(2) * "$field: $value_type $value")
                end
            end
        end
    end
end