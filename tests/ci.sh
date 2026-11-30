#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
lua5.1 tests/profession-search.lua .
lua5.1 tests/search-arrival.lua .
lua5.1 tests/recipe-search.lua .
lua5.1 tests/card-layout.lua .
