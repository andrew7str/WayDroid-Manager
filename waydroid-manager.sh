#!/bin/bash

# Waydroid Manager Script untuk Debian
# Author: Waydroid Installer
# Version: 1.2

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Check if running as root
if [[ $EUID -eq 0 ]]; then
    echo -e "${RED}Jangan jalankan script ini sebagai root! Gunakan sudo jika diperlukan.${NC}"
    exit 1
fi

# Function to display header
show_header() {
    clear
    echo -e "${BLUE}"
    echo "╔══════════════════════════════════════════════════════╗"
    echo "║           WAYDROID MANAGER FOR DEBIAN                ║"
    echo "║                 Version 1.2  By Mr.exe               ║"
    echo "╚══════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Function to check if waydroid is installed
check_waydroid() {
    if command -v waydroid &> /dev/null; then
        return 0
    else
        return 1
    fi
}

# Function to check internet connection
check_internet() {
    echo -e "${YELLOW}[*] Memeriksa koneksi internet...${NC}"
    if ping -c 1 google.com &> /dev/null; then
        echo -e "${GREEN}[✓] Koneksi internet tersedia${NC}"
        return 0
    else
        echo -e "${RED}[✗] Tidak ada koneksi internet!${NC}"
        return 1
    fi
}

# Function 1: Install Waydroid
install_waydroid() {
    show_header
    echo -e "${YELLOW}=== INSTALL WAYDROID ===${NC}\n"
    
    if check_waydroid; then
        echo -e "${YELLOW}[!] Waydroid sudah terinstall!${NC}"
        read -r -p "Lanjutkan instalasi ulang? (y/N): " reinstall
        if [[ ! $reinstall =~ ^[Yy]$ ]]; then
            return
        fi
    fi
    
    if ! check_internet; then
        echo -e "${RED}Instalasi dibatalkan. Periksa koneksi internet Anda.${NC}"
        sleep 2
        return
    fi
    
    echo -e "${YELLOW}[*] Memulai instalasi Waydroid...${NC}"
    
    # Update system
    echo -e "\n${BLUE}[1/7] Update sistem...${NC}"
    sudo apt update && sudo apt upgrade -y
    
    # Install dependencies
    echo -e "\n${BLUE}[2/7] Install dependensi...${NC}"
    sudo apt install -y \
        ca-certificates \
        curl \
        python3 \
        python3-pip \
        python3-venv \
        lxc \
        libgbinder-dev \
        libglibutil-dev \
        wget \
        android-tools-adb
    if sudo apt install -y \
        ca-certificates \
        curl \
        python3 \
        python3-pip \
        python3-venv \
        lxc \
        libgbinder-dev \
        libglibutil-dev \
        wget \
        android-tools-adb > /dev/null 2>&1; then
        echo -e "${GREEN}[✓] Dependensi terinstall${NC}"
    else
        echo -e "${RED}[✗] Gagal install dependensi${NC}"
        exit 1
    fi
    
    # Add Waydroid repository
    echo -e "\n${BLUE}[3/7] Menambah repositori Waydroid...${NC}"
    curl --proto '=https' --tlsv1.2 -Sf https://repo.waydro.id | sudo bash
    
    # Install Waydroid
    echo -e "\n${BLUE}[4/7] Install Waydroid...${NC}"
    sudo apt update
    sudo apt install -y waydroid
    
    if ! check_waydroid; then
        echo -e "${RED}[✗] Gagal install Waydroid${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}[✓] Waydroid berhasil diinstall${NC}"
    sleep 2
    
    # Ask to initialize
    read -r -p "Inisialisasi Waydroid sekarang? (y/N): " init_now
    if [[ $init_now =~ ^[Yy]$ ]]; then
        initialize_waydroid
    fi
    
    echo -e "\n${GREEN}[✓] Instalasi selesai!${NC}"
    read -r -p "Tekan Enter untuk kembali ke menu..."
}

# Function 2: Initialize Waydroid
initialize_waydroid() {
    show_header
    echo -e "${YELLOW}=== INISIALISASI WAYDROID ===${NC}\n"
    
    if ! check_waydroid; then
        echo -e "${RED}[!] Waydroid belum terinstall!${NC}"
        read -r -p "Install Waydroid sekarang? (y/N): " install_now
        if [[ $install_now =~ ^[Yy]$ ]]; then
            install_waydroid
            return
        else
            return
        fi
    fi
    
    echo -e "${YELLOW}Pilih tipe image Android:${NC}"
    echo "1) GAPPS (dengan Google Play Services)"
    echo "2) VANILLA (tanpa Google Apps, lebih ringan)"
    echo "3) Batal"
    
    read -r -p "Pilihan [1-3]: " image_choice
    
    case $image_choice in
        1)
            echo -e "\n${YELLOW}[*] Mendownload image GAPPS...${NC}"
            echo -e "${YELLOW}Ini akan mendownload ±1.5GB data${NC}"
            read -r -p "Lanjutkan? (y/N): " confirm
            if [[ $confirm =~ ^[Yy]$ ]]; then
                sudo waydroid init -s GAPPS -f
            fi
            ;;
        2)
            echo -e "\n${YELLOW}[*] Mendownload image VANILLA...${NC}"
            sudo waydroid init -s VANILLA -f
            ;;
        3)
            return
            ;;
        *)
            echo -e "${RED}Pilihan tidak valid${NC}"
            return
            ;;
    esac
    
    # Start Waydroid service
    echo -e "\n${YELLOW}[*] Menyalakan service Waydroid...${NC}"
    sudo systemctl enable --now waydroid-container
    sleep 3
    
    echo -e "\n${GREEN}[✓] Inisialisasi selesai!${NC}"
    echo -e "${YELLOW}Catatan:${NC}"
    echo "- Jalankan 'waydroid session start' untuk memulai session"
    echo "- Jalankan 'waydroid show-full-ui' untuk menampilkan UI"
    echo -e "\n${GREEN}Waydroid siap digunakan!${NC}"
    read -r -p "Tekan Enter untuk kembali ke menu..."
}

# Function 3: Start Waydroid
start_waydroid() {
    show_header
    echo -e "${YELLOW}=== MULAI WAYDROID ===${NC}\n"
    
    if ! check_waydroid; then
        echo -e "${RED}[!] Waydroid belum terinstall!${NC}"
        return
    fi
    
    echo -e "${YELLOW}[*] Memulai Waydroid container...${NC}"
    sudo systemctl start waydroid-container
    
    echo -e "${YELLOW}[*] Memulai session...${NC}"
    waydroid session start &
    
    echo -e "${YELLOW}[*] Menampilkan UI...${NC}"
    waydroid show-full-ui &
    
    echo -e "\n${GREEN}[✓] Waydroid berhasil dimulai!${NC}"
    echo -e "${YELLOW}Periksa desktop Anda untuk window Waydroid${NC}"
    sleep 3
}

# Function 4: Stop Waydroid
stop_waydroid() {
    show_header
    echo -e "${YELLOW}=== STOP WAYDROID ===${NC}\n"
    
    if ! check_waydroid; then
        echo -e "${RED}[!] Waydroid belum terinstall!${NC}"
        return
    fi
    
    echo -e "${YELLOW}[*] Menghentikan Waydroid...${NC}"
    
    # Kill session
    pkill -f "waydroid session"
    
    # Stop container
    sudo systemctl stop waydroid-container
    
    echo -e "\n${GREEN}[✓] Waydroid dihentikan${NC}"
    sleep 2
}

# Function 5: Install GAPPS (if using VANILLA)
install_gapps() {
    show_header
    echo -e "${YELLOW}=== INSTALL GOOGLE PLAY SERVICES ===${NC}\n"
    
    if ! check_waydroid; then
        echo -e "${RED}[!] Waydroid belum terinstall!${NC}"
        return
    fi
    
    echo -e "${YELLOW}Peringatan:${NC}"
    echo "Fitur ini hanya untuk image VANILLA"
    echo "Apakah Anda yakin ingin install GAPPS?"
    read -r -p "(y/N): " confirm
    
    if [[ ! $confirm =~ ^[Yy]$ ]]; then
        return
    fi
    
    if ! check_internet; then
        echo -e "${RED}Download GAPPS dibatalkan${NC}"
        return
    fi
    
    echo -e "\n${YELLOW}[*] Download GAPPS...${NC}"
    wget -q --show-progress -O /tmp/gapps.zip https://waydro.id/releases/gapps.zip
    
    echo -e "\n${YELLOW}[*] Mengaktifkan mount GAPPS...${NC}"
    waydroid prop set persist.waydroid.mount_gapps true
    
    echo -e "\n${YELLOW}[*] Restart container...${NC}"
    sudo systemctl restart waydroid-container
    
    echo -e "\n${GREEN}[✓] GAPPS berhasil diinstall!${NC}"
    echo -e "${YELLOW}Restart Waydroid untuk menerapkan perubahan${NC}"
    sleep 3
}

# Function 6: Fix Common Issues
fix_issues() {
    show_header
    echo -e "${YELLOW}=== PERBAIKAN MASALAH ===${NC}\n"
    
    if ! check_waydroid; then
        echo -e "${RED}[!] Waydroid belum terinstall!${NC}"
        return
    fi
    
    echo -e "${YELLOW}Pilih masalah yang ingin diperbaiki:${NC}"
    echo "1) Network tidak bekerja"
    echo "2) GPU/Graphic issues"
    echo "3) Container tidak bisa start"
    echo "4) Reset semua pengaturan"
    echo "5) Kembali"
    
    read -r -p "Pilihan [1-5]: " fix_choice
    
    case $fix_choice in
        1)
            echo -e "\n${YELLOW}[*] Memperbaiki network...${NC}"
            sudo systemctl restart waydroid-container
            echo -e "${GREEN}[✓] Network direset${NC}"
            ;;
        2)
            echo -e "\n${YELLOW}[*] Mengatur renderer ke software...${NC}"
            waydroid prop set persist.waydroid.renderer swiftshader
            echo -e "${GREEN}[✓] Renderer diubah ke software${NC}"
            ;;
        3)
            echo -e "\n${YELLOW}[*] Restart container service...${NC}"
            sudo systemctl daemon-reload
            sudo systemctl restart waydroid-container
            echo -e "${GREEN}[✓] Service direstart${NC}"
            ;;
        4)
            echo -e "\n${RED}[!] RESET SEMUA PENGATURAN${NC}"
            read -r -p "Yakin? Semua data akan direset (y/N): " confirm_reset
            if [[ $confirm_reset =~ ^[Yy]$ ]]; then
                sudo waydroid container stop
                sudo rm -rf /var/lib/waydroid
                echo -e "${GREEN}[✓] Pengaturan direset${NC}"
                echo -e "${YELLOW}Jalankan inisialisasi ulang${NC}"
            fi
            ;;
        5)
            return
            ;;
        *)
            echo -e "${RED}Pilihan tidak valid${NC}"
            ;;
    esac
    
    sleep 2
}

# Function 7: System Information
show_info() {
    show_header
    echo -e "${YELLOW}=== INFORMASI SISTEM ===${NC}\n"
    
    # Check Waydroid installation
    if check_waydroid; then
        echo -e "${GREEN}[✓] Waydroid: TERINSTALL${NC}"
        waydroid_version=$(waydroid --version 2>/dev/null || echo "Unknown")
        echo "  Versi: $waydroid_version"
    else
        echo -e "${RED}[✗] Waydroid: BELUM TERINSTALL${NC}"
    fi
    
    # Check container status
    if systemctl is-active --quiet waydroid-container; then
        echo -e "${GREEN}[✓] Container: BERJALAN${NC}"
    else
        echo -e "${RED}[✗] Container: BERHENTI${NC}"
    fi
    
    # System info
    echo -e "\n${YELLOW}Informasi Sistem:${NC}"
    echo "Distro: $(lsb_release -d | cut -f2)"
    echo "Kernel: $(uname -r)"
    
    # GPU info
    echo -e "\n${YELLOW}Informasi GPU:${NC}"
    if command -v glxinfo &> /dev/null; then
        gpu_info=$(glxinfo | grep "OpenGL renderer" | cut -d: -f2 | xargs)
        echo "Renderer: $gpu_info"
    else
        echo "Install 'mesa-utils' untuk info GPU detail"
    fi
    
    echo -e "\n${YELLOW}Direktori Penting:${NC}"
    echo "Data: /var/lib/waydroid"
    echo "Config: /etc/waydroid"
    
    read -r -p "Tekan Enter untuk kembali ke menu..."
}

# Function 8: Uninstall Waydroid
uninstall_waydroid() {
    show_header
    echo -e "${RED}=== UNINSTALL WAYDROID ===${NC}\n"
    
    if ! check_waydroid; then
        echo -e "${YELLOW}[!] Waydroid tidak terinstall${NC}"
        return
    fi
    
    echo -e "${RED}[!] PERINGATAN!${NC}"
    echo "Tindakan ini akan:"
    echo "1. Menghapus Waydroid dan semua dependensinya"
    echo "2. Menghapus semua data Android"
    echo "3. Menghapus repositori Waydroid"
    echo -e "\n${RED}Data tidak dapat dikembalikan!${NC}"
    
    read -r -p "Apakah Anda yakin? (ketik 'YA' untuk konfirmasi): " confirm
    
    if [[ "$confirm" != "YA" ]]; then
        echo -e "${YELLOW}Uninstall dibatalkan${NC}"
        return
    fi
    
    # Stop services
    echo -e "\n${YELLOW}[*] Menghentikan service...${NC}"
    sudo systemctl stop waydroid-container
    sudo systemctl disable waydroid-container
    
    # Uninstall Waydroid
    echo -e "${YELLOW}[*] Menghapus Waydroid...${NC}"
    sudo apt remove --purge -y waydroid
    
    # Remove data and config
    echo -e "${YELLOW}[*] Menghapus data...${NC}"
    sudo rm -rf /var/lib/waydroid
    sudo rm -rf /etc/waydroid
    sudo rm -rf ~/.local/share/waydroid
    sudo rm -rf ~/.waydroid
    
    # Remove repository
    echo -e "${YELLOW}[*] Menghapus repositori...${NC}"
    sudo rm -f /etc/apt/sources.list.d/waydroid.list
    sudo rm -f /usr/share/keyrings/waydroid.gpg
    
    # Clean up dependencies
    echo -e "${YELLOW}[*] Membersihkan dependensi...${NC}"
    sudo apt autoremove -y
    
    echo -e "\n${GREEN}[✓] Waydroid berhasil diuninstall!${NC}"
    read -r -p "Tekan Enter untuk kembali ke menu..."
}

# Function 9: Quick Start (All-in-one)
quick_start() {
    show_header
    echo -e "${YELLOW}=== QUICK START WAYDROID ===${NC}\n"
    
    echo "Fitur ini akan:"
    echo "1. Install Waydroid (jika belum)"
    echo "2. Download image GAPPS"
    echo "3. Start Waydroid service"
    echo "4. Launch Waydroid UI"
    
    read -r -p "Lanjutkan? (y/N): " confirm
    if [[ ! $confirm =~ ^[Yy]$ ]]; then
        return
    fi
    
    # Check and install if needed
    if ! check_waydroid; then
        install_waydroid
    fi
    
    # Initialize if not already
    if [ ! -d "/var/lib/waydroid/images" ]; then
        initialize_waydroid
    fi
    
    # Start Waydroid
    start_waydroid
}

# Function 0: Exit
exit_script() {
    clear
    echo -e "${GREEN}Terima kasih telah menggunakan Waydroid Manager!${NC}"
    echo "Silakan kunjungi https://waydro.id untuk informasi lebih lanjut"
    exit 0
}

# Main menu
while true; do
    show_header
    
    # Show status
    if check_waydroid; then
        echo -e "${GREEN}✓ Waydroid: Terinstall${NC}"
        if systemctl is-active --quiet waydroid-container; then
            echo -e "${GREEN}✓ Container: Berjalan${NC}\n"
        else
            echo -e "${RED}✗ Container: Berhenti${NC}\n"
        fi
    else
        echo -e "${RED}✗ Waydroid: Belum terinstall${NC}\n"
    fi
    
    echo -e "${YELLOW}MENU UTAMA:${NC}"
    echo "1) Install Waydroid"
    echo "2) Inisialisasi/Download Image Android"
    echo "3) Start Waydroid"
    echo "4) Stop Waydroid"
    echo "5) Install Google Play Services"
    echo "6) Perbaikan Masalah"
    echo "7) Informasi Sistem"
    echo "8) Uninstall Waydroid"
    echo "9) Quick Start (All-in-one)"
    echo "0) Keluar"
    echo
    
    read -r -p "Pilih menu [0-9]: " choice
    
    case $choice in
        1) install_waydroid ;;
        2) initialize_waydroid ;;
        3) start_waydroid ;;
        4) stop_waydroid ;;
        5) install_gapps ;;
        6) fix_issues ;;
        7) show_info ;;
        8) uninstall_waydroid ;;
        9) quick_start ;;
        0) exit_script ;;
        *) 
            echo -e "${RED}Pilihan tidak valid!${NC}"
            sleep 1
            ;;
    esac
done
