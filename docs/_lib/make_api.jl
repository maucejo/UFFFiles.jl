# Writes the parts of the pages that come from the package: docstrings, specifications, version.
#
#   julia --project=.. _lib/make_api.jl      (from docs/)
#
# A page tells what it needs with two comments. The lines between them are replaced:
#
#   // api:begin docs readuff                         docstring of one or several exported names
#   // api:begin spec parse_dataset15 Some title      original specification of a dataset
#   // api:begin version                              version of the package
#   // api:end
#
# The result is static Typst source: building the site does not run Julia.

using UFFFiles
using Markdown
using REPL # Docs.doc needs it

const DOCS = dirname(@__DIR__)

# ------------------------------------------------------------------- Markdown → Typst

"""Escapes a plain string for Typst markup."""
function esc(s::AbstractString)
    s = replace(s, r"([\\#*_$@<>\[\]`~])" => s"\\\1")
    return replace(s, "//" => "\\/\\/") # `//` starts a comment
end

code(s) = occursin('`', s) ? "#raw(" * repr(s) * ")" : "`" * s * "`"

inline(x::AbstractString) = esc(x)
inline(x::Markdown.Code) = code(x.code)
inline(x::Markdown.Bold) = "*" * inline(x.text) * "*"
inline(x::Markdown.Italic) = "_" * inline(x.text) * "_"
inline(x::Markdown.Link) = "#link(" * repr(x.url) * ")[" * inline(x.text) * "]"
inline(x::Markdown.LineBreak) = " \\\n"
inline(v::AbstractVector) = join(inline.(v))
inline(x) = error("make_api.jl: Markdown element not handled: $(typeof(x))")

block(x::Markdown.Paragraph) = inline(x.content) * "\n"
block(x::Markdown.Code) = "```julia\n" * rstrip(x.code) * "\n```\n"
block(x::Markdown.MD) = join(block.(x.content), "\n")
block(x) = error("make_api.jl: Markdown element not handled: $(typeof(x))")

"""Name, type and description of an item written as "`name::Type`: description"."""
function field(item)
    length(item) == 1 && first(item) isa Markdown.Paragraph || return nothing
    content = first(item).content
    first(content) isa Markdown.Code || return nothing
    m = match(r"^(\w+)::(.+)$", first(content).code)
    m === nothing && return nothing
    description = lstrip(inline(content[2:end]), [':', ' '])
    return (; name = m[1], type = m[2], description)
end

function block(x::Markdown.List)
    fields = field.(x.items)
    # Without any description, a plain list is clearer than a table
    if !any(isnothing, fields) && !all(f -> isempty(f.description), fields)
        rows = ["  ([$(code(f.name))], [$(code(f.type))], [$(f.description)]),\n" for f in fields]
        return "#fields(\n" * join(rows) * ")\n"
    end
    marker = x.ordered == -1 ? "- " : "+ "
    items = [marker * replace(join(rstrip.(block.(item)), "\n"), "\n" => "\n  ") for item in x.items]
    return join(items, "\n") * "\n"
end

# ------------------------------------------------------------------------- Generators

entries(md::Markdown.MD) =
    !isempty(md.content) && all(c -> c isa Markdown.MD, md.content) ? reduce(vcat, entries.(md.content)) : [md]

"""Stops if the fields listed in the docstring of a dataset are not those of the structure."""
function check_fields(type, md)
    list = findfirst(b -> b isa Markdown.List, md.content)
    documented = [Symbol(field(item).name) for item in md.content[list].items]
    actual = collect(fieldnames(type))
    documented == actual || error("Docstring of $type: fields to correct: ", symdiff(documented, actual))
end

function docs(names...)
    map(names) do name
        object = getfield(UFFFiles, Symbol(name))
        doc = entries(Docs.doc(Docs.Binding(UFFFiles, Symbol(name))))
        if object isa Type
            check_fields(object, first(doc))
            popfirst!(first(doc).content) # The signature only repeats the name
        end
        kind, tone = object isa Type ? ("Type", "blue") : ("Function", "purple")
        label = replace(name, "!" => "") # Labels cannot contain `!`
        """
        #api("$kind", tone: "$tone", [== `$name` <$label>])[
        $(join(block.(doc), "\n"))
        ]
        """
    end |> join
end

function spec(name, title...)
    docstrings = values(Docs.meta(UFFFiles)[Docs.Binding(UFFFiles, Symbol(name))].docs)
    lines = split(join(only(docstrings).text), '\n')
    # The title of the block replaces the first lines: number and name of the dataset
    start = findfirst(line -> occursin(r"Record\s*1|Binary 58"i, line), lines)
    lines = rstrip.(lines[start:end])
    indent = minimum(length(l) - length(lstrip(l)) for l in lines if !isempty(l))
    text = strip(join((SubString(l, min(indent, length(l)) + 1) for l in lines), '\n'), '\n')
    return "#spec([$(esc(join(title, ' ')))])[\n````text\n$text\n````\n]\n"
end

version() = "#let version = \"$(pkgversion(UFFFiles))\"\n"

const GENERATORS = Dict("docs" => docs, "spec" => spec, "version" => version)

# ------------------------------------------------------------------------------ Pages

for (root, dirs, files) in walkdir(DOCS)
    filter!(d -> !startswith(d, r"[._]"), dirs)
    for file in filter(endswith(".typ"), files)
        path = joinpath(root, file)
        source = read(path, String)
        result = replace(source, r"^// api:begin (.+)\n(?:(?!// api:).*\n)*// api:end$"m => function (match)
            header = first(split(match, '\n'))
            generator, arguments... = split(chopprefix(header, "// api:begin "))
            return header * "\n" * GENERATORS[generator](arguments...) * "// api:end"
        end)
        if result != source
            write(path, result)
            println("Updated ", relpath(path, DOCS))
        end
    end
end
