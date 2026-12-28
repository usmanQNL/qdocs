#!/bin/sh
# Build every product folder into _site/<product>/.
set -e
cd "$(dirname "$0")"
rm -rf _site && mkdir _site && cp index.html _site/
for cfg in */mkdocs.yml; do
  p=$(dirname "$cfg")
  pip install -q -r "$p/requirements.txt"
  mkdocs build --strict -f "$cfg" -d "$PWD/_site/$p"
done
