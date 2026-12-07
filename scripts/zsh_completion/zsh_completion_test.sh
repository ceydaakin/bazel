#!/usr/bin/env bash
#
# Copyright 2026 The Bazel Authors. All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#    http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# Checks that the very first call of the autoloaded _bazel completion function
# already completes, as zsh only runs the file's body on that call
# (zshmisc(1), "Autoloading Functions").

set -euo pipefail

if ! command -v zsh >/dev/null 2>&1; then
  echo "zsh is not installed, skipping."
  exit 0
fi

completion_file="$1"
fpath_dir="${TEST_TMPDIR:-$(mktemp -d)}/fpath"
mkdir -p "${fpath_dir}"
cp "${completion_file}" "${fpath_dir}/_bazel"

# Stubs stand in for the completion system functions _bazel uses; the stub
# for _arguments records that the completion actually ran. BAZEL=true keeps
# the script from running a real Bazel.
result="$(BAZEL=true FPATH_DIR="${fpath_dir}" zsh -f -c '
  fpath=("$FPATH_DIR" $fpath)
  _cache_invalid() { return 0; }
  _retrieve_cache() { return 1; }
  _store_cache() { :; }
  _arguments() { print -r -- "completed"; }
  words=(bazel "")
  CURRENT=2
  autoload -Uz _bazel
  _bazel
')"

if [[ "${result}" != "completed" ]]; then
  echo "FAIL: first call of the autoloaded _bazel did not complete" \
    "(got: '${result}')" >&2
  exit 1
fi
echo "PASS"
