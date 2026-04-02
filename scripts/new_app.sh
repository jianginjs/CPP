#!/usr/bin/env bash

set -euo pipefail

app_name="${1:-}"
root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target_file="${root_dir}/apps/${app_name}.cpp"

if [[ -z "${app_name}" ]]; then
    echo "Usage: scripts/new_app.sh <app_name>" >&2
    exit 1
fi

if [[ ! "${app_name}" =~ ^[A-Za-z][A-Za-z0-9_]*$ ]]; then
    echo "App name must match ^[A-Za-z][A-Za-z0-9_]*$" >&2
    exit 1
fi

if [[ -e "${target_file}" ]]; then
    echo "${target_file} already exists" >&2
    exit 1
fi

cat > "${target_file}" <<EOF
#include <iostream>

int main() {
    std::cout << "hello from ${app_name}\\n";
    return 0;
}
EOF

echo "Created ${target_file}"
