#!/usr/bin/env bash
# Publish the checked-out version: its tag, the release, then the mint branch.
#
# Users install from the mint branch, so it moves last. The .deb packages stay
# on Omarchy for Ubuntu's release, pinned by packaging/ubuntu/release.sha256.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../.."
REPO="${OMARCHY_RELEASE_SLUG:-ccoussa717/omarchy-mint}"
version="$(<VERSION)"
tag="v$version"

[[ -z $(git status --porcelain --untracked-files=no) ]] || { echo "Uncommitted changes" >&2; exit 1; }
if grep -q "^## $version .*(unreleased)\|^## $version (unreleased)" CHANGELOG.md; then echo "Date the changelog entry first" >&2; exit 1; fi
notes="$(awk -v version="$version" '/^## / { on = ($2 == version); next } on' CHANGELOG.md)"
[[ -n $(tr -d '[:space:]' <<<"$notes") ]] || { echo "CHANGELOG.md has no entry for $version" >&2; exit 1; }

# Refuse before anything is public if users could not install or fast-forward.
read -r _ asset <packaging/ubuntu/release.sha256
packages="${asset#omarchy-ubuntu-debs-}"
packages="${packages%-amd64.tar.gz}"
curl -fsSLI --max-time 30 -o /dev/null "https://github.com/ccoussa717/omarchy-ubuntu/releases/download/$packages/$asset" ||
  { echo "The packages of Omarchy for Ubuntu $packages are not published" >&2; exit 1; }
if [[ -n $(git ls-remote origin refs/heads/mint) ]]; then
  git fetch --quiet origin mint
  git merge-base --is-ancestor FETCH_HEAD HEAD || { echo "HEAD does not contain origin/mint" >&2; exit 1; }
fi

# "0.1.0 Beta" when the changelog says so. Not GitHub's prerelease flag: omarchy update skips those.
label="$(sed -n "s/^## \($version[^(]*[^( ]\) *(.*/\1/p;s/^## \($version\) (.*/\1/p" CHANGELOG.md | head -1)"

git tag "$tag"
git push origin "refs/tags/$tag"
gh release create "$tag" --repo "$REPO" --latest --verify-tag \
  --title "$label (Omarchy $(sed s/^v// packaging/ubuntu/UPSTREAM))" --notes "$notes"
git push origin HEAD:mint
echo "Published https://github.com/$REPO/releases/tag/$tag"
