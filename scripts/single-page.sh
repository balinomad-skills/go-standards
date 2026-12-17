#!/usr/bin/env bash
set -euo pipefail

# Combines this repository's skill folder into one flat text document for use
# as a GitHub release asset. The document uses boundaries and an instruction
# header an LLM can parse without file-upload or skill-execution support.
#
# Usage:
#   bash scripts/single-page.sh --output-dir <dir>
#
# Output:
#   <output-dir>/<skill>.txt

if [[ $# -ne 2 || "${1:-}" != "--output-dir" ]]; then
  echo "usage: bash ${0##*/} --output-dir <dir>" >&2
  exit 2
fi

ASSET_ARG="${2%/}"
if [[ "${ASSET_ARG}" == /* ]]; then
  ASSET_DIR="${ASSET_ARG}"
else
  ASSET_DIR="${PWD}/${ASSET_ARG}"
fi
readonly ASSET_DIR

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly REPO_ROOT

SKILL_DIR=""
SKILL_NAME=""

#######################################
# Find the single skill directory at the repository root.
# Globals:
#   REPO_ROOT
#   SKILL_DIR
#   SKILL_NAME
# Exits:
#   1 when zero or more than one SKILL.md is found
#######################################
discover_skill_dir() {
  local candidate
  local found=""
  local count=0

  for candidate in "${REPO_ROOT}"/*/SKILL.md; do
    [[ -e "${candidate}" ]] || continue
    found="${candidate}"
    count=$((count + 1))
  done

  if ((count == 0)); then
    echo "error: no */SKILL.md found under ${REPO_ROOT}" >&2
    exit 1
  fi
  if ((count > 1)); then
    echo "error: multiple */SKILL.md found under ${REPO_ROOT}; expected exactly one" >&2
    exit 1
  fi

  SKILL_DIR="${found%/SKILL.md}"
  SKILL_NAME="${SKILL_DIR##*/}"
}

discover_skill_dir
readonly SKILL_DIR
readonly SKILL_NAME

if ! mkdir -p "${ASSET_DIR}"; then
  echo "error: cannot create output directory (${ASSET_DIR})" >&2
  exit 1
fi
readonly OUT_FILE="${ASSET_DIR}/${SKILL_NAME}.txt"

#######################################
# Append one source file to the single-page output.
# Globals:
#   BOUNDARY, OUT_FILE
# Arguments:
#   $1  Source file path
#   $2  Relative path printed in the boundary
# Outputs:
#   None
#######################################
write_file_block() {
  local file="$1"
  local rel_path="$2"

  echo "--- BEGIN_FILE: ${BOUNDARY} : ${rel_path} ---" >>"${OUT_FILE}"
  cat "${file}" >>"${OUT_FILE}"
  if [[ -n "$(tail -c 1 "${file}")" ]]; then
    echo "" >>"${OUT_FILE}"
  fi
  echo "--- END_FILE: ${BOUNDARY} ---" >>"${OUT_FILE}"
  echo "" >>"${OUT_FILE}"
}

BOUNDARY_SOURCE="$(git -C "${REPO_ROOT}" describe --tags --always 2>/dev/null || true)"
if [[ -z "${BOUNDARY_SOURCE}" ]]; then
  BOUNDARY_SOURCE="$(git -C "${REPO_ROOT}" rev-parse --short HEAD 2>/dev/null || true)"
fi
if [[ -z "${BOUNDARY_SOURCE}" ]]; then
  BOUNDARY_SOURCE="unversioned"
fi
BOUNDARY="BNDRY-${BOUNDARY_SOURCE}"
readonly BOUNDARY

cat <<EOF >"${OUT_FILE}"
[INSTRUCTION]
This document contains a consolidated context for the '${SKILL_NAME}' skill.
The following text contains one or more files, encapsulated by custom
boundaries.

File begin: --- BEGIN_FILE: ${BOUNDARY} : [filepath] ---
File end:   --- END_FILE: ${BOUNDARY} ---

1. Parse these boundaries to reconstruct the file structure in your context.
2. Do not output these boundaries in your responses.
3. Execution priority: scan SKILL.md for any defined starting protocol,
   preflight check, or initialization sequence. If found, execute that
   sequence immediately as your first output.
   If it asks a question, stop and wait for the answer.
[/INSTRUCTION]

EOF

write_file_block "${SKILL_DIR}/SKILL.md" "SKILL.md"

if [[ -d "${SKILL_DIR}/references" ]]; then
  while IFS= read -r file; do
    rel_path="${file#"${SKILL_DIR}"/}"
    write_file_block "${file}" "${rel_path}"
  done < <(find "${SKILL_DIR}/references" -type f -name '*.md' | sort)
fi

echo "Release asset: ${OUT_FILE}"
