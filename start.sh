#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
./build.sh
(sleep 1 && open http://localhost:5510) &
python3 -m http.server 5510 -d dist
