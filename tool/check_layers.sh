#!/usr/bin/env bash
# Enforces the Clean Architecture dependency rule. Run from the project root:
#   bash tool/check_layers.sh
status=0

# domain/ may import only dart: libraries and files inside domain/ (never ../../).
bad=$(grep -rnE "^import " lib/domain | grep -vE "import '(dart:|(\.\./)?(entities|repositories|usecases)/|[a-z_]+\.dart')")
if [ -n "$bad" ]; then echo "domain imports something outside domain:"; echo "$bad"; status=1; fi

# presentation/ must never import data/.
bad=$(grep -rnE "^import .*data/" lib/presentation)
if [ -n "$bad" ]; then echo "presentation imports data/:"; echo "$bad"; status=1; fi

# data/ must not import presentation/.
bad=$(grep -rnE "^import .*presentation/" lib/data)
if [ -n "$bad" ]; then echo "data imports presentation/:"; echo "$bad"; status=1; fi

[ $status -eq 0 ] && echo "Layer check passed."
exit $status
