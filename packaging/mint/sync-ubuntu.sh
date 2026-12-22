#!/usr/bin/env bash
# Bring a new Omarchy for Ubuntu release into the Mint port.
#
#   sync-ubuntu.sh check           Is there a newer release? 0 yes, 3 no
#   sync-ubuntu.sh merge [TAG]     Merge it into the current branch, and report
#
# Omarchy's own releases reach Mint through the Ubuntu port, which adapts them.
# This port only holds what differs on Mint, so its history merges normally.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../.."
URL="${OMARCHY_UBUNTU_URL:-https://github.com/ccoussa717/omarchy-ubuntu}"
base="$(<packaging/mint/UBUNTU_PORT)"

latest_release() {
  local url
  url=$(curl -fsSLI --max-time 20 -o /dev/null -w '%{url_effective}' "$URL/releases/latest")
  [[ $url =~ /tag/(v[0-9]+\.[0-9]+\.[0-9]+)$ ]] || { echo "Unexpected release URL: $url" >&2; return 1; }
  echo "${BASH_REMATCH[1]}"
}

command="${1:-check}"
tag="${2:-$(latest_release)}"
if [[ $tag == "$base" || $(printf '%s\n' "$base" "$tag" | sort -V | tail -1) == "$base" ]]; then
  echo "UP TO DATE: on $base, the latest Omarchy for Ubuntu release"
  exit 3
fi

case "$command" in
  check) echo "NEW RELEASE: $tag (we are on $base) $URL/releases/tag/$tag" ;;

  merge)
    [[ -z $(git status --porcelain --untracked-files=no) ]] || { echo "Commit or stash your changes first" >&2; exit 1; }
    # Not stored as a tag: this repository's own releases use the same numbers.
    git fetch --quiet --no-tags "$URL" "refs/tags/$tag"
    omarchy_before=$(<packaging/ubuntu/UPSTREAM)
    git -c merge.renameLimit=10000 merge --no-ff --no-commit FETCH_HEAD >/dev/null 2>&1 || true
    [[ -f $(git rev-parse --git-path MERGE_HEAD) ]] || { echo "The merge did not start" >&2; exit 1; }

    # Ours alone: the version, its history, and the Ubuntu-only tools we removed.
    git checkout --quiet HEAD -- VERSION CHANGELOG.md README.md
    dropped=""
    while read -r file; do
      git cat-file -e "HEAD:$file" 2>/dev/null && continue
      git rm --quiet -- "$file"
      dropped+="- $file"$'\n'
    done < <(git diff --name-only --diff-filter=U)
    echo "$tag" >packaging/mint/UBUNTU_PORT
    IFS=. read -r major minor patch <VERSION
    # A new Omarchy release is a minor bump, anything else a patch.
    if [[ $(<packaging/ubuntu/UPSTREAM) != "$omarchy_before" ]]; then
      version="$major.$((minor + 1)).0"
    else
      version="$major.$minor.$((patch + 1))"
    fi
    echo "$version" >VERSION
    awk -v entry="## $version (unreleased)\n\nBased on Omarchy $(sed s/^v// packaging/ubuntu/UPSTREAM), from Omarchy for Ubuntu ${tag#v}.\n" \
      '/^## / && !done { print entry; done = 1 } { print }' CHANGELOG.md >CHANGELOG.md.new
    mv CHANGELOG.md.new CHANGELOG.md
    git add VERSION CHANGELOG.md packaging/mint/UBUNTU_PORT

    echo "Merged Omarchy for Ubuntu $base -> $tag as $version, not committed yet."
    echo; echo "Conflicts to resolve:"; git diff --name-only --diff-filter=U | sed 's/^/- /'
    echo; echo "Changed in Ubuntu, removed here (boot.sh is now install/mint/boot.sh):"; printf '%s' "$dropped"
    echo; echo "New text naming Ubuntu, which Mint users may see:"
    git diff --cached -U0 -- bin install shell | grep -E '^\+.*(Omarchy (for )?Ubuntu|omarchy-ubuntu|GDM|GNOME)' | cut -c1-160 | sed 's/^+/    /' || true
    ;;
  *) sed -n '2,5p' "$0"; exit 1 ;;
esac
