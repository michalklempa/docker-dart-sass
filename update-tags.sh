#!/bin/bash
# Look up the latest upstream dart-sass release. When it differs from VERSION: commit, tag and push it.
# Writes changed (and version) to $GITHUB_OUTPUT so the calling workflow can build and push the image;
# a tag pushed with the workflow token does not start other workflows, hence no tag trigger for the build.
set -euo pipefail

VERSION=$(curl -fsS ${GH_TOKEN:+-H "Authorization: Bearer ${GH_TOKEN}"} \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/repos/sass/dart-sass/releases/latest | jq -r ".tag_name" | sed 's/^v//')

if [ -z "$VERSION" ] || [ "$VERSION" = "null" ]; then
  echo "Error: VERSION is empty or null"
  exit 1
fi

OUTPUT="${GITHUB_OUTPUT:-/dev/null}"

if [ "$VERSION" = "$(cat VERSION)" ]; then
  echo "Already at ${VERSION}"
  echo "changed=false" >> "$OUTPUT"
  exit 0
fi

echo "${VERSION}" > VERSION
git config user.name 'Github Actions Michal'
git config user.email 'michal.klempa@gmail.com'
git add VERSION
git commit -m"Upstream version bump to ${VERSION}"
git tag -f "${VERSION}"
git push origin HEAD
git push -f origin "refs/tags/${VERSION}"

echo "changed=true" >> "$OUTPUT"
echo "version=${VERSION}" >> "$OUTPUT"
