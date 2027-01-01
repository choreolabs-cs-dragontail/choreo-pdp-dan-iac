#!/bin/bash
# -------------------------------------------------------------------------------------
#
# Copyright (c) 2026, WSO2 LLC. (http://www.wso2.com). All Rights Reserved.
#
# This software is the property of WSO2 LLC. and its suppliers, if any.
# Dissemination of any information or reproduction of any material contained
# herein in any form is strictly forbidden, unless permitted by WSO2 expressly.
# You may not alter or remove any copyright or other notice from copies of this content.
#
# --------------------------------------------------------------------------------------

# Checks out the Terraform module repositories pinned in a layer's dependencies.yaml
# into <layer>/modules/, as choreo-deployment's terraform-apply.sh does.
# Usage: fetch_modules.sh <layer directory>
# Requires git and yq (v4). Compatible with the bash 3.2 shipped with macOS.

set -e

layer_dir="${1:?Usage: fetch_modules.sh <layer directory>}"
cd "$layer_dir"

if [[ ! -f dependencies.yaml ]]; then
  exit 0
fi

command -v yq >/dev/null 2>&1 || { echo "yq (v4) is required to fetch modules" >&2; exit 1; }

rm -rf modules
count=$(yq e '.versions | length' dependencies.yaml)
for ((i = 0; i < count; i++)); do
  src=$(yq e ".versions[$i].src" dependencies.yaml)
  tag=$(yq e ".versions[$i].tag" dependencies.yaml)
  path=$(yq e ".versions[$i].path" dependencies.yaml)
  if [[ -z "$path" || "$path" == "null" ]]; then
    path=$(basename "$src" .git)
  fi
  echo "Checking out $src@$tag into modules/$path"
  git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$tag" "$src" "modules/$path"
done
