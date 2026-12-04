#!/bin/sh
# Compatibility wrapper for the original SharpView build script.
set -e
cd "$(dirname "$0")"
exec make "$@"
