#!/bin/sh
set -eu
perl -ne 's/[^01]//g; print pack("B*", $_) if length' bootstrap/compiler.aupl > auplc
chmod +x auplc
