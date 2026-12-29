#!/usr/bin/env sh
# Build the UFFFiles.jl documentation into docs/_site.
#
#   ./build.sh            update the API reference and build the site
#   ./build.sh --serve    the same, then preview with live reload
set -e
cd "$(dirname "$0")"

julia --startup-file=no --project=.. -e 'using Pkg; Pkg.instantiate()'
julia --startup-file=no --project=.. _lib/make_api.jl

if [ "$1" = "--serve" ]; then
    calepin watch . _site --serve --open
else
    calepin compile . "$@"
fi
