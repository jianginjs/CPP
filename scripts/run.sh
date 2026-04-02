#!/usr/bin/env bash

set -euo pipefail

app_name="${1:-}"
build_type="${2:-Debug}"
root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
binary_path="${root_dir}/build/${build_type}/bin/${app_name}"

if [[ -z "${app_name}" ]]; then
    echo "Usage: scripts/run.sh <app_name> [Debug|Release]" >&2
    exit 1
fi

"${root_dir}/scripts/build.sh" "${build_type}" "${app_name}"

exec "${binary_path}"
