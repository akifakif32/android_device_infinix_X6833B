#!/bin/bash

PRIVATE_REPO="akifakif32/infinity-x-patches"
PUBLIC_REPO="akifakif32/infinity-x6833b-patches-public"
BRANCH="main"
RET=0

fetch_patch() {
    local repo="$1"
    local file="$2"
    gh api "repos/${repo}/contents/${file}?ref=${BRANCH}" \
        --jq '.content' | base64 -d
}

echo "- Applying compatibility and security patches"

echo "  -> Applying libfs_avb fenrir compatibility patch"
( cd system/fs/fs_mgr && fetch_patch "$PUBLIC_REPO" "libfs_avb-fenrir-compat.patch" | git am >/dev/null 2>&1 ) || {
    RET=1
    ( cd system/fs/fs_mgr && git am --abort >/dev/null 2>&1 )
}

echo "  -> Applying fastbootd bypass patch"
( cd system/core && fetch_patch "$PUBLIC_REPO" "fastbootd-bypass.patch" | git am >/dev/null 2>&1 ) || {
    RET=1
    ( cd system/core && git am --abort >/dev/null 2>&1 )
}

echo "  -> Applying security patch"
( cd system/core && fetch_patch "$PRIVATE_REPO" "third.patch" | git am >/dev/null 2>&1 ) || {
    RET=1
    ( cd system/core && git am --abort >/dev/null 2>&1 )
}

echo "  -> Applying libsnapshot error63 fix patch"
( cd system/fs/fs_mgr && fetch_patch "$PUBLIC_REPO" "libsnapshot-error63-fix.patch" | git am >/dev/null 2>&1 ) || {
    RET=1
    ( cd system/fs/fs_mgr && git am --abort >/dev/null 2>&1 )
}

echo "  -> Applying update_engine debug63 instrumentation patch"
( cd system/update_engine && fetch_patch "$PUBLIC_REPO" "update_engine-debug63-instrumentation.patch" | git am >/dev/null 2>&1 ) || {
    RET=1
    ( cd system/update_engine && git am --abort >/dev/null 2>&1 )
}

if [ $RET -ne 0 ]; then
  echo "ERROR: Patch is not applied! Maybe it's already patched, or you'll have to adapt it to this specific rom source?"
else
  echo "OK: All patched"
fi

PATCH_DIR="vendor/infinity-x-general-patches"

apply_patch() {
    local target_dir=$1
    local patch_file=$2
    local name=$(basename "$patch_file")

    if [ -d "$target_dir" ]; then
        pushd "$target_dir" >/dev/null
        if git apply --reverse --check "$patch_file" >/dev/null 2>&1; then
            echo "${target_dir}: Already applied ($name)"
        elif git apply "$patch_file" >/dev/null 2>&1; then
            echo "${target_dir}: Successfully applied ($name)"
        else
            echo "========================================================================"
            echo " [!] MERGE CONFLICT / PATCH ERROR"
            echo " Target: ${target_dir}"
            echo " Patch Name: ${name}"
            echo " Patch File: ${patch_file}"
            echo " Details of failure:"
            git apply --check "$patch_file"
            echo "========================================================================"
        fi
        popd >/dev/null
    fi
}

apply_patch "frameworks/base" "../../$PATCH_DIR/frameworks/base/0001-SystemUI-Read-the-colored-status-bar-icons-setting-o.patch"
apply_patch "frameworks/base" "../../$PATCH_DIR/frameworks/base/0002-SystemUI-Pick-the-variable-date-format-once-per-layo.patch"
apply_patch "frameworks/base" "../../$PATCH_DIR/frameworks/base/0003-SystemUI-Apply-the-shade-header-insets-again-once-it.patch"
apply_patch "frameworks/base" "../../$PATCH_DIR/frameworks/base/0004-SystemUI-Pause-the-falsing-proximity-sensor-during-a.patch"
apply_patch "frameworks/base" "../../$PATCH_DIR/frameworks/base/0005-SystemUI-Keep-the-scrims-black-in-the-doze-states.patch"
apply_patch "frameworks/base" "../../$PATCH_DIR/frameworks/base/0006-wm-Clear-the-expanded-shade-state-during-an-unlock-t.patch"
apply_patch "frameworks/base" "../../$PATCH_DIR/frameworks/base/0007-DisplayRefreshRateHelper-Read-Infinity-as-the-highes.patch"
apply_patch "frameworks/base" "../../$PATCH_DIR/frameworks/base/0008-DisplayModeDirector-Watch-the-global-battery-saver-r.patch"
apply_patch "hardware/mediatek" "../../$PATCH_DIR/Mediatek/hardware/mediatek/0001-InCallService-Scale-the-call-volume-to-the-gain-leve.patch"
apply_patch "packages/apps/DeviceDiagnostics" "../../../$PATCH_DIR/packages/apps/DeviceDiagnostics/0001-DeviceDiagnostics-Don-t-call-the-storage-lifetime-ba.patch"
apply_patch "packages/apps/Dialer" "../../../$PATCH_DIR/packages/apps/Dialer/0001-InCallUI-Don-t-read-credential-encrypted-preferences.patch"
apply_patch "packages/apps/Launcher3" "../../../$PATCH_DIR/packages/apps/Launcher3/0001-quickstep-Let-Clear-all-work-for-recent-tasks-withou.patch"
apply_patch "packages/apps/Launcher3" "../../../$PATCH_DIR/packages/apps/Launcher3/0002-Launcher3-Read-custom-seek-bar-attributes-from-the-L.patch"
apply_patch "packages/apps/Launcher3" "../../../$PATCH_DIR/packages/apps/Launcher3/0003-quickstep-Keep-the-navbar-burn-in-interval-at-least-.patch"
apply_patch "packages/apps/Launcher3" "../../../$PATCH_DIR/packages/apps/Launcher3/0004-Launcher3-Don-t-restart-when-the-Google-app-toggles-.patch"
apply_patch "packages/modules/Bluetooth" "../../../$PATCH_DIR/packages/modules/Bluetooth/0001-Bluetooth-Don-t-drop-connectAudio-while-a-disconnect.patch"
apply_patch "packages/services/Telecomm" "../../../$PATCH_DIR/packages/services/Telecomm/0001-Telecom-Don-t-disconnect-SCO-when-the-Bluetooth-rout.patch"
