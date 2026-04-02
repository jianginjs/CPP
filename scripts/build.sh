#!/usr/bin/env bash

set -euo pipefail

build_type="${1:-Debug}"
target="${2:-}"
root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
build_dir="${root_dir}/build/${build_type}"

if [[ ! -f "${build_dir}/CMakeCache.txt" ]]; then
    "${root_dir}/scripts/configure.sh" "${build_type}"
fi

if [[ -n "${target}" ]]; then
    cmake --build "${build_dir}" --target "${target}"
else
    cmake --build "${build_dir}"
fi
