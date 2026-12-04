#!/bin/sh
# Convenience build wrapper, matching the other language views.
set -e
cd "$(dirname "$0")"
exec make "$@"
