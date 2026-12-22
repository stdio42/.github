#!/usr/bin/env bash
# stdio42 retired automatic Claude PR review (stdio42/.github#17). Guards against
# the shared job losing its owner check, or this repo regaining a review trigger.
#
#   ./tests/test-review-retired.sh
set -euo pipefail
cd "$(dirname "$0")/.."

python3 - <<'PY'
import glob, yaml

review = '.github/workflows/claude-code-review.yml'
job = yaml.safe_load(open(review))['jobs']['claude-review']
# In a called workflow `github` is the caller's context, so this is the caller's owner.
assert job.get('if') == "github.repository_owner != 'stdio42'", f"{review}: owner guard missing: {job.get('if')!r}"

for path in glob.glob('.github/workflows/*.y*ml'):
    for name, j in (yaml.safe_load(open(path)).get('jobs') or {}).items():
        assert 'claude-code-review.yml' not in str(j.get('uses', '')), f"{path}: job {name} calls the retired reviewer"

assert 'jobs' in yaml.safe_load(open('.github/workflows/claude.yml')), 'responder workflow must stay'
print('OK')
PY
