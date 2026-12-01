#!/bin/sh
set -eu

echo "=== Step 1: Decode stage0 bootstrap from raw binary notation ==="
sh bootstrap/seed.sh auplc-stage0

echo "=== Step 2: Compile AUPL compiler with stage0 -> stage1 ==="
./auplc-stage0 compiler/auplc.aupl auplc-stage1

echo "=== Step 3: Self-compile AUPL compiler with stage1 -> stage2 ==="
./auplc-stage1 compiler/auplc.aupl auplc-stage2

echo "=== Step 4: Verify byte-for-byte reproducibility ==="
cmp auplc-stage0 auplc-stage1
cmp auplc-stage1 auplc-stage2
if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 auplc-stage0 auplc-stage1 auplc-stage2
elif command -v sha256sum >/dev/null 2>&1; then
    sha256sum auplc-stage0 auplc-stage1 auplc-stage2
fi
echo "Reproducible self-compilation verified (stage0 == stage1 == stage2)."

echo "=== Step 5: Compile and execute AUPL language test suite ==="
./auplc-stage2 tests/suite.aupl test-suite-bin
./test-suite-bin

echo "=== Step 6: Test aupl git init command ==="
rm -rf /tmp/aupl_git_init_test
./auplc-stage2 git init /tmp/aupl_git_init_test
grep -q '^\*\.aupl linguist-language=AUPL$' /tmp/aupl_git_init_test/.gitattributes
grep -q '^\*\.aupl linguist-detectable=true$' /tmp/aupl_git_init_test/.gitattributes
git -C /tmp/aupl_git_init_test status --short
rm -rf /tmp/aupl_git_init_test

echo "=== Step 7: Cross-compilation sanity check ==="
./auplc-stage2 compiler/auplc.aupl auplc-cross-arm64 --target arm64-macos
./auplc-stage2 compiler/auplc.aupl auplc-cross-x86_64 --target x86_64-linux
perl -ne 's/#.*//; s/[^01]//g; print pack("B*", $_) if length' bootstrap/stage0-arm64.bits > expected-arm64
perl -ne 's/#.*//; s/[^01]//g; print pack("B*", $_) if length' bootstrap/stage0-x86_64.bits > expected-x86_64
cmp auplc-cross-arm64 expected-arm64
cmp auplc-cross-x86_64 expected-x86_64
echo "Cross-compiled ARM64 Mach-O and x86-64 ELF both match stage0 seeds byte-for-byte."

rm -f auplc-stage0 auplc-stage1 auplc-stage2 test-suite-bin \
      auplc-cross-arm64 auplc-cross-x86_64 expected-arm64 expected-x86_64 \
      /tmp/aupl_io_test.txt
