# UFFFiles.jl documentation

Website built with [Calepin](https://vincentarelbundock.github.io/calepin), from Typst pages. Building the pages does not run any Julia code.

| Path | Content |
|---|---|
| `calepin.toml` | Site configuration: navigation, sidebar, search, theme |
| `index.typ` | Home page |
| `overview/`, `usage/`, `datasets/` | Pages |
| `theme/` | Colors and layout, on top of the `calepin` theme |
| `theme/js/search.js` | Search dialog, with the behavior of VitePress, on the Pagefind index |
| `theme/js/toc-popup.js` | On narrow screens, floating button on the right: contents of the page, or menu of the site when the page has no headings |
| `theme/js/julia-calls.js` | Color of the function calls in Julia code |
| `_lib/ui.typ` | Components of the pages: cards, chips, API entries, specifications |
| `_lib/make_api.jl` | Copies the docstrings, the specifications and the version of the package into the pages |
| `assets/` | Logo, icon, fonts |

## Build

Requires Julia, [Calepin](https://vincentarelbundock.github.io/calepin) (tested with 0.0.67) and Typst 0.15 or later.

```sh
cd docs
./build.sh            # updates the API reference and builds the site in _site/
./build.sh --serve    # live preview
```

`calepin health` checks the links. From the root of the repository, `just publish-docs` publishes `docs/_site`.

## API reference

The parts of the pages between `// api:begin` and `// api:end` come from the docstrings: change the docstring, not the page. `_lib/make_api.jl` describes the available blocks. It stops if the fields listed in the docstring of a dataset are not those of its structure.
