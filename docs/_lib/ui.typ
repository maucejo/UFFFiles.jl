// Components of the documentation (HTML target). Styles: theme/css/ufffiles.css.

// Outside of the HTML target, such as when Calepin collects the headings, only the body is kept.
#let el(tag, class: none, attrs: (:), body) = context {
  if target() == "html" {
    let all = attrs
    if class != none { all.insert("class", class) }
    html.elem(tag, attrs: all, body)
  } else {
    body
  }
}

/// First paragraph of a page.
#let lead(body) = el("p", class: "uf-lead", body)

// Icons: Lucide (ISC license), https://lucide.dev
#let _icons = (
  book: ("M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z", "M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z"),
  file: ("M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z", "M14 2v6h6", "M16 13H8", "M16 17H8"),
  grid: ("M3 3h18v18H3z", "M3 9h18", "M3 15h18", "M9 3v18", "M15 3v18"),
  mesh: ("M12 3 3 9v9l9 3 9-3V9z", "M3 9l9 4 9-4", "M12 13v8"),
  ruler: ("M21.3 15.3a2.4 2.4 0 0 1 0 3.4l-2.6 2.6a2.4 2.4 0 0 1-3.4 0L2.7 8.7a2.41 2.41 0 0 1 0-3.4l2.6-2.6a2.41 2.41 0 0 1 3.4 0z", "M14.5 12.5l2-2", "M11.5 9.5l2-2", "M8.5 6.5l2-2", "M17.5 15.5l2-2"),
  plug: ("M12 22v-5", "M9 8V2", "M15 8V2", "M18 8v5a4 4 0 0 1-4 4h-4a4 4 0 0 1-4-4V8z"),
)

#let _icon(name) = el("svg", class: "uf-icon", attrs: (
  viewBox: "0 0 24 24", fill: "none", stroke: "currentColor", "stroke-width": "1.8",
  "stroke-linecap": "round", "stroke-linejoin": "round", "aria-hidden": "true",
), _icons.at(name).map(d => el("path", attrs: (d: d), none)).join())

/// Card that leads to a page. `tone`: "blue", "red", "green" or "purple".
#let card(title, href: none, icon: none, tone: "blue", body) = el(
  if href == none { "div" } else { "a" },
  class: "uf-card uf-" + tone,
  attrs: if href == none { (:) } else { (href: href) },
  {
    if icon != none { el("span", class: "uf-card-icon", _icon(icon)) }
    el("span", class: "uf-card-title", title)
    el("span", class: "uf-card-body", body)
  },
)

#let cards(columns: 3, ..items) = el("div", class: "uf-cards uf-cols-" + str(columns), items.pos().join())

/// Two columns, such as a source and its result.
#let side-by-side(left, right) = el("div", class: "uf-split", {
  el("div", left)
  el("div", right)
})

#let button(href, primary: false, body) = el(
  "a", class: "uf-button" + if primary { " uf-primary" }, attrs: (href: href), body,
)

/// Datasets as chips: `(number, name, address)`.
#let chips(..items) = el("div", class: "uf-chips", items.pos().map(((number, name, href)) => el(
  "a", class: "uf-chip", attrs: (href: href), { el("b", number); [ ]; name },
)).join())

/// Entry of the API reference. Written by _lib/make_api.jl.
#let api(kind, heading, tone: "blue", body) = el("div", class: "uf-api", {
  el("div", class: "uf-api-head", {
    heading
    el("span", class: "uf-kind uf-" + tone, kind)
  })
  body
})

/// Original specification of a dataset. Written by _lib/make_api.jl.
#let spec(title, body) = el("div", class: "uf-spec", {
  el("div", class: "uf-spec-head", title)
  body
})

/// Fields of a dataset: name, type, description. Written by _lib/make_api.jl.
#let fields(..rows) = context if target() == "html" {
  html.elem("table", attrs: (class: "uf-fields"), {
    html.elem("thead", html.elem("tr", ([Field], [Type], [Description]).map(c => html.elem("th", c)).join()))
    html.elem("tbody", rows.pos().map(row => html.elem("tr", row.map(c => html.elem("td", c)).join([ ]))).join())
  })
}
