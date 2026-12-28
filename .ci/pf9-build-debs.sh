#!/bin/bash
# Runs build-aux/build-debs.sh the way TeamCity does, for a CI check.
# Run from the directory that holds the pf9-ovn checkout: pf9-build-debs.sh u22|u24
set -euo pipefail

# TeamCity provides pf9-version from its own checkout; stand in for it here.
ovn_base=$(sed -n 's/^OVN_BASE="\(.*\)"$/\1/p' pf9-ovn/build-aux/build-common.sh)
mkdir -p pf9-version
cat > pf9-version/pf9-version.rc <<EOF
export PF9_VERSION=0.0.0
export PF9_OVN_VERSION=0.0.0-v${ovn_base}
EOF

export TEAMCITY_BUILD_ID=1 SKIP_OVS_CACHE=1 PF9_DEBUG_SYMBOLS=false
bash pf9-ovn/build-aux/build-debs.sh "$1"
