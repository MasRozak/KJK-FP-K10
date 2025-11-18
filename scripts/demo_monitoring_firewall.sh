#!/bin/bash

# ========================================
# MONITORING FIREWALL LOGS
# ========================================
# Script ini untuk memonitor log firewall secara real-time
# untuk melihat paket yang di-DROP

echo "========================================"
echo "MONITORING FIREWALL - Real-time Logs"
echo "========================================"
echo ""

# Warna untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Script ini akan menampilkan log firewall secara real-time${NC}"
echo -e "${YELLOW}Log akan menunjukkan paket yang di-DROP oleh iptables${NC}"
echo -e "${YELLOW}Tekan Ctrl+C untuk menghentikan monitoring${NC}"
echo ""
echo "========================================"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Error: Script ini harus dijalankan sebagai root${NC}"
    echo "Usage: sudo bash demo_monitoring_firewall.sh"
    exit 1
fi

# Function to show current iptables rules
show_current_rules() {
    echo -e "${BLUE}=== CURRENT IPTABLES RULES ===${NC}"
    echo ""
    echo -e "${GREEN}Filter Table - FORWARD Chain:${NC}"
    iptables -L FORWARD -n -v --line-numbers
    echo ""
    echo -e "${GREEN}NAT Table:${NC}"
    iptables -t nat -L -n -v
    echo ""
    echo "========================================"
    echo ""
}

# Function to show dropped packets statistics
show_statistics() {
    echo -e "${BLUE}=== FIREWALL STATISTICS ===${NC}"
    echo ""
    
    # Count dropped packets per source subnet
    echo -e "${YELLOW}Paket yang di-DROP per Subnet:${NC}"
    dmesg | grep "IPTABLES-DROPPED" | awk '{
        for(i=1;i<=NF;i++) {
            if($i ~ /SRC=/) {
                split($i, arr, "=")
                src=arr[2]
                
                # Categorize by subnet
                if(src ~ /^10\.20\.8\./) subnet="Mahasiswa"
                else if(src ~ /^10\.20\.14\./) subnet="Akademik"
                else if(src ~ /^10\.20\.15\./) subnet="IoT"
                else if(src ~ /^10\.20\.16\./) subnet="Admin"
                else if(src ~ /^10\.20\.12\./) subnet="Guest"
                else subnet="Unknown"
                
                print subnet, src
            }
        }
    }' | sort | uniq -c | sort -rn
    echo ""
    
    # Show recent dropped packets
    echo -e "${YELLOW}5 Paket Terakhir yang di-DROP:${NC}"
    dmesg | grep "IPTABLES-DROPPED" | tail -5 | awk '{
        for(i=1;i<=NF;i++) {
            if($i ~ /SRC=|DST=|DPT=|PROTO=/) {
                gsub(/SRC=/,"Source: ",$i)
                gsub(/DST=/,"Dest: ",$i)
                gsub(/DPT=/,"Port: ",$i)
                gsub(/PROTO=/,"Proto: ",$i)
                printf "%s ", $i
            }
        }
        print ""
    }'
    echo ""
    echo "========================================"
    echo ""
}

# Menu
echo "Pilih mode monitoring:"
echo "1. Tampilkan aturan firewall saat ini"
echo "2. Tampilkan statistik paket yang di-DROP"
echo "3. Monitor log secara real-time"
echo "4. Tampilkan semua (rules + stats + real-time)"
echo ""
read -p "Pilihan [1-4]: " choice

case $choice in
    1)
        show_current_rules
        ;;
    2)
        show_statistics
        ;;
    3)
        echo -e "${GREEN}Monitoring log firewall (Ctrl+C untuk stop)...${NC}"
        echo ""
        dmesg -wH | grep --line-buffered "IPTABLES-DROPPED" | while read line; do
            echo -e "${RED}[DROPPED]${NC} $line"
        done
        ;;
    4)
        show_current_rules
        show_statistics
        echo -e "${GREEN}Monitoring log firewall (Ctrl+C untuk stop)...${NC}"
        echo ""
        dmesg -wH | grep --line-buffered "IPTABLES-DROPPED" | while read line; do
            echo -e "${RED}[DROPPED]${NC} $line"
        done
        ;;
    *)
        echo -e "${RED}Pilihan tidak valid${NC}"
        exit 1
        ;;
esac
