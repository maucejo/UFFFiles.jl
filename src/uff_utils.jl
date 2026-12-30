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
fortran_reals(line) = any(in((UInt8('D'), UInt8('d'))), codeunits(line)) ? replace(line, 'D' => 'E', 'd' => 'e') : line

# Fast reading of the numbers of a line. It only handles the usual lines, where the numbers are separated by spaces and
# not wider than their field, or where they are all in the columns of their field. It gives up otherwise, and the parser of
# the dataset then reads the line with Scanf.
struct Field{T <: Union{Int, AbstractFloat}}
    width::Int
end

const I10 = Field{Int}(10)
const E13 = Field{Float64}(13)
const D25 = Field{Float64}(25)

"""
    read_fields(line, fields) -> Union{Tuple, Nothing}

Reads one number per field, for example `read_fields(line, (I10, E13))`. Returns `nothing` if the line must be read with Scanf.
"""
function read_fields(line, fields::Tuple)
    values = next_fields((), line, 1, next_number, fields...)
    return isnothing(values) ? next_fields((), line, 1, next_column, fields...) : values
end

# Inlined to avoid the allocation of the intermediate tuples
@inline next_fields(values, line, i, next) = values
@inline function next_fields(values, line, i, next::F, field, others...) where F
    number = next(line, i, field)
    isnothing(number) && return nothing
    return next_fields((values..., number[1]), line, number[2], next, others...)
end

"""
    append_fields!(values, line, field, n) -> Bool

Appends to `values` the first `n` numbers of a line, separated by spaces. Returns `false`, without any change, if they cannot be read.
"""
append_fields!(values, line, field, n) = append_numbers!(values, line, field, n, next_number)

"""
    append_columns!(values, line, field, n) -> Bool

Same as `append_fields!`, for the numbers written in the first `n` columns of the format. They may not be separated by a space.
"""
append_columns!(values, line, field, n) = append_numbers!(values, line, field, n, next_column)

function append_numbers!(values, line, field, n, next::F) where F
    count, i = length(values), 1
    for _ in 1:n
        number = next(line, i, field)
        if isnothing(number)
            resize!(values, count)
            return false
        end
        value, i = number
        push!(values, value)
    end
    return true
end

count_numbers(line) = count(i -> codeunit(line, i) != UInt8(' ') && (i == 1 || codeunit(line, i - 1) == UInt8(' ')), 1:ncodeunits(line))

# Reads all the numbers of a line. `parse_field` reads those that `next_number` does not handle.
function append_all_fields!(values::Vector{T}, line, parse_field) where T
    append_fields!(values, line, Field{T}(typemax(Int)), count_numbers(line)) || append!(values, parse_field.(T, split(line)))
    return values
end

# Number that follows the position `i`, and position after it
function next_number(line, i, field::Field{T}) where T
    n = ncodeunits(line)
    while i <= n && codeunit(line, i) == UInt8(' ')
        i += 1
    end
    first = i
    while i <= n && codeunit(line, i) != UInt8(' ')
        i += 1
    end
    0 < i - first <= field.width || return nothing
    value = parse_number(T, line, first, i - 1)
    return isnothing(value) ? nothing : (value, i)
end

# Number written in the column that starts at the position `i`, and position of the next column
function next_column(line, i, field::Field{T}) where T
    first, last = i, min(i + field.width - 1, ncodeunits(line))
    while first <= last && codeunit(line, first) == UInt8(' ')
        first += 1
    end
    while first <= last && codeunit(line, last) == UInt8(' ')
        last -= 1
    end
    first <= last || return nothing
    value = parse_number(T, line, first, last)
    return isnothing(value) ? nothing : (value, i + field.width)
end

function parse_number(::Type{Int}, line, first, last)
    sign = codeunit(line, first)
    signed = sign == UInt8('-') || sign == UInt8('+')
    first + signed <= last < first + 18 || return nothing # No overflow
    value = 0
    for i in first+signed:last
        digit = codeunit(line, i) - UInt8('0') # Unsigned
        digit <= 9 || return nothing
        value = 10value + digit
    end
    return sign == UInt8('-') ? -value : value
end

function parse_number(::Type{T}, line, first, last) where {T <: AbstractFloat}
    for i in first:last
        c = codeunit(line, i)
        UInt8('0') <= c <= UInt8('9') || c in (UInt8('.'), UInt8('-'), UInt8('+'), UInt8('E'), UInt8('e')) || return nothing
    end
    return tryparse(T, SubString(line, first, last))
end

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

# Fields read by `@scanf`, without their number
function checked_fields(record, (count, fields...))
    check_field_count(count, length(fields), record)
    return fields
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