#!/usr/bin/env bash
set -euo pipefail

KERNEL_DIR="${1:?Usage: apply_nh_patches.sh <kernel_dir> <nh_patches_dir>}"
PATCH_DIR="${2:?Usage: apply_nh_patches.sh <kernel_dir> <nh_patches_dir>}"
ENABLE_RTL88XXAU="${ENABLE_RTL88XXAU:-true}"
ENABLE_RTL8188EUS="${ENABLE_RTL8188EUS:-true}"
ENABLE_RTW88="${ENABLE_RTW88:-false}"

P414="$PATCH_DIR/patches/4.14"
cd "$KERNEL_DIR"

apply_one() {
  local name="$1"
  local required="$2"
  local pf="$P414/$name"
  if [ ! -f "$pf" ]; then
    echo "[SKIP] Missing patch: $name"
    return 0
  fi
  echo "=== Checking $name ==="
  if patch -p1 --dry-run --batch --forward < "$pf" >/dev/null 2>&1; then
    patch -p1 --batch --forward < "$pf"
    echo "[APPLIED] $name"
  elif [ "$required" = "yes" ]; then
    echo "[WARN] Required patch $name had conflicts; trying fuzz=3 dry-run..."
    if patch -p1 --fuzz=3 --dry-run --batch --forward < "$pf" >/dev/null 2>&1; then
      patch -p1 --fuzz=3 --batch --forward < "$pf"
      echo "[APPLIED fuzz=3] $name"
    else
      echo "[ERROR] Patch $name failed cleanly; leaving tree uncorrupted."
      patch -p1 --dry-run --batch --forward < "$pf" || true
      exit 1
    fi
  else
    echo "[SKIP] Optional patch $name did not apply cleanly on this 4.14 tree (non-fatal)."
  fi
}

# Core mac80211/cfg80211 Wi-Fi frame injection (skip Qualcomm qcacld-3.0 on MT6785!)
apply_one "add-wifi-injection-4.14.patch" "yes"
apply_one "fix-ath9k-naming-conflict.patch" "no"
apply_one "add-ub500-to-btusb.patch" "no"

if [ "$ENABLE_RTL88XXAU" = "true" ]; then
  apply_one "add-rtl88xxau-5.6.4.2-drivers.patch" "no"
fi
if [ "$ENABLE_RTL8188EUS" = "true" ]; then
  apply_one "add-rtl8188eus-to-rtl8xxxu-drivers-4.14.patch" "no"
fi
if [ "$ENABLE_RTW88" = "true" ]; then
  apply_one "add-rtw88-drivers-4.14.patch" "no"
fi

echo "=== Finished NetHunter 4.14 patch stage ==="
