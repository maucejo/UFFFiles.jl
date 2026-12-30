# Variables of `.env` (ignored by Git), such as the tokens of the marketplaces.
set dotenv-load

# Build the documentation into docs/_site.
build-docs:
    sh docs/build.sh

# Build the documentation, then publish it to GitHub Pages.
# Usage :
#   just publish-docs
#   just publish-docs docs/_site other-branch       # custom source, custom branch
publish-docs source="docs/_site" branch="gh-pages": build-docs
    SOURCE={{source}} BRANCH={{branch}} ./scripts/publish-docs.sh