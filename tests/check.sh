#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
repo=$PWD
./buck2 mod check
work=$(mktemp -d)
cleanup() {
    if [[ -d "$work/consumer/buck-out" ]]; then
        (cd "$work/consumer" && ./buck2 kill) || true
    fi
    rm -rf "$work"
}
trap cleanup EXIT
copier copy --trust --defaults --vcs-ref v0.7.2 gh:buckmod/buck2-cpp-starter "$work/consumer"
cd "$work/consumer"

if [[ $# == 0 ]]; then
    mkdir -p vendor/fmt
    cp -R "$repo"/{BUCK,MODULE.bzl,.buckconfig,.buckconfig.d} vendor/fmt/
    ./buckmod add buckmod/fmt --path vendor/fmt --yes
else
    ./buckmod add "buckmod/fmt@$1" --yes
fi
./buck2 mod check
mkdir tests
cp "$repo"/tests/*.{c,cc} tests/
cp "$repo/tests/BUCK.in" tests/BUCK

for compiler in clang gcc; do
    ./buck2 test //tests: -c "cxx.compiler=$compiler"
done

sed -i 's/standard = "23"/standard = "20"/' buck/rules.bzl
grep -q 'standard = "20"' buck/rules.bzl
for compiler in clang gcc; do
    ./buck2 test //tests:module-test -c "cxx.compiler=$compiler"
done
