#!/bin/bash
set -euo pipefail

phase=$1
variant=${VARIANT:?}
version=${VERSION-}
case "$variant" in
	cm4)
		flags='cm4 -cm5 -cm5-16k'
		platforms=(cm4)
		images=(boot/kernel8.img)
		;;
	cm5)
		flags='-cm4 cm5 cm5-16k'
		platforms=(cm5 cm5-16k)
		images=(boot/kernel_2712.img boot/kernel_2712_16k.img)
		;;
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

case "$phase" in
	version)
		printf '%s\n' "$version"
		exit
		;;
	prepare)
		emerge --oneshot --onlydeps --onlydeps-with-rdeps=n --with-bdeps=y "=sys-kernel/$package::uconsole"
		ebuild "$PWD/$package.ebuild" clean configure
		exit
		;;
	build)
		ebuild "$PWD/$package.ebuild" install
		exit
		;;
	pack-kernel|pack-devel|verify) ;;
	*) exit 2 ;;
esac

build=$PORTAGE_TMPDIR/portage/sys-kernel/$package
stage=$build/image
releases=()
modules=()
sources=()
for platform in "${platforms[@]}"; do
	release=$(<"$build/work/build-$platform/include/config/kernel.release")
	releases+=("$release")
	modules+=("lib/modules/$release")
	sources+=("usr/src/linux-$release")
done

cd "$stage"
export XZ_OPT=-T2
kernel_archive=/archives/kernel-$variant-$version.tar.xz
devel_archive=/archives/kernel-devel-$variant-$version.tar.xz

case "$phase" in
	pack-kernel)
		for image in "${images[@]}"; do
			test -s "$image"
		done
		for i in "${!modules[@]}"; do
			test -d "${modules[i]}/kernel"
			test "$(readlink "${modules[i]}/build")" = "../../../${sources[i]}"
		done
		devices=(boot/*.dtb)
		test -s "${devices[0]}"
		overlays=(boot/overlays/*.dtbo)
		test -s "${overlays[0]}"
		tar --owner=0 --group=0 -cJf "$kernel_archive" \
			"${images[@]}" "${devices[@]}" boot/overlays "${modules[@]}" usr/lib/modules-load.d/ntsync.conf
		exit
		;;
	pack-devel)
		for source in "${sources[@]}"; do
			test -s "$source/.config"
			test -s "$source/Module.symvers"
		done
		test "$(readlink usr/src/linux)" = "${sources[0]#usr/src/}"
		tar --owner=0 --group=0 -cJf "$devel_archive" "${sources[@]}" usr/src/linux
		exit
		;;
esac

check=$(mktemp -d)
trap 'rm -rf -- "$check"' EXIT
tar -xf "$kernel_archive" -C "$check"
tar -xf "$devel_archive" -C "$check"
test "$check/${sources[0]}" -ef "$check/usr/src/linux"

mkdir "$check/probe"
cat > "$check/probe/Makefile" <<'MAKE'
obj-m := probe.o
MAKE
cat > "$check/probe/probe.c" <<'C'
#include <linux/module.h>

MODULE_LICENSE("GPL");
C
for i in "${!releases[@]}"; do
	tree="$check/${modules[i]}/build"
	test "$tree" -ef "$check/${sources[i]}"
	probe="$check/probe-${platforms[i]}"
	cp -r "$check/probe" "$probe"
	make -C "$tree" ARCH=arm64 M="$probe" modules
	vermagic=$(modinfo -F vermagic "$probe/probe.ko")
	test "${vermagic%% *}" = "${releases[i]}"
done
