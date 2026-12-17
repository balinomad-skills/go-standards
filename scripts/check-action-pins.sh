#!/usr/bin/env bash
set -euo pipefail

# Enforce full release tags for third-party GitHub Actions.
# Fails when a workflow uses a floating major tag, a branch, a
# commit SHA, or any ref that is not a full semantic version tag.
# Run from the repository root:
#
#   bash scripts/check-action-pins.sh

readonly E_CHECK=1
readonly WORKFLOW_DIR=".github/workflows"
readonly FULL_VERSION_PATTERN='^v?[0-9]+\.[0-9]+\.[0-9]+$'
FAILED=0

#######################################
# Record a pin violation and print its message.
# Globals:
#   FAILED
# Arguments:
#   $1  Workflow file path
#   $2  Offending uses value
#   $3  Reason
# Outputs:
#   One failure line to STDERR
#######################################
err() {
  printf 'FAIL: %s: %s (%s)\n' "$1" "$2" "$3" >&2
  FAILED=1
}

#######################################
# Check that a uses value is a full release tag.
# Arguments:
#   $1  Workflow file path
#   $2  uses value, for example actions/checkout@v7.0.1
# Outputs:
#   One failure line to STDERR when the value is not allowed
# Returns:
#   0 when the value is allowed
#   1 when the value is not allowed
#######################################
check_uses_value() {
  local workflow_file="$1"
  local uses="$2"
  local ref

  if [[ "${uses}" != *@* ]]; then
    err "${workflow_file}" "${uses}" "missing @ref"
    return 1
  fi

  ref="${uses##*@}"
  if [[ -z "${ref}" ]]; then
    err "${workflow_file}" "${uses}" "empty ref"
    return 1
  fi

  # The pattern is a constant, so it must stay unquoted for =~
  # shellcheck disable=SC2076
  if [[ ! "${ref}" =~ ${FULL_VERSION_PATTERN} ]]; then
    err "${workflow_file}" "${uses}" "not a full release tag"
    return 1
  fi

  return 0
}

#######################################
# Check every uses line in one workflow file.
# Arguments:
#   $1  Workflow file path
# Outputs:
#   Failure lines to STDERR
#######################################
check_workflow_file() {
  local workflow_file="$1"
  local line rest uses

  # grep exits 1 when the file has no uses lines; that is not an error
  while IFS= read -r line; do
    rest="${line#*:}"
    uses="${rest#*uses: }"
    uses="${uses%%#*}"
    uses="$(printf '%s' "${uses}" | tr -d '[:space:]')"
    [[ -z "${uses}" ]] && continue
    case "${uses}" in
      ./*) continue ;;
    esac
    check_uses_value "${workflow_file}" "${uses}" || true
  done < <(grep -n "uses:" "${workflow_file}" || true)
}

#######################################
# Run the pin check across all workflow files.
# Globals:
#   FAILED
# Exits:
#   1 when any pin is not a full release tag
#######################################
main() {
  local workflow_file

  if [[ ! -d "${WORKFLOW_DIR}" ]]; then
    err "${WORKFLOW_DIR}" "directory" "workflow directory not found"
    exit "${E_CHECK}"
  fi

  while IFS= read -r workflow_file; do
    check_workflow_file "${workflow_file}"
  done < <(
    find "${WORKFLOW_DIR}" -type f \( -name '*.yml' -o -name '*.yaml' \) \
      | sort
  )

  if [[ "${FAILED}" -eq 1 ]]; then
    printf '\nOne or more action pins are not full release tags.\n' >&2
    exit "${E_CHECK}"
  fi

  printf 'All action pins are full release tags.\n'
}

main "$@"
