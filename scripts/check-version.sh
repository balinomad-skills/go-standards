#!/usr/bin/env bash
set -euo pipefail

# Validate that the skill version, the release tag, and the changelog agree.
#
# The script finds the single skill directory at the repository root, so it
# works unchanged in every skill repository.
#
# Usage:
#   bash scripts/check-version.sh
#   bash scripts/check-version.sh --tag v1.2.3
#
# Without --tag, the script checks that metadata.version is valid semver and
# that CHANGELOG.md has a matching top section. With --tag, the tag must also
# match metadata.version.

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
readonly REPO_ROOT
readonly CHANGELOG="${REPO_ROOT}/CHANGELOG.md"
readonly SEMVER_RE='^[0-9]+\.[0-9]+\.[0-9]+$'
readonly E_USAGE=64

SKILL_MD=""
tag=""

#######################################
# Print the command synopsis to STDOUT.
#######################################
usage() {
  printf 'usage: %s [--tag <tag>]\n' "${0##*/}"
  printf '\n'
  printf 'Validate metadata.version, the release tag, and CHANGELOG.md.\n'
  printf '\n'
  printf '  --tag <tag>  require the tag to match metadata.version\n'
}

#######################################
# Print a usage error and exit.
# Arguments:
#   $*  Error message
# Exits:
#   64 on a usage error
#######################################
die_usage() {
  printf 'error: %s\n' "$*" >&2
  usage >&2
  exit "${E_USAGE}"
}

#######################################
# Print a validation error and exit.
# Arguments:
#   $*  Error message
# Exits:
#   1 on a validation failure
#######################################
fail() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

#######################################
# Parse command-line options into the global tag variable.
# Arguments:
#   $@  Command-line arguments
# Exits:
#   64 on an unknown option or a missing value
#######################################
parse_args() {
  while (($#)); do
    case "$1" in
      -h|--help)
        usage
        exit 0
        ;;
      --tag)
        (($# >= 2)) || die_usage 'option --tag requires an argument'
        [[ -n "$2" ]] || die_usage 'option --tag requires a non-empty value'
        tag="$2"
        shift 2
        ;;
      --tag=*)
        tag="${1#*=}"
        [[ -n "${tag}" ]] || die_usage 'option --tag requires a non-empty value'
        shift
        ;;
      --)
        shift
        break
        ;;
      -*)
        die_usage "unknown option: $1"
        ;;
      *)
        die_usage "unexpected argument: $1"
        ;;
    esac
  done

  if (($#)); then
    die_usage "unexpected argument: $1"
  fi
}

#######################################
# Find the single skill directory at the repository root and set SKILL_MD.
# Globals:
#   REPO_ROOT
#   SKILL_MD
# Exits:
#   1 when zero or more than one SKILL.md is found
#######################################
discover_skill_md() {
  local candidate
  local found=""
  local count=0

  for candidate in "${REPO_ROOT}"/*/SKILL.md; do
    [[ -e "${candidate}" ]] || continue
    found="${candidate}"
    count=$((count + 1))
  done

  if ((count == 0)); then
    fail "no */SKILL.md found under ${REPO_ROOT}"
  fi
  if ((count > 1)); then
    fail "multiple */SKILL.md found under ${REPO_ROOT}; expected exactly one"
  fi

  SKILL_MD="${found}"
}

#######################################
# Read metadata.version from SKILL.md.
# Outputs:
#   The bare version to STDOUT, or an empty line when absent
#######################################
read_metadata_version() {
  local version
  version="$(
    awk '
      NR == 1 && $0 == "---" {
        frontmatter = 1
        next
      }
      frontmatter && $0 == "---" {
        exit
      }
      frontmatter && /^metadata:[[:space:]]*$/ {
        metadata = 1
        next
      }
      frontmatter && metadata && /^[^[:space:]]/ {
        metadata = 0
      }
      frontmatter && metadata && /^[[:space:]]+version:[[:space:]]*/ {
        line = $0
        sub(/^[[:space:]]+version:[[:space:]]*/, "", line)
        sub(/[[:space:]]+#.*$/, "", line)
        sub(/^["\047]/, "", line)
        sub(/["\047]$/, "", line)
        print line
        exit
      }
    ' "${SKILL_MD}"
  )"
  printf '%s\n' "${version}"
}

#######################################
# Read the first version heading from CHANGELOG.md.
# Outputs:
#   The version to STDOUT, or an empty line when absent
#######################################
read_changelog_version() {
  local version
  version="$(
    awk '
      /^## \[/ {
        line = $0
        sub(/^## \[/, "", line)
        sub(/\].*$/, "", line)
        print line
        exit
      }
    ' "${CHANGELOG}"
  )"
  printf '%s\n' "${version}"
}

#######################################
# Fail unless a value is a bare semantic version.
# Arguments:
#   $1  Label used in the error message
#   $2  Value to validate
#######################################
validate_semver() {
  local label="$1"
  local value="$2"

  if [[ ! "${value}" =~ ${SEMVER_RE} ]]; then
    fail "${label} is not valid semver: ${value}"
  fi
}

#######################################
# Run the version checks.
#######################################
main() {
  local version
  local changelog_version
  local tag_version

  parse_args "$@"

  [[ -f "${CHANGELOG}" ]] || fail "CHANGELOG.md not found: ${CHANGELOG}"
  discover_skill_md

  version="$(read_metadata_version)"
  [[ -n "${version}" ]] || fail "metadata.version not found in ${SKILL_MD}"
  validate_semver 'metadata.version' "${version}"

  if [[ -n "${tag}" ]]; then
    tag_version="${tag#v}"
    validate_semver 'tag' "${tag_version}"
    if [[ "${tag_version}" != "${version}" ]]; then
      fail "tag ${tag} does not match metadata.version ${version}"
    fi
  fi

  changelog_version="$(read_changelog_version)"
  [[ -n "${changelog_version}" ]] \
    || fail "CHANGELOG.md has no '## [version]' section"
  if [[ "${changelog_version}" != "${version}" ]]; then
    fail "CHANGELOG.md top section is ${changelog_version}, not ${version}"
  fi

  if [[ -n "${tag}" ]]; then
    printf 'OK: tag %s matches metadata.version %s\n' "${tag}" "${version}"
  else
    printf 'OK: metadata.version %s matches CHANGELOG.md\n' "${version}"
  fi
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
  main "$@"
fi
