#!/usr/bin/env bash
set -euo pipefail

# Structural checks for this skill repository. Fails the build if any
# check finds a violation. Run locally before pushing:
#
#   bash scripts/structural-check.sh

if [[ $# -ne 0 ]]; then
  echo "usage: bash ${0##*/}" >&2
  exit 2
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly REPO_ROOT

SKILL_DIR=""
SKILL_MD=""

#######################################
# Find the single skill directory at the repository root.
# Globals:
#   REPO_ROOT
#   SKILL_DIR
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
}

discover_skill_dir
readonly SKILL_DIR
readonly SKILL_MD="${SKILL_DIR}/SKILL.md"
FAILED=0

#######################################
# Record a structural failure and print its message.
# Globals:
#   FAILED
# Arguments:
#   $*  Failure message
# Outputs:
#   One failure line to STDERR
#######################################
err() {
  echo "FAIL: $*" >&2
  FAILED=1
}

#######################################
# Print a passing structural result to STDOUT.
# Arguments:
#   $*  Result message
# Outputs:
#   One result line to STDOUT
#######################################
info() {
  echo "OK: $*"
}

#######################################
# Read one scalar value from the metadata mapping in SKILL.md.
# Arguments:
#   $1  Path to SKILL.md
#   $2  Metadata key without the colon
# Outputs:
#   Scalar value to STDOUT
# Returns:
#   1 when the key is absent
#######################################
read_metadata_scalar() {
  local skill_md="$1"
  local key="$2"

  awk -v key="${key}" '
    NR == 1 && $0 == "---" {
      frontmatter = 1
      next
    }
    frontmatter && $0 == "---" {
      exit 1
    }
    frontmatter && $1 == "metadata:" {
      in_metadata = 1
      next
    }
    frontmatter && in_metadata && /^[^[:space:]#]/ {
      in_metadata = 0
    }
    frontmatter && in_metadata && $1 == key ":" {
      line = $0
      sub(/^[[:space:]]*[^:]+:[[:space:]]*/, "", line)
      sub(/[[:space:]]+#.*$/, "", line)
      sub(/[[:space:]]+$/, "", line)
      print line
      found = 1
      exit
    }
    END {
      exit found ? 0 : 1
    }
  ' "${skill_md}"
}

#######################################
# Test whether a scalar value is wrapped in matching quotes.
# Arguments:
#   $1  Scalar value
# Returns:
#   0 when the value starts and ends with the same quote character
#   1 otherwise
#######################################
is_quoted() {
  local value="$1"
  local quote

  quote="${value:0:1}"
  [[ "${quote}" == "\"" || "${quote}" == "'" ]] || return 1
  [[ "${value#"${value%?}"}" == "${quote}" ]]
}

#######################################
# Check that SKILL.md opens with usable frontmatter.
# Globals:
#   SKILL_MD, FAILED
# Outputs:
#   Failure lines to STDERR or result line to STDOUT
#######################################
check_frontmatter() {
  local first_line
  local frontmatter
  local missing=0

  first_line="$(head -n1 "${SKILL_MD}")"
  if [[ "${first_line}" != "---" ]]; then
    err "SKILL.md does not open with YAML frontmatter (---)"
    return
  fi

  if ! frontmatter="$(
    awk '
      NR == 1 && $0 == "---" {
        in_frontmatter = 1
        next
      }
      in_frontmatter && $0 == "---" {
        closed = 1
        exit
      }
      in_frontmatter {
        print
      }
      END {
        exit closed ? 0 : 1
      }
    ' "${SKILL_MD}"
  )"; then
    err "SKILL.md frontmatter has no closing (---)"
    return
  fi

  if ! grep -q "^name:" <<<"${frontmatter}"; then
    err "SKILL.md frontmatter is missing 'name:'"
    missing=1
  fi
  if ! grep -q "^description:" <<<"${frontmatter}"; then
    err "SKILL.md frontmatter is missing 'description:'"
    missing=1
  fi
  if [[ "${missing}" -eq 0 ]]; then
    info "frontmatter has name and description"
  fi
}

#######################################
# Check the quoting style of metadata scalars in SKILL.md.
# Globals:
#   SKILL_MD, FAILED
# Outputs:
#   Failure lines to STDERR or result line to STDOUT
#######################################
check_metadata_scalars() {
  local version
  local updated
  local failed_before="${FAILED}"

  if version="$(read_metadata_scalar "${SKILL_MD}" version)"; then
    if is_quoted "${version}"; then
      err "metadata.version must be unquoted"
    fi
  fi

  if updated="$(read_metadata_scalar "${SKILL_MD}" updated)"; then
    if ! is_quoted "${updated}"; then
      err "metadata.updated must be quoted"
    fi
  fi

  if [[ "${FAILED}" -eq "${failed_before}" ]]; then
    info "metadata scalars checked"
  fi
}

#######################################
# Check that SKILL.md declares the MIT license at the top level.
# Globals:
#   SKILL_MD, FAILED
# Outputs:
#   Failure line to STDERR or result line to STDOUT
#######################################
check_license() {
  local license

  license="$(
    awk '
      NR == 1 && $0 == "---" {
        frontmatter = 1
        next
      }
      frontmatter && $0 == "---" {
        exit
      }
      frontmatter && /^license:[[:space:]]*/ {
        line = $0
        sub(/^license:[[:space:]]*/, "", line)
        sub(/[[:space:]]+#.*$/, "", line)
        sub(/^["\047]/, "", line)
        sub(/["\047]$/, "", line)
        print line
        exit
      }
    ' "${SKILL_MD}"
  )"

  if [[ -z "${license}" ]]; then
    err "SKILL.md frontmatter is missing top-level 'license: MIT'"
    return
  fi

  if [[ "${license}" != "MIT" ]]; then
    err "SKILL.md frontmatter must declare 'license: MIT', found '${license}'"
    return
  fi

  info "license is MIT"
}

#######################################
# Reject symbolic links inside the skill directory.
# Globals:
#   SKILL_DIR, FAILED
# Outputs:
#   Failure lines to STDERR or result line to STDOUT
#######################################
check_no_symlinks() {
  local failed_before="${FAILED}"
  local link

  while IFS= read -r link; do
    [[ -z "${link}" ]] && continue
    err "symbolic link inside the skill directory: ${link}"
  done < <(find "${SKILL_DIR}" -type l | sed "s|^${SKILL_DIR}/||" | sort)

  if [[ "${FAILED}" -eq "${failed_before}" ]]; then
    info "no symbolic links in the skill directory"
  fi
}

#######################################
# Compare SKILL.md routing references with reference files.
# Globals:
#   SKILL_DIR, SKILL_MD, FAILED
# Outputs:
#   Failure lines to STDERR or result line to STDOUT
#######################################
check_routing_table_matches_disk() {
  local routed_files disk_files
  local failed_before="${FAILED}"
  routed_files="$(
    grep -oE 'references/[a-zA-Z0-9_/-]+\.md' "${SKILL_MD}" | sort -u \
      || [[ $? -eq 1 ]]
  )"

  if [[ -d "${SKILL_DIR}/references" ]]; then
    disk_files="$(
      find "${SKILL_DIR}/references" \
        -type f \
        -name '*.md' \
        | sed "s|^${SKILL_DIR}/||" \
        | sort -u
    )"
  else
    disk_files=""
  fi

  # Every reference file on disk must appear in the routing table.
  while IFS= read -r f; do
    [[ -z "${f}" ]] && continue
    if ! grep -qF "${f}" <<<"${routed_files}"; then
      err "references/*.md file with no routing table row: ${f}"
    fi
  done <<<"${disk_files}"

  # Every routing table reference must resolve to a real file.
  while IFS= read -r f; do
    [[ -z "${f}" ]] && continue
    if [[ ! -f "${SKILL_DIR}/${f}" ]]; then
      err "SKILL.md routing table references a file that does not exist: ${f}"
    fi
  done <<<"${routed_files}"

  if [[ "${FAILED}" -eq "${failed_before}" ]]; then
    info "routing table checked against disk"
  fi
}

#######################################
# Check that reference links inside the skill resolve.
# Globals:
#   SKILL_DIR, FAILED
# Outputs:
#   Failure lines to STDERR or result line to STDOUT
#######################################
check_cross_references_resolve() {
  local all_refs
  local failed_before="${FAILED}"
  all_refs="$(
    grep -rohE 'references/[a-zA-Z0-9_/-]+\.md' \
      "${SKILL_DIR}" \
      --include='*.md' \
      | sort -u \
      || [[ $? -eq 1 ]]
  )"
  while IFS= read -r f; do
    [[ -z "${f}" ]] && continue
    if [[ ! -f "${SKILL_DIR}/${f}" ]]; then
      err "cross-reference points to a file that does not exist: ${f}"
    fi
  done <<<"${all_refs}"
  if [[ "${FAILED}" -eq "${failed_before}" ]]; then
    info "cross-references checked"
  fi
}

#######################################
# Run all structural checks and report the result.
# Globals:
#   FAILED
# Exits:
#   1 when any structural check fails
#######################################
main() {
  check_frontmatter
  check_metadata_scalars
  check_license
  check_no_symlinks
  check_routing_table_matches_disk
  check_cross_references_resolve

  if [[ "${FAILED}" -eq 1 ]]; then
    echo "" >&2
    echo "One or more structural checks failed." >&2
    exit 1
  fi
  echo ""
  echo "All structural checks passed."
}

main "$@"
