#!/usr/bin/env bash
# Sync the desktop OTA hot-update files of one client-v* release to Cloudflare R2 (bucket agf-ota).
#
# Uploads ONLY:
#   ota/client-v<ver>/agf-bundle-<ver>.zip   Content-Type: application/zip                 Cache-Control: public, max-age=31536000, immutable
#   ota/client-v<ver>/latest.json           Content-Type: application/json; charset=utf-8 Cache-Control: public, max-age=60
# Full installers are never downloaded or uploaded.
#
# Before any upload the bundle SHA-256 must equal latest.json .bundleSha256, the GitHub release
# asset digest, and any checksum file attached to the release. Any mismatch aborts without uploading.
# After upload both objects are read back from the public R2 domain and verified (bytes + headers).
#
# Required env:
#   TAG                     e.g. client-v2.9.131
#   GH_TOKEN                token able to read releases of this public repo (GITHUB_TOKEN is enough)
#   R2_ACCESS_KEY_ID        R2 S3 API access key, scoped to bucket agf-ota, Object Read & Write
#   R2_SECRET_ACCESS_KEY    matching R2 S3 API secret
# Optional env:
#   GITHUB_REPOSITORY       default sunnyxorange/AIGoodFriend-Releases
#   R2_ACCOUNT_ID           default 13175ef72585d9fe03acfc33b89dce49
#   R2_BUCKET               default agf-ota
#   R2_PUBLIC_BASE_URL      default https://ota.aihaopengyou.com
#   DRY_RUN=true            verify only; never upload (credentials not required)
set -euo pipefail

REPO="${GITHUB_REPOSITORY:-sunnyxorange/AIGoodFriend-Releases}"
ACCOUNT_ID="${R2_ACCOUNT_ID:-13175ef72585d9fe03acfc33b89dce49}"
BUCKET="${R2_BUCKET:-agf-ota}"
PUBLIC_BASE="${R2_PUBLIC_BASE_URL:-https://ota.aihaopengyou.com}"
PUBLIC_BASE="${PUBLIC_BASE%/}"
DRY_RUN="${DRY_RUN:-false}"
TAG="$(printf '%s' "${TAG:-}" | tr -d '[:space:]')"

fail() { echo "::error::$*" >&2; exit 1; }
log() { echo "[sync-ota-r2] $*"; }

# ---------- 0. tag ----------
[[ -n "$TAG" ]] || fail "Missing TAG (expected e.g. client-v2.9.131)."
if [[ ! "$TAG" =~ ^client-v[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  fail "Tag '$TAG' is not a desktop client release tag (expected client-v<major>.<minor>.<patch>); refusing to sync."
fi
VER="${TAG#client-v}"
BUNDLE="agf-bundle-${VER}.zip"
MANIFEST="latest.json"
KEY_PREFIX="ota/client-v${VER}"
BUNDLE_CT="application/zip"
BUNDLE_CC="public, max-age=31536000, immutable"
MANIFEST_CT="application/json; charset=utf-8"
MANIFEST_CC="public, max-age=60"

# ---------- 1. credentials (checked first so a missing secret can never look like success) ----------
if [[ "$DRY_RUN" != "true" ]]; then
  missing=()
  [[ -n "${R2_ACCESS_KEY_ID:-}" ]] || missing+=("R2_ACCESS_KEY_ID")
  [[ -n "${R2_SECRET_ACCESS_KEY:-}" ]] || missing+=("R2_SECRET_ACCESS_KEY")
  if (( ${#missing[@]} > 0 )); then
    fail "Missing GitHub Actions secret(s): ${missing[*]}. Configure them in ${REPO} (Settings -> Secrets and variables -> Actions) as an R2 S3 API token limited to bucket '${BUCKET}' with 'Object Read & Write'. Nothing was uploaded."
  fi
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
DL="$WORK/dl"
mkdir -p "$DL"

sha256_of() { sha256sum "$1" | awk '{print tolower($1)}'; }
norm() { printf '%s' "$1" | tr 'A-Z' 'a-z' | tr -d '[:space:]'; }

# ---------- 2. release metadata ----------
REL_JSON="$WORK/release.json"
if ! gh api "repos/${REPO}/releases/tags/${TAG}" > "$REL_JSON" 2>"$WORK/rel.err"; then
  cat "$WORK/rel.err" >&2 || true
  fail "Release ${TAG} not found in ${REPO}."
fi
if [[ "$(jq -r '.draft' "$REL_JSON")" == "true" ]]; then
  log "Release ${TAG} is a draft; skipping (nothing uploaded)."
  exit 0
fi
asset_names="$(jq -r '.assets[].name' "$REL_JSON")"
grep -Fxq "$BUNDLE" <<<"$asset_names" || fail "Release ${TAG} has no asset ${BUNDLE}."
grep -Fxq "$MANIFEST" <<<"$asset_names" || fail "Release ${TAG} has no asset ${MANIFEST}."

gh release download "$TAG" --repo "$REPO" --pattern "$BUNDLE" --pattern "$MANIFEST" --dir "$DL" --clobber
[[ -s "$DL/$BUNDLE" ]] || fail "Downloaded ${BUNDLE} is missing or empty."
[[ -s "$DL/$MANIFEST" ]] || fail "Downloaded ${MANIFEST} is missing or empty."

# ---------- 3. SHA-256 verification (hard gate, before any upload) ----------
jq -e . "$DL/$MANIFEST" >/dev/null 2>&1 || fail "${MANIFEST} of ${TAG} is not valid JSON."
manifest_ver="$(jq -r '.version // empty' "$DL/$MANIFEST")"
[[ "$manifest_ver" == "$VER" ]] || fail "${MANIFEST} version '${manifest_ver}' does not match tag ${TAG}. Nothing uploaded."
expected="$(jq -r '.bundleSha256 // empty' "$DL/$MANIFEST" | tr 'A-F' 'a-f' | tr -d '[:space:]')"
[[ "$expected" =~ ^[a-f0-9]{64}$ ]] || fail "${MANIFEST} of ${TAG} has no valid bundleSha256. Nothing uploaded."
actual="$(sha256_of "$DL/$BUNDLE")"
log "${BUNDLE} sha256=${actual}"
log "${MANIFEST} bundleSha256=${expected}"
[[ "$actual" == "$expected" ]] || fail "SHA-256 mismatch: ${BUNDLE} is ${actual} but ${MANIFEST} bundleSha256 is ${expected}. Nothing uploaded."

gh_digest="$(jq -r --arg n "$BUNDLE" '.assets[] | select(.name == $n) | .digest // empty' "$REL_JSON" | sed 's/^sha256://' | tr 'A-F' 'a-f')"
if [[ -n "$gh_digest" ]]; then
  [[ "$gh_digest" == "$actual" ]] || fail "SHA-256 mismatch: ${BUNDLE} is ${actual} but GitHub release asset digest is ${gh_digest}. Nothing uploaded."
  log "GitHub release asset digest matches."
else
  log "GitHub release asset has no digest field; relying on bundleSha256 and checksum files."
fi

# Optional checksum files attached to the release (SHA256SUMS, checksums.txt, *.sha256 ...)
mapfile -t checksum_assets < <(grep -Ei '(sha256|checksum)' <<<"$asset_names" \
  | grep -Ev '^(agf-bundle-|agf-stage-payload-)' \
  | grep -Eiv '\.(zip|exe|dmg|appimage|deb|tar\.gz|pkg|msi)$' || true)
for cf in "${checksum_assets[@]}"; do
  [[ -n "$cf" ]] || continue
  mkdir -p "$DL/sums"
  gh release download "$TAG" --repo "$REPO" --pattern "$cf" --dir "$DL/sums" --clobber
  line_hash="$(grep -F "$BUNDLE" "$DL/sums/$cf" | grep -Eio '[a-f0-9]{64}' | head -n1 | tr 'A-F' 'a-f' || true)"
  if [[ -z "$line_hash" && "$cf" == *"$BUNDLE"* ]]; then
    line_hash="$(grep -Eio '[a-f0-9]{64}' "$DL/sums/$cf" | head -n1 | tr 'A-F' 'a-f' || true)"
  fi
  if [[ -n "$line_hash" ]]; then
    [[ "$line_hash" == "$actual" ]] || fail "SHA-256 mismatch: ${BUNDLE} is ${actual} but checksum file ${cf} says ${line_hash}. Nothing uploaded."
    log "Checksum file ${cf} matches."
  else
    log "Checksum file ${cf} has no entry for ${BUNDLE}; ignored."
  fi
done
log "SHA-256 verification passed for ${TAG}."

if [[ "$DRY_RUN" == "true" ]]; then
  log "DRY_RUN=true -> verification only, nothing uploaded."
  exit 0
fi

# ---------- 4. upload (S3-compatible API with curl --aws-sigv4; no extra tooling) ----------
S3_BASE="https://${ACCOUNT_ID}.r2.cloudflarestorage.com/${BUCKET}"
bundle_key="${KEY_PREFIX}/${BUNDLE}"
manifest_key="${KEY_PREFIX}/${MANIFEST}"

public_status() {
  curl -sS -o /dev/null -I -w '%{http_code}' "${PUBLIC_BASE}/$1?verify=$(date +%s%N)" || echo 000
}

put_object() { # key file content-type cache-control
  local key="$1" file="$2" ct="$3" cc="$4" code
  code="$(curl -sS -o "$WORK/put.out" -w '%{http_code}' -X PUT \
    --aws-sigv4 "aws:amz:auto:s3" \
    --user "${R2_ACCESS_KEY_ID}:${R2_SECRET_ACCESS_KEY}" \
    -H "Content-Type: ${ct}" \
    -H "Cache-Control: ${cc}" \
    --data-binary "@${file}" \
    "${S3_BASE}/${key}")" || code="000"
  if [[ "$code" != "200" ]]; then
    sed -e 's/<[^>]*>/ /g' "$WORK/put.out" 2>/dev/null | tr -s ' \n' ' ' | head -c 400 >&2 || true
    echo >&2
    fail "Upload of ${key} to R2 bucket ${BUCKET} failed (HTTP ${code}). Check that R2_ACCESS_KEY_ID / R2_SECRET_ACCESS_KEY are valid and scoped to '${BUCKET}' with Object Read & Write."
  fi
  log "Uploaded ${key} (HTTP ${code})."
}

# Bundle is served immutable: if an identical object is already public skip it;
# if a different object exists, refuse to overwrite.
st="$(public_status "$bundle_key")"
if [[ "$st" == "200" ]]; then
  curl -fsSL -o "$WORK/remote-bundle.zip" "${PUBLIC_BASE}/${bundle_key}?verify=$(date +%s%N)" || fail "Could not read back existing ${bundle_key}."
  remote_sha="$(sha256_of "$WORK/remote-bundle.zip")"
  if [[ "$remote_sha" == "$actual" ]]; then
    log "${bundle_key} already present with identical SHA-256; skipping bundle upload."
  else
    fail "${bundle_key} already exists in R2 with a DIFFERENT SHA-256 (${remote_sha} vs ${actual}). The bundle is served immutable; refusing to overwrite. Nothing uploaded."
  fi
elif [[ "$st" == "404" ]]; then
  put_object "$bundle_key" "$DL/$BUNDLE" "$BUNDLE_CT" "$BUNDLE_CC"
else
  fail "Unexpected HTTP ${st} when checking ${PUBLIC_BASE}/${bundle_key}; aborting before upload."
fi

# latest.json is uploaded last (and always, to refresh its metadata) so clients never see a
# manifest before its bundle exists.
st="$(public_status "$manifest_key")"
if [[ "$st" != "200" && "$st" != "404" ]]; then
  fail "Unexpected HTTP ${st} when checking ${PUBLIC_BASE}/${manifest_key}; aborting."
fi
put_object "$manifest_key" "$DL/$MANIFEST" "$MANIFEST_CT" "$MANIFEST_CC"

# ---------- 5. read-back verification from the public domain ----------
header_value() { # headers-file name
  tr -d '\r' < "$1" | awk -v n="$2" 'tolower($0) ~ "^" tolower(n) ":" { sub(/^[^:]*:[ \t]*/, ""); v=$0 } END { print v }'
}

verify_public() { # key local-file expected-content-type expected-cache-control
  local key="$1" local_file="$2" ect="$3" ecc="$4" i ok ct cc lsha rsha
  for i in 1 2 3 4 5 6; do
    ok=1
    if curl -fsSL -D "$WORK/h" -o "$WORK/body" "${PUBLIC_BASE}/${key}?verify=$(date +%s%N)"; then
      ct="$(header_value "$WORK/h" content-type)"
      cc="$(header_value "$WORK/h" cache-control)"
      lsha="$(sha256_of "$local_file")"
      rsha="$(sha256_of "$WORK/body")"
      [[ "$rsha" == "$lsha" ]] || { ok=0; log "read-back ${key}: sha256 ${rsha} != ${lsha}"; }
      [[ "$(norm "$ct")" == "$(norm "$ect")" ]] || { ok=0; log "read-back ${key}: Content-Type '${ct}' != '${ect}'"; }
      [[ "$(norm "$cc")" == "$(norm "$ecc")" ]] || { ok=0; log "read-back ${key}: Cache-Control '${cc}' != '${ecc}'"; }
      if (( ok )); then
        log "Verified ${PUBLIC_BASE}/${key}: sha256=${rsha} Content-Type='${ct}' Cache-Control='${cc}'"
        return 0
      fi
    else
      log "read-back ${key}: GET failed (attempt ${i})"
    fi
    sleep 10
  done
  fail "Read-back verification failed for ${PUBLIC_BASE}/${key}."
}

verify_public "$bundle_key" "$DL/$BUNDLE" "$BUNDLE_CT" "$BUNDLE_CC"
[[ "$(sha256_of "$WORK/body")" == "$expected" ]] || fail "Public ${bundle_key} does not match bundleSha256."
verify_public "$manifest_key" "$DL/$MANIFEST" "$MANIFEST_CT" "$MANIFEST_CC"
log "OTA sync to R2 complete for ${TAG}."
if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  {
    echo "### OTA synced to R2: ${TAG}"
    echo "- ${PUBLIC_BASE}/${bundle_key} (sha256 \`${actual}\`)"
    echo "- ${PUBLIC_BASE}/${manifest_key}"
  } >> "$GITHUB_STEP_SUMMARY"
fi
