# shellcheck shell=bash disable=SC2034
# What is particular to VoidLink in an automatic or prepared release.
# Sourced by release_lib.sh.

APP=VoidLink
SHIPPED_CRATE=Cargo.toml
BUILD_WORKFLOW=release.yml
# The AUR packages a release updates. voidlink-git follows main by itself.
AUR_PACKAGES=(voidlink voidlink-bin)
VERSIONED_DOCS=()
# Changes to these alone are no reason for a release. The packages contain the
# README too, but nobody needs an update for it.
UNSHIPPED=(.github .op docs assets demo '*.md' deny.toml packaging/aur/voidlink-git packaging/aur/render.sh)
KEEP_UNRELEASED=no

release_subject() { echo "chore(release): v$1"; }

# The changelog section of an automatic release. FIXES holds one advisory per
# line: id, title, crate, old version, new version. Empty when undoing.
automatic_section() { # VERSION FIXES
  echo "## [$1] - $(date -u +%F)"
  echo
  if [ ! -s "$2" ]; then
    echo "${BAD:?} is withdrawn: this is ${GOOD:?} again."
    return
  fi
  echo "An automatic security release. Nothing to change in how you use VoidLink."
  echo
  echo "### Security"
  echo
  awk -F'\t' '{ printf "- %s moves to %s (%s: %s).\n", $3, $5, $1, $2 }' "$2"
}

# The section of an ordinary release: what Unreleased says, else the updates.
prepared_section() { # VERSION UNRELEASED UPDATES
  echo "## [$1] - $(date -u +%F)"
  echo
  if [ -s "$2" ]; then
    cat "$2"
  else
    echo "A maintenance release. Nothing to change in how you use VoidLink."
    if [ -s "$3" ]; then printf '\n### Changed\n\n- Updated dependencies: %s.\n' "$(cat "$3")"; fi
  fi
}

link_changelog() { # FILE NEW PREVIOUS
  sed -i "s|^\[$3\]: .*|[$2]: https://github.com/CPT-Dawn/VoidLink/compare/v$3...v$2\n&|" "$1"
}

# What makes a release a major one besides a breaking commit: returns 0 for yes
# and 1 for no, and anything else stops the release. BASE is the last release,
# HEAD is main. VoidLink has no such rule.
also_major() { false; } # BASE
