#!/usr/bin/env bash
set -eu -o pipefail

jsonnet=$1; shift
out_dir=$1; shift
dashboards_file=$1; shift
rules_file=$1; shift
mkdir "$out_dir/dashboards"

"$jsonnet" "$@" -m "$out_dir/dashboards" $dashboards_file
"$jsonnet" "$@" -S $rules_file > $out_dir/rules.yaml
