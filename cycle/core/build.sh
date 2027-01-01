#!/bin/sh
# Tests the Blood core, compiles it to WebAssembly and embeds it in ../index.html.
set -eu
cd "$(dirname "$0")"
blood test
BLOOD_CPU=-mno-simd128 blood build cyclelog --target wasm32-unknown-unknown --emit cdylib --opt s -o cyclelog.wasm
python3 - <<'PY'
import base64, re
page = open('../index.html', encoding='utf-8').read()
wasm = base64.b64encode(open('cyclelog.wasm', 'rb').read()).decode()
page, n = re.subn(r'const CORE_WASM = "[^"]*";', f'const CORE_WASM = "{wasm}";', page)
assert n == 1, 'CORE_WASM line not found'
open('../index.html', 'w', encoding='utf-8').write(page)
PY
echo "embedded $(wc -c < cyclelog.wasm) bytes"
