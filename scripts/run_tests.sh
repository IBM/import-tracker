#!/usr/bin/env bash

set -e
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$BASE_DIR"

if [ "$PARALLEL" == "1" ]
then
    if [[ "$OSTYPE" =~ "darwin"* ]]
    then
        num_procs=$(sysctl -n hw.physicalcpu)
    else
        num_procs=$(nproc)
    fi
    procs=${NPROCS:-$num_procs}
    echo "Running tests in parallel with [$procs] workers"
    procs_arg="-n $procs"
else
    echo "Running tests in serial"
    procs_arg="--log-cli-level DEBUG4"
fi

FAIL_THRESH=100.0
# NOTE: -W error turns pytest-asyncio's deprecation warning about the
# unset asyncio_default_fixture_loop_scope option into an INTERNALERROR on
# pytest-asyncio >= 1.x. This suite has no async fixtures, so ignore just
# that warning class (listed after -W error so it takes precedence).
python3 -m pytest \
    $procs_arg \
    --cov-config=.coveragerc \
    --cov=import_tracker \
    --cov-report=term \
    --cov-report=html \
    --cov-fail-under=$FAIL_THRESH \
    --asyncio-mode=strict \
    -W error \
    -W ignore::pytest.PytestDeprecationWarning "$@"
