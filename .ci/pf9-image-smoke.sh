#!/bin/bash
# Runs inside the pf9-ovn image: the central daemons must start and ovn-northd
# must process the northbound database.
set -euo pipefail

/usr/share/ovn/scripts/ovn-ctl start_northd
ovn-nbctl --timeout=30 ls-add smoke
ovn-nbctl --timeout=30 --wait=sb sync
ovn-sbctl --timeout=30 list Datapath_Binding | grep -q smoke
command -v ovn-kube-util
