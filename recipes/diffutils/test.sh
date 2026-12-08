#!/bin/sh
# diffutils/test.sh — runs on the Solaris 7 VM after pkgadd of SSTdutl.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"
DIFF=${SST_PREFIX}/bin/diff
CMP=${SST_PREFIX}/bin/cmp

[ -x "$DIFF" ] || { echo "FAIL: $DIFF not executable"; exit 1; }
[ -x "$CMP"  ] || { echo "FAIL: $CMP not executable"; exit 1; }
file "$DIFF" | grep -qi sparc \
    || { echo "FAIL: $DIFF is not SPARC ELF: $(file $DIFF)"; exit 1; }

$DIFF --version | head -1

a=/tmp/sst-diff-a.$$
b=/tmp/sst-diff-b.$$
trap 'rm -f "$a" "$b"' EXIT

printf 'first line\nsecond line\nthird line\n' > "$a"
printf 'first line\nsecond CHANGED\nthird line\n' > "$b"

# Expect difference — diff exits 1 when files differ.
if $DIFF "$a" "$b" > /dev/null 2>&1; then
    echo "FAIL: diff did not detect differing files"
    exit 1
fi

# cmp should also detect the difference.
if $CMP -s "$a" "$b"; then
    echo "FAIL: cmp did not detect differing files"
    exit 1
fi

# Identical files — diff exits 0.
cp "$a" "$b"
if ! $DIFF "$a" "$b" > /dev/null 2>&1; then
    echo "FAIL: diff reported identical files as different"
    exit 1
fi
if ! $CMP -s "$a" "$b"; then
    echo "FAIL: cmp reported identical files as different"
    exit 1
fi

echo "PASS: diffutils smoke test"
