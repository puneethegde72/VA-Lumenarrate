#!/bin/bash
# setup.sh clone DIR   copy an existing engine (folder holding py/ venv/ model/), instant on the same disk
# setup.sh download    fetch the engine, about 4.3 GB. Ask the user before running this.
set -euo pipefail
K="$(cd "$(dirname "$0")" && pwd)"; E="${LUMEN_ENGINE:-$HOME/Library/Application Support/Lumenarrate/engine}"; mkdir -p "$E/bin" "$E/model"
case "${1:-}" in
clone) for d in py venv; do [ -e "$E/$d" ] || cp -Rc "$2/$d" "$E/$d"; done; for f in "$2"/model/*; do [ -e "$E/model/$(basename "$f")" ] || cp -c "$f" "$E/model/"; done
  ln -sfn "$E/py/python/bin/python3.12" "$E/venv/bin/python3.12"; sed -i '' "s#^home = .*#home = $E/py/python/bin#" "$E/venv/pyvenv.cfg";;
download)
  if [ ! -x "$E/venv/bin/python" ]; then T="$(mktemp -d)"
    curl -fsSL --retry 5 -o "$T/py.tgz" "$(sed -n 1p "$K/core/voice/python.txt")"; echo "$(sed -n 2p "$K/core/voice/python.txt")  $T/py.tgz" | shasum -a 256 -c -
    mkdir -p "$E/py"; tar -xzf "$T/py.tgz" -C "$E/py"; "$E/py/python/bin/python3.12" -m venv "$E/venv"; fi
  "$E/venv/bin/python" -m pip install --disable-pip-version-check --only-binary=:all: --no-input -q -r "$K/core/voice/requirements.txt"
  R=5bb1f6ee58e50c3b8d408bc82a6d3740c2db6e18
  for f in t3_cfg.safetensors s3gen.safetensors ve.safetensors conds.pt tokenizer.json; do
    if [ -s "$E/model/$f" ] && { [ $f = tokenizer.json ] || (cd "$E" && grep " model/$f" "$K/core/voice/sums.txt" | shasum -a 256 -c --status -); }; then continue; fi
    curl -fsSL --retry 5 --retry-delay 3 -C - -o "$E/model/$f" "https://huggingface.co/ResembleAI/chatterbox/resolve/$R/$f"; done;;
tools) ;;
*) sed -n 2,3p "$0"; exit 1;; esac
if [ -s "$E/model/conds.pt" ]; then (cd "$E" && shasum -a 256 -c "$K/core/voice/sums.txt"); fi
for t in mux check pts stretch transcribe; do swiftc -suppress-warnings -O "$K/core/tools/$t.swift" -o "$E/bin/$t" & done; wait; ls "$E/bin"
echo "engine ready"
