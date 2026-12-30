#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail

echo "=========================================================="
echo " Kali NetHunter Rootless + KeX (XFCE4) Installer"
echo " Target: Redmi Note 10S (rosemary, Android 13, arm64-v8a)"
echo "=========================================================="
echo ""

echo "[1/4] Обновление Termux и установка зависимостей..."
pkg update -y
pkg install -y wget curl proot tar xz-utils pulseaudio termux-api nano

echo ""
echo "[2/4] Проверка свободного места в Termux..."
df -h "$HOME"

echo ""
echo "[3/4] Скачивание официального установщика Kali NetHunter Rootless..."
cd "$HOME"
rm -f install-nethunter-termux
wget -O install-nethunter-termux \
  "https://gitlab.com/kalilinux/nethunter/build-scripts/kali-nethunter-rootless/raw/main/install-nethunter-termux"
chmod +x install-nethunter-termux

cat > "$HOME/start-kex.sh" << 'EOF'
#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
pulseaudio --start --exit-idle-time=-1 --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1" 2>/dev/null || true
echo "Запускаю NetHunter KeX (VNC)..."
echo "После установки пароля открой приложение NetHunter KeX и подключись к 127.0.0.1:5901"
exec nethunter kex &
EOF
chmod +x "$HOME/start-kex.sh"

echo ""
echo "[4/4] Запуск официального установщика Kali NetHunter Rootless..."
echo "Советы:"
echo "  - На выбор образа: 1 = full (много места, у тебя 81 ГБ свободно) или 2 = minimal."
echo "  - После установки задай пароль GUI:   nethunter kex passwd"
echo "  - Запуск рабочего стола (GUI):      ~/start-kex.sh  (или nethunter kex &)"
echo "  - Запуск CLI с root-окружением:     nethunter"
echo "  - Остановка GUI:                    nethunter kex stop"
echo ""
./install-nethunter-termux
