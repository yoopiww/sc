#!/bin/bash
# =============================================
# Auto Share Folder Debian 13 ke Windows (Samba)
# Tested on Debian 13 Trixie
# =============================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=== Auto Samba Share Setup - Debian 13 ===${NC}"

# ===================== KONFIGURASI =====================
SHARE_NAME="SharedFolder"           # Nama yang muncul di Windows
SHARE_PATH="/home/shared"           # Lokasi folder yang dishare
SMB_USER="smbuser"                  # Username untuk login dari Windows
# ======================================================

if [ "$(id -u)" -ne 0 ]; then
    echo -e "${RED}Jalankan script ini dengan sudo!${NC}"
    exit 1
fi

echo -e "${YELLOW}Mengupdate sistem...${NC}"
apt update -qq

echo -e "${YELLOW}Menginstall Samba...${NC}"
apt install -y samba smbclient

# Buat folder share
echo -e "${YELLOW}Membuat folder share...${NC}"
mkdir -p "$SHARE_PATH"
chmod -R 777 "$SHARE_PATH"
chown -R nobody:nogroup "$SHARE_PATH"

# Backup konfigurasi
cp /etc/samba/smb.conf /etc/samba/smb.conf.bak.$(date +%F)

# Tambah konfigurasi share
echo -e "${YELLOW}Mengkonfigurasi Samba...${NC}"
cat <<EOF >> /etc/samba/smb.conf

# === Auto Generated Share for Debian 13 ===
[$SHARE_NAME]
   path = $SHARE_PATH
   browseable = yes
   writable = yes
   guest ok = no
   read only = no
   create mask = 0777
   directory mask = 0777
   force user = nobody
   force group = nogroup
EOF

# Buat user Samba
echo -e "${YELLOW}Membuat user Samba: $SMB_USER${NC}"
id "$SMB_USER" &>/dev/null || useradd -M -s /bin/false "$SMB_USER"

echo -e "${YELLOW}Masukkan password untuk user $SMB_USER (ini akan dipakai di Windows):${NC}"
smbpasswd -a "$SMB_USER"
smbpasswd -e "$SMB_USER"

# Restart dan enable service
echo -e "${YELLOW}Merestart Samba...${NC}"
systemctl restart smbd
systemctl enable smbd --now

# Firewall (jika pakai ufw atau nftables)
if command -v ufw >/dev/null; then
    ufw allow samba
    echo -e "${YELLOW}UFW diizinkan untuk Samba${NC}"
fi

echo -e "\n${GREEN}=================================================${NC}"
echo -e "${GREEN}✅ Setup Samba selesai di Debian 13!${NC}"
echo -e "${GREEN}=================================================${NC}"
echo -e "Cara mengakses dari Windows:"
echo -e "   \\\\$(hostname -I | awk '{print $1}')\\$SHARE_NAME"
echo -e "   atau   \\\\$(hostname)\\$SHARE_NAME"
echo -e "\nUsername : ${YELLOW}$SMB_USER${NC}"
echo -e "Password : (password yang baru Anda buat)"
echo -e "\n${GREEN}Script selesai.${NC}"