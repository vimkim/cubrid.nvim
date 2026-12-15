# cubrid.nvim: run `just` for the menu or `just --choose` to pick a recipe.

archive := "dist/cubrid.nvim.tar.gz"

[private]
default:
    @just --list

# Run the portable headless Neovim suite (the CI suite)
test:
    scripts/test.sh portable

# Run the portable suite plus native parser cases (worker and runtime are discovered)
test-all:
    scripts/test.sh all

# Build the plugin archive and verify it matches the checkout
package:
    mkdir -p dist
    scripts/package.sh {{archive}}
    python3 scripts/verify-package.py {{archive}} > /dev/null

# Regenerate the README how-it-works diagrams with Archify
readme-diagrams:
    scripts/readme-diagrams.sh

# Remove the packaged archive
clean:
    rm -rf dist
