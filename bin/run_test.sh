#!/bin/sh
set -eu

scratch=$(mktemp -d)
cleanup=$(command -v rm)
trap '"$cleanup" -rf "$scratch"' EXIT
mkdir "$scratch/bin" "$scratch/path"
cp "$(dirname "$0")/run.sh" "$scratch/bin/"
ln -s "$(command -v dirname)" "$scratch/path/dirname"
cat > "$scratch/path/uname" <<'SH'
#!/bin/sh
case "$1" in
  -s) printf '%s\n' Linux ;;
  -m) printf '%s\n' "$TEST_ARCH" ;;
  *) exit 1 ;;
esac
SH
chmod +x "$scratch/path/uname"

for arch in x86_64 aarch64; do
  binary="$scratch/bin/cognix-docker-Linux-$arch"
  cat > "$binary" <<'SH'
#!/bin/sh
printf '%s\n' "${0##*/}" "$@"
SH
  chmod +x "$binary"
done

export PATH="$scratch/path"
export TEST_ARCH
for TEST_ARCH in x86_64 aarch64 arm64; do
  case "$TEST_ARCH" in
    x86_64) expected_arch=x86_64 ;;
    *) expected_arch=aarch64 ;;
  esac
  actual=$("$scratch/bin/run.sh" "one argument" --flag)
  expected=$(printf '%s\n' "cognix-docker-Linux-$expected_arch" "one argument" --flag)
  if [ "$actual" != "$expected" ]; then
    printf 'Unexpected launcher output for %s: %s\n' "$TEST_ARCH" "$actual" >&2
    exit 1
  fi
done

TEST_ARCH=riscv64
status=0
actual=$("$scratch/bin/run.sh" 2>&1) || status=$?
if [ "$status" -ne 1 ] || [ "$actual" != 'Docker has no executable for Linux (riscv64) in this package.' ]; then
  printf 'Unexpected missing executable result (%s): %s\n' "$status" "$actual" >&2
  exit 1
fi
