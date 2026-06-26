# Shared helpers for the asdf-hypercollider plugin.
# Source from each bin/* script via:
#   . "$(cd "$(dirname "$0")/.." && pwd)/lib/utils.bash"

HC_REPO_OWNER="${HC_REPO_OWNER:-rjungemann}"
HC_REPO_NAME="${HC_REPO_NAME:-hypercollider}"

hypercollider_target() {
  local os arch
  case "$(uname -s)" in
    Linux)  os=linux ;;
    Darwin) os=macos ;;
    *) echo "asdf-hypercollider: unsupported OS: $(uname -s)" >&2; return 1 ;;
  esac
  case "$(uname -m)" in
    x86_64|amd64)  arch=x86_64 ;;
    arm64|aarch64) arch=arm64 ;;
    *) echo "asdf-hypercollider: unsupported arch: $(uname -m)" >&2; return 1 ;;
  esac
  echo "${arch}-${os}"
}

hypercollider_asset_name() {  # version, target
  echo "hypercollider-v${1}-${2}.tar.gz"
}

hypercollider_release_url() {  # version, target
  echo "https://github.com/${HC_REPO_OWNER}/${HC_REPO_NAME}/releases/download/v${1}/$(hypercollider_asset_name "$1" "$2")"
}

hypercollider_curl() {
  # Centralised curl invocation so GITHUB_TOKEN gets attached when present
  # (avoids the 60/hr unauthenticated API rate limit on shared CI runners).
  local auth=()
  if [ -n "${GITHUB_TOKEN:-}" ]; then
    auth=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
  fi
  curl --fail --location --silent --show-error ${auth[@]+"${auth[@]}"} "$@"
}

hypercollider_download() {  # url, dest
  hypercollider_curl -o "$2" "$1"
}

hypercollider_sha256() {  # file
  if command -v sha256sum >/dev/null; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

hypercollider_verify_sha256() {  # file, expected
  local got
  got="$(hypercollider_sha256 "$1")"
  if [ "$got" != "$2" ]; then
    echo "asdf-hypercollider: sha256 mismatch for $1" >&2
    echo "  expected: $2" >&2
    echo "  got:      $got" >&2
    return 1
  fi
}
