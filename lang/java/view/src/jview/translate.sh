#!/bin/sh
# Compatibility wrapper for the original Java view generator script.
set -e
cd "$(dirname "$0")/../.."
exec sh ./translate-cmm.sh "$@"
