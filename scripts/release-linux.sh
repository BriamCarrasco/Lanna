#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

skip_checks=false
allow_dirty=false
for arg in "$@"; do
  case "$arg" in
    --skip-checks) skip_checks=true ;;
    --allow-dirty) allow_dirty=true ;;
    *) echo "Opción desconocida: $arg" >&2; exit 2 ;;
  esac
done

step() { printf '\n\033[36m==> %s\033[0m\n' "$1"; }
fail() { printf '\033[31m%s\033[0m\n' "$1" >&2; exit 1; }

version_line="$(grep -E '^version:' pubspec.yaml || true)"
version_pattern='^version:[[:space:]]*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)[[:space:]]*$'
[[ "$version_line" =~ $version_pattern ]] ||
  fail 'pubspec.yaml no tiene una versión con el formato x.y.z+n'
version="${BASH_REMATCH[1]}"
build="${BASH_REMATCH[2]}"

pending="$(git status --porcelain)"
if [[ -n "$pending" && "$allow_dirty" != true ]]; then
  fail "Hay cambios sin commit: el release no correspondería a ningún commit. Usa --allow-dirty solo para builds de prueba.
$pending"
fi

dist="$root/dist/$version"
symbols="$root/build/symbols/$version/linux"
work="$root/build/release-linux"
tools="$root/build/tools"
tarball="lanna-$version-linux-x64.tar.gz"
appimage="lanna-$version-linux-x86_64.AppImage"
symbols_archive="lanna-$version-linux-symbols.tar.gz"
sums="SHA256SUMS-linux.txt"

appimagetool_version='1.9.1'
appimagetool_sha256='ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0'
runtime_version='20251108'
runtime_sha256='2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d'
appimagetool="$tools/appimagetool-$appimagetool_version-x86_64.AppImage"
runtime="$tools/appimage-runtime-$runtime_version-x86_64"

fetch_pinned() {
  local url="$1" target="$2" sha="$3"
  if [[ -f "$target" ]] && echo "$sha  $target" | sha256sum -c --status; then
    return
  fi
  step "Descargando $(basename "$target")"
  mkdir -p "$tools"
  curl -fsSL -o "$target.part" "$url"
  if ! echo "$sha  $target.part" | sha256sum -c --status; then
    rm -f "$target.part"
    fail "La huella de $(basename "$target") no coincide: no se usa"
  fi
  mv "$target.part" "$target"
}

fetch_pinned \
  "https://github.com/AppImage/appimagetool/releases/download/$appimagetool_version/appimagetool-x86_64.AppImage" \
  "$appimagetool" "$appimagetool_sha256"
fetch_pinned \
  "https://github.com/AppImage/type2-runtime/releases/download/$runtime_version/runtime-x86_64" \
  "$runtime" "$runtime_sha256"
chmod +x "$appimagetool"

printf '\033[32mLanna %s (build %s)\033[0m\n' "$version" "$build"
[[ -z "$pending" ]] || printf '\033[33mBuild de prueba con cambios sin commit: no publicar\033[0m\n'

if [[ "$skip_checks" != true ]]; then
  step 'Análisis estático'
  flutter analyze
  step 'Tests'
  flutter test
fi

mkdir -p "$dist"
rm -f "$dist"/lanna-"$version"-linux-* "$dist/$sums"
rm -rf "$symbols" "$work"

step 'Build de Linux'
flutter build linux --release --obfuscate --split-debug-info="$symbols"
bundle="$root/build/linux/x64/release/bundle"

step 'Tarball portable'
mkdir -p "$work/tar/Lanna"
cp -a "$bundle/." "$work/tar/Lanna/"
install -m 644 LICENSE "$work/tar/Lanna/LICENSE"
tar -C "$work/tar" -czf "$dist/$tarball" Lanna

step 'AppImage'
appdir="$work/Lanna.AppDir"
mkdir -p "$appdir/usr/lib/lanna" \
  "$appdir/usr/share/applications" \
  "$appdir/usr/share/icons/hicolor/256x256/apps"
cp -a "$bundle/." "$appdir/usr/lib/lanna/"
install -m 644 LICENSE "$appdir/usr/lib/lanna/LICENSE"
mkdir -p "$appdir/usr/share/licenses"
cp -a linux/packaging/licenses "$appdir/usr/share/licenses/appimage-runtime"
install -m 755 linux/packaging/AppRun "$appdir/AppRun"
install -m 644 linux/packaging/com.lanna.reader.desktop "$appdir/com.lanna.reader.desktop"
install -m 644 linux/packaging/com.lanna.reader.desktop "$appdir/usr/share/applications/"
install -m 644 linux/packaging/com.lanna.reader.png "$appdir/com.lanna.reader.png"
install -m 644 linux/packaging/com.lanna.reader.png "$appdir/usr/share/icons/hicolor/256x256/apps/"
ln -s com.lanna.reader.png "$appdir/.DirIcon"
ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "$appimagetool" --no-appstream \
  --runtime-file "$runtime" "$appdir" "$dist/$appimage"

step 'Símbolos de depuración'
tar -C "$symbols" -czf "$dist/$symbols_archive" .

step 'Checksums'
(cd "$dist" && sha256sum "$tarball" "$appimage" > "$sums")

step 'Listo'
ls -lh "$dist" | grep -E "linux|$sums"
printf '\n\033[32mArchivos en %s\033[0m\n' "$dist"
echo "Publicar: $tarball, $appimage, $sums"
echo "Guardar sin publicar: $symbols_archive"
