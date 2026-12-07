#!/usr/bin/env bash
# Render OpenSCAD projects to STL.
#
# Usage:
#   scripts/render.sh                 # render every project to projects/<name>/<name>.stl
#   scripts/render.sh bag_clip        # render one project
#   scripts/render.sh --check         # render every project to a temp dir (no files changed)
#
# Each project lives in projects/<name>/ and has a main file named <name>.scad.
# A project made of several parts can also list part names (values of its
# `part` parameter), one per line, in projects/<name>/parts.txt. Each is
# exported too, as projects/<name>/stl/<name>_<part>.stl.
# To join parts into one coloured 3MF, add a line like this to
# projects/<name>/colors.txt (parts must be in parts.txt):
#   <output> <part>:<#RRGGBB> / <part>:<#RRGGBB> <part>:<#RRGGBB> ...
# which writes projects/<name>/stl/<name>_<output>.3mf. "/" separates
# objects; parts listed together form one object with coloured parts.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
check_only=false
projects=()

for arg in "$@"; do
  case "$arg" in
    --check) check_only=true ;;
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    *) projects+=("$arg") ;;
  esac
done

if [ ${#projects[@]} -eq 0 ]; then
  for dir in "$repo_root"/projects/*/; do
    projects+=("$(basename "$dir")")
  done
fi

out_dir=""
if $check_only; then
  out_dir="$(mktemp -d)"
  trap 'rm -rf "$out_dir"' EXIT
fi

failed=0

# render <label> <dest> [openscad args...]: export one STL, report the result.
render() {
  local label="$1" dest="$2"
  shift 2
  # --hardwarnings turns warnings (e.g. unknown variables) into errors.
  if openscad --hardwarnings -o "$dest" "$@" </dev/null 2>"$dest.log"; then
    echo "✓ $label"
  else
    echo "✗ $label" >&2
    cat "$dest.log" >&2
    failed=1
  fi
  rm -f "$dest.log"
}

for name in "${projects[@]}"; do
  src="$repo_root/projects/$name/$name.scad"
  if [ ! -f "$src" ]; then
    echo "✗ $name: missing $src" >&2
    failed=1
    continue
  fi

  if $check_only; then
    dest_dir="$out_dir"
  else
    dest_dir="$repo_root/projects/$name"
  fi
  render "$name" "$dest_dir/$name.stl" "$src"

  parts_file="$repo_root/projects/$name/parts.txt"
  if [ -f "$parts_file" ]; then
    mkdir -p "$dest_dir/stl"
    while read -r part; do
      [ -z "$part" ] && continue
      render "$name ($part)" "$dest_dir/stl/${name}_$part.stl" -D "part=\"$part\"" "$src"
    done <"$parts_file"
  fi

  colors_file="$repo_root/projects/$name/colors.txt"
  if [ -f "$colors_file" ]; then
    while read -r output specs; do
      [ -z "$output" ] && continue
      args=()
      for spec in $specs; do
        if [ "$spec" = "/" ]; then
          args+=("/")  # starts the next object
        else
          args+=("$dest_dir/stl/${name}_${spec%%:*}.stl:${spec#*:}")
        fi
      done
      dest="$dest_dir/stl/${name}_$output.3mf"
      if python3 "$repo_root/scripts/stl_to_3mf.py" "$dest" "${args[@]}" </dev/null; then
        echo "✓ $name ($output.3mf)"
      else
        echo "✗ $name ($output.3mf)" >&2
        failed=1
      fi
    done <"$colors_file"
  fi
done

exit $failed
