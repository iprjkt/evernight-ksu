# EvernightKernel KSU (Android 12-5.10 GKI)

Custom GKI 2.0 (`5.10.269`) kernel for **Redmi Note 14 4G (`tanzanite`)** with **ReSukiSU**, **SUSFS v2.3.0**, and permanent **ADIOS v3.2.0 stall / `exfat` suspend deadlock fixes**.

## Highlights

- **Base**: Linux `5.10.269` GKI 2.0 (`LTO_CLANG_THIN`, `CFI_CLANG`, `SHADOW_CALL_STACK`, KMI-compatible)
- **Root & Hiding**:
  - **ReSukiSU** (`4.2.0-rc2-6-g6ace7210`, multi-manager enabled, inline SUSFS hook)
  - **SUSFS `v2.3.0`** (`SUS_PATH`, `SUS_MOUNT`, `SUS_KSTAT`, `SPOOF_UNAME`, `HIDE_KSU_SUSFS_SYMBOLS`, `SPOOF_CMDLINE_OR_BOOTCONFIG`, `OPEN_REDIRECT`, `SUS_MAP`)
- **MicroSD / Suspend Deadlock Fix (`eb263839a`)**:
  - Restores single-queue default I/O scheduler to `mq-deadline` (`mmcblk0`, `sdb`, `sdc`) instead of unpatched `adios`
  - Fixes `adios.c` `ADIOS_STATE_BQ` ordering race, `dispatch_from_pq()` Tier-0 priority inversion, `.requeue_request` / flush `in_flight_rqs` leaks, and `GFP_ATOMIC` fallback in `add_to_dl_tree()`
  - Prevents stalled microSD reads (`__bread_gfp`) that previously deadlocked `exfat_sync_fs` inside `android.system.suspend-service` (`pm_suspend`) and caused black-screen `system_server` Watchdog loops
- **Two Variants**:
  - `tanzanite_ksu_defconfig` — SELinux **Enforcing** (`-EvernightKernel-KSU`)
  - `tanzanite_ksu_permissive_defconfig` — SELinux **Always Permissive** (`-EvernightKernel-KSU-Permissive`)

## Build

```bash
git clone --recursive https://github.com/iprjkt/evernight-ksu.git
cd evernight-ksu

# SELinux Enforcing (default)
./build_ksu.sh enforcing

# SELinux Always Permissive
./build_ksu.sh permissive
```
