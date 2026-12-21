set -e

OVN_K8s=$(pwd)/pf9-ovn-kubernetes
OVN=$(pwd)/pf9-ovn

# Ref of platform9/pf9-ovn-kubernetes to build. v1.1.0-pf9.1 is upstream v1.1.0
# with the Go toolchain and golang.org/x modules updated for CVEs (PCD-11796).
OVN_K8S_REF=${OVN_K8S_REF:-v1.1.0-pf9.1}
# The builder image (set in TeamCity) ships an older Go. Let the go command fetch
# the toolchain that go.mod names, so the binary's stdlib is the patched one.
# The golang image sets GOTOOLCHAIN=local, so it can't be the default here:
# override with OVN_K8S_GOTOOLCHAIN instead.
export GOTOOLCHAIN=${OVN_K8S_GOTOOLCHAIN:-go1.27.5}

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y \
  git make

cd $OVN_K8s
git config --global --add safe.directory '*'
# The TeamCity VCS root for pf9-ovn-kubernetes fetches only master, so a tag on a
# commit that is not merged there yet is absent from the checkout. Fetch it over
# HTTPS (the repo is public; the build container has no SSH key).
if ! git rev-parse -q --verify "refs/tags/$OVN_K8S_REF" >/dev/null; then
    git fetch --no-tags https://github.com/platform9/pf9-ovn-kubernetes.git \
        "refs/tags/$OVN_K8S_REF:refs/tags/$OVN_K8S_REF"
fi
git checkout "$OVN_K8S_REF"
cd go-controller
go version
make clean
make
cp -r _output/go/bin/* "$OVN/container"
