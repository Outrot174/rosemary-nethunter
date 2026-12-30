# Kali NetHunter для Xiaomi Redmi Note 10S (`rosemary` / MIUI 14 Android 13)

Проект содержит оба варианта для **`M2101K7BNY` (`rosemary_ru`, `V14.0.4.0.TKLRUXM`, ядро `4.14.186-perf`, 81 ГБ свободно)**.

## Структура
* `rootless/install-nh-rootless.sh` *(копия лежит в `/storage/emulated/0/Download/install-nh-rootless.sh`)* — установка **Kali NetHunter Rootless + KeX (XFCE4 GUI)** в Termux без разблокировки загрузчика.
* `configs/nethunter.fragment` — фрагмент конфига `defconfig` с недостающими опциями, проверенными по реальному `/proc/config.gz` телефона (`MAC80211`, `CFG80211_WEXT`, `SYSVIPC`, `USER_NS`, `IPC_NS`, `BT_RFCOMM`/`HIDP`/`BNEP`, `USB_SERIAL`, `USB_HIDDEV`, `MEDIA_USB_SUPPORT`, драйверы внешних Wi-Fi адаптеров `RTL8187`, `RTL8192CU`, `RTL8XXXU`, `ATH9K_HTC`, `MT7601U`, `RT2800USB`, `88XXAU`).
* `scripts/apply_nh_patches.sh` — безопасное применение патчей из `kali-nethunter-kernel-patches/patches/4.14` (без Qualcomm `qcacld-3.0`, т.к. здесь MediaTek `mt6785`).
* `.github/workflows/build-nethunter-rosemary.yml` — облачная сборка **Image.gz-dtb** (база `dlagia/android_kernel_xiaomi_rosemary@rosemary-13` + `kdrag0n/proton-clang` + `vlxlxlv/AnyKernel3@mt6781`) с жёсткой проверкой `CONFIG_LOCALVERSION="-perf"`, `CONFIG_LOCALVERSION_AUTO=n` и `CONFIG_BUILD_ARM64_APPENDED_DTB_IMAGE=y`.

---

## Часть 1. Kali NetHunter Rootless + GUI (работает СЕЙЧАС, без разблокировки)
Включи Redmi Note 10S, открой на нём **Termux** и выполни:
```bash
termux-setup-storage
bash /storage/emulated/0/Download/install-nh-rootless.sh
```
После установки:
1. Задай пароль графического рабочего стола:
   ```bash
   nethunter kex passwd
   ```
2. Запусти GUI (с поддержкой PulseAudio):
   ```bash
   ~/start-kex.sh
   ```
3. Установи приложение **NetHunter KeX** (из NetHunter Store) и подключись к `127.0.0.1:5901`.
4. Сенсор, камеры (через Termux:API), звук, Wi-Fi и Bluetooth продолжают работать штатно на 100%.

---

## Часть 2. Сборка кастомного ядра NetHunter `4.14.186-perf` (через GitHub Actions)
1. Создай репозиторий на GitHub (например, `rosemary-nethunter`) и залей туда содержимое папки `/storage/emulated/0/Documents/rosemary-nethunter/`.
2. Открой вкладку **Actions** → **Build NetHunter Kernel (rosemary 4.14.186-perf)** → **Run workflow**.
3. После сборки скачай артефакт **`NetHunter-rosemary-4.14.186-perf`** (`AnyKernel3`-zip + итоговый `.config`).
4. **Примечание:** прошивать ядро можно **только после разблокировки загрузчика** (официальный Mi Unlock на ПК) и установки кастомного рекавери (OrangeFox/TWRP) для `rosemary`.
5. **Про Wi-Fi:** встроенный чип MediaTek (`connsys`) закрытый — monitor mode и packet injection работают через **внешний USB Wi-Fi адаптер** по OTG (RTL8812AU, RTL8188EUS, RTL8187, AR9271/ATH9K, MT7601U, RT2800USB).
