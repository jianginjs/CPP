#!/usr/bin/env bash

set -euo pipefail

build_type="${1:-Debug}"
root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
build_dir="${root_dir}/build/${build_type}"
host_profile="${root_dir}/profiles/gcc12"

if [[ ! -x "/usr/bin/gcc-12" || ! -x "/usr/bin/g++-12" ]]; then
    echo "gcc-12/g++-12 not found under /usr/bin" >&2
    exit 1
fi

export CC="/usr/bin/gcc-12"
export CXX="/usr/bin/g++-12"

conan install "${root_dir}" \
    --output-folder="${build_dir}" \
    --build=missing \
    -pr:h="${host_profile}" \
    -pr:b=default \
    -s:h build_type="${build_type}"

toolchain_file="$(find "${build_dir}" -path '*/generators/conan_toolchain.cmake' -print -quit)"

if [[ -z "${toolchain_file}" ]]; then
    echo "conan_toolchain.cmake not found under ${build_dir}" >&2
    exit 1
fi

cmake -S "${root_dir}" -B "${build_dir}" \
    -G Ninja \
    -DCMAKE_BUILD_TYPE="${build_type}" \
    -DCMAKE_TOOLCHAIN_FILE="${toolchain_file}"
