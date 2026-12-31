#!/bin/sh
# Starts Resource Viewer with the wgpu-native library that ships in lib/.
here=$(dirname -- "$(readlink -f -- "$0")")
LD_LIBRARY_PATH="$here/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export LD_LIBRARY_PATH
exec "$here/bin/resource-viewer" "$@"
