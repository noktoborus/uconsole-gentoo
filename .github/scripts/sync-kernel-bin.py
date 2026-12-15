"""Generate binary kernel ebuilds and a Manifest from published releases."""

import hashlib
import json
from pathlib import Path
import re
import subprocess
import tempfile


PACKAGE = Path("sys-kernel/uconsole-pi-kernel-bin")
TAG_PREFIX = "uconsole-pi-kernel-"
VERSION = re.compile(r"[0-9]+\.[0-9]+\.[0-9]+(?:_p[0-9]{8})?(?:-r[1-9][0-9]*)?")


def gh(*args):
    return subprocess.check_output(["gh", *args], text=True)


def archive_names(version):
    return [
        f"{kind}-{board}-{version}.tar.xz"
        for board in ("cm4", "cm5")
        for kind in ("kernel", "kernel-devel")
    ]


def manifest_entry(path):
    blake2b = hashlib.blake2b()
    sha512 = hashlib.sha512()
    with path.open("rb") as archive:
        for chunk in iter(lambda: archive.read(1024 * 1024), b""):
            blake2b.update(chunk)
            sha512.update(chunk)
    return (
        f"DIST {path.name} {path.stat().st_size} "
        f"BLAKE2B {blake2b.hexdigest()} SHA512 {sha512.hexdigest()}"
    )


def main():
    ebuilds = sorted(PACKAGE.glob(f"{PACKAGE.name}-*.ebuild"))
    template = ebuilds[-1].read_bytes()
    manifest = PACKAGE / "Manifest"
    entries = dict(
        (line.split()[1], line) for line in manifest.read_text().splitlines() if line
    )
    existing_ebuilds = set(ebuilds)
    new_ebuilds = set()

    pages = json.loads(gh("api", "--paginate", "--slurp", "repos/{owner}/{repo}/releases?per_page=100"))
    with tempfile.TemporaryDirectory() as directory:
        for page in pages:
            for release in page:
                tag = release["tag_name"]
                if release["draft"] or release["prerelease"] or not tag.startswith(TAG_PREFIX):
                    continue
                version = tag.removeprefix(TAG_PREFIX)
                if not VERSION.fullmatch(version):
                    continue
                ebuild = PACKAGE / f"{PACKAGE.name}-{version}.ebuild"
                names = archive_names(version)
                assets = {asset["name"]: asset for asset in release["assets"]}
                missing = set(names) - assets.keys()
                if missing:
                    raise RuntimeError(f"{tag} is missing release assets: {', '.join(sorted(missing))}")
                if ebuild in existing_ebuilds and all(name in entries for name in names):
                    continue

                release_dir = Path(directory) / version
                release_dir.mkdir()
                patterns = [arg for name in names for arg in ("--pattern", name)]
                gh("release", "download", tag, "--dir", str(release_dir), *patterns)
                for name in names:
                    path = release_dir / name
                    if not assets[name]["size"] or path.stat().st_size != assets[name]["size"]:
                        raise RuntimeError(f"{tag}: unexpected archive size for {name}")
                    entries[name] = manifest_entry(path)
                if ebuild not in existing_ebuilds:
                    new_ebuilds.add(ebuild)

    for ebuild in sorted(new_ebuilds):
        ebuild.write_bytes(template)
    manifest.write_text("".join(f"{line}\n" for line in sorted(entries.values())))


if __name__ == "__main__":
    main()
