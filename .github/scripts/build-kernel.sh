#!/bin/bash
set -euo pipefail

variant=$1
version=$2
case "$variant" in
	cm4) flags='cm4 -cm5 -cm5-16k'; image=kernel8.img ;;
	cm5) flags='-cm4 cm5 -cm5-16k'; image=kernel_2712.img ;;
	# The ebuild takes the CM5 device trees from the 4 KiB build.
	cm5-16k) flags='-cm4 cm5 cm5-16k'; image=kernel_2712_16k.img ;;
	*) exit 2 ;;
esac

export PORTAGE_REPOSITORIES='
[DEFAULT]
main-repo = gentoo

[gentoo]
location = /var/db/repos/gentoo

[uconsole]
location = /overlay
'
export FEATURES='-sandbox -usersandbox -ipc-sandbox -network-sandbox -pid-sandbox'
export USE="$flags"
export MAKEOPTS="-j$(nproc)"
export PORTAGE_TMPDIR=/var/tmp

cd /overlay/sys-kernel/uconsole-pi-kernel
if [[ -z "$version" ]]; then
	version=$(python3 - <<'PY'
from pathlib import Path
from portage.versions import best

packages = ["sys-kernel/" + path.stem for path in Path(".").glob("uconsole-pi-kernel-*.ebuild")]
print(best(packages).removeprefix("sys-kernel/uconsole-pi-kernel-"))
PY
	)
fi
[[ "$version" =~ ^[0-9][a-z0-9._-]*$ ]]
package=uconsole-pi-kernel-$version
test -f "$package.ebuild"

emerge --oneshot --onlydeps --onlydeps-with-rdeps=n --with-bdeps=y "=sys-kernel/$package::uconsole"
ebuild "$PWD/$package.ebuild" clean install

build=$PORTAGE_TMPDIR/portage/sys-kernel/$package
stage=$build/image
release=$(<"$build/work/build-$variant/include/config/kernel.release")
modules=lib/modules/$release
source=usr/src/linux-$release

test -s "$stage/boot/$image"
test -s "$stage/$source/.config"
test -s "$stage/$source/Module.symvers"
test -d "$stage/$modules/kernel"
test "$(readlink "$stage/$modules/build")" = "../../../$source"
ln -sfn "linux-$release" "$stage/usr/src/linux"

cd "$stage"
devices=(boot/*.dtb)
test -s "${devices[0]}"
overlays=(boot/overlays/*.dtbo)
test -s "${overlays[0]}"
export XZ_OPT=-T2
kernel_archive=/archives/kernel-$variant-$version.tar.xz
devel_archive=/archives/kernel-devel-$variant-$version.tar.xz
tar --owner=0 --group=0 -cJf "$kernel_archive" \
	"boot/$image" "${devices[@]}" boot/overlays "$modules" usr/lib/modules-load.d/ntsync.conf
tar --owner=0 --group=0 -cJf "$devel_archive" "$source" usr/src/linux

check=$(mktemp -d)
trap 'rm -rf -- "$check"' EXIT
tar -xf "$kernel_archive" -C "$check"
tar -xf "$devel_archive" -C "$check"
test "$check/$modules/build" -ef "$check/usr/src/linux"

mkdir "$check/probe"
cat > "$check/probe/Makefile" <<'MAKE'
obj-m := probe.o
MAKE
cat > "$check/probe/probe.c" <<'C'
#include <linux/module.h>

MODULE_LICENSE("GPL");
C
make -C "$check/usr/src/linux" ARCH=arm64 M="$check/probe" modules
vermagic=$(modinfo -F vermagic "$check/probe/probe.ko")
test "${vermagic%% *}" = "$release"
