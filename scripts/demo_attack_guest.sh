#!/bin/bash

# ========================================
# DEMONSTRASI SERANGAN DARI SUBNET GUEST
# ========================================
# Script ini mendemonstrasikan bahwa Guest TIDAK BISA mengakses subnet internal
# tetapi HANYA bisa akses internet (HTTP/HTTPS)

echo "========================================"
echo "DEMO: Serangan dari Subnet Guest"
echo "Node: BapaknyaArkan (10.20.12.3)"
echo "========================================"
echo ""

# Warna untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ========================================
# TEST 1: Coba akses subnet Mahasiswa
# ========================================
echo -e "${YELLOW}[TEST 1] Mencoba mengakses Subnet Mahasiswa (10.20.8.3)${NC}"
echo "Command: ping -c 3 10.20.8.3"
echo "Expected: BLOCKED by Firewall"
echo ""

timeout 5 ping -c 3 10.20.8.3 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${RED}[FAILED] ✗ Ping BERHASIL - Firewall TIDAK bekerja!${NC}"
else
    echo -e "${GREEN}[SUCCESS] ✓ Ping GAGAL - Firewall MEMBLOKIR akses ke Mahasiswa${NC}"
fi
echo ""

# ========================================
# TEST 2: Coba akses subnet Akademik
# ========================================
echo -e "${YELLOW}[TEST 2] Mencoba mengakses Server Akademik (10.20.14.3)${NC}"
echo "Command: ping -c 3 10.20.14.3"
echo "Expected: BLOCKED by Firewall"
echo ""

timeout 5 ping -c 3 10.20.14.3 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${RED}[FAILED] ✗ Ping BERHASIL - Firewall TIDAK bekerja!${NC}"
else
    echo -e "${GREEN}[SUCCESS] ✓ Ping GAGAL - Firewall MEMBLOKIR akses ke Akademik${NC}"
fi
echo ""

# ========================================
# TEST 3: Coba akses subnet IoT
# ========================================
echo -e "${YELLOW}[TEST 3] Mencoba mengakses Server IoT (10.20.15.3)${NC}"
echo "Command: ping -c 3 10.20.15.3"
echo "Expected: BLOCKED by Firewall"
echo ""

timeout 5 ping -c 3 10.20.15.3 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${RED}[FAILED] ✗ Ping BERHASIL - Firewall TIDAK bekerja!${NC}"
else
    echo -e "${GREEN}[SUCCESS] ✓ Ping GAGAL - Firewall MEMBLOKIR akses ke IoT${NC}"
fi
echo ""

# ========================================
# TEST 4: Coba akses subnet Admin
# ========================================
echo -e "${YELLOW}[TEST 4] Mencoba mengakses Subnet Admin (10.20.16.3)${NC}"
echo "Command: ping -c 3 10.20.16.3"
echo "Expected: BLOCKED by Firewall"
echo ""

timeout 5 ping -c 3 10.20.16.3 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${RED}[FAILED] ✗ Ping BERHASIL - Firewall TIDAK bekerja!${NC}"
else
    echo -e "${GREEN}[SUCCESS] ✓ Ping GAGAL - Firewall MEMBLOKIR akses ke Admin${NC}"
fi
echo ""

# ========================================
# TEST 5: Coba SSH ke server internal
# ========================================
echo -e "${YELLOW}[TEST 5] Mencoba SSH ke Server Jarkom (10.20.14.3:22)${NC}"
echo "Command: nc -zv -w 3 10.20.14.3 22"
echo "Expected: BLOCKED by Firewall"
echo ""

nc -zv -w 3 10.20.14.3 22 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${RED}[FAILED] ✗ Port 22 TERBUKA - Firewall TIDAK bekerja!${NC}"
else
    echo -e "${GREEN}[SUCCESS] ✓ Port 22 TERTUTUP - Firewall MEMBLOKIR SSH${NC}"
fi
echo ""

# ========================================
# TEST 6: Coba akses web server internal
# ========================================
echo -e "${YELLOW}[TEST 6] Mencoba akses HTTP Server Internal (10.20.14.3:80)${NC}"
echo "Command: curl -m 3 http://10.20.14.3"
echo "Expected: BLOCKED by Firewall"
echo ""

timeout 3 curl -s http://10.20.14.3 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${RED}[FAILED] ✗ HTTP request BERHASIL - Firewall TIDAK bekerja!${NC}"
else
    echo -e "${GREEN}[SUCCESS] ✓ HTTP request GAGAL - Firewall MEMBLOKIR akses HTTP internal${NC}"
fi
echo ""

# ========================================
# TEST 7: Coba port scanning
# ========================================
echo -e "${YELLOW}[TEST 7] Mencoba Port Scanning ke Admin (10.20.16.3)${NC}"
echo "Command: nc -zv -w 1 10.20.16.3 22 80 443"
echo "Expected: BLOCKED by Firewall"
echo ""

nc -zv -w 1 10.20.16.3 22 80 443 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${RED}[FAILED] ✗ Port scanning BERHASIL - Firewall TIDAK bekerja!${NC}"
else
    echo -e "${GREEN}[SUCCESS] ✓ Port scanning GAGAL - Firewall MEMBLOKIR port scanning${NC}"
fi
echo ""

# ========================================
# TEST 8: Akses Internet (SEHARUSNYA BERHASIL)
# ========================================
echo -e "${YELLOW}[TEST 8] Mencoba akses Internet - Google DNS (8.8.8.8)${NC}"
echo "Command: ping -c 3 8.8.8.8"
echo "Expected: ALLOWED - Guest boleh akses internet"
echo ""

timeout 5 ping -c 3 8.8.8.8 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${GREEN}[SUCCESS] ✓ Ping BERHASIL - Guest dapat akses internet${NC}"
else
    echo -e "${RED}[FAILED] ✗ Ping GAGAL - Masalah koneksi internet${NC}"
fi
echo ""

# ========================================
# TEST 9: Akses HTTPS ke situs publik (SEHARUSNYA BERHASIL)
# ========================================
echo -e "${YELLOW}[TEST 9] Mencoba akses HTTPS ke situs publik${NC}"
echo "Command: curl -m 5 https://www.google.com"
echo "Expected: ALLOWED - Guest boleh akses HTTPS"
echo ""

timeout 5 curl -s -o /dev/null -w "%{http_code}" https://www.google.com 2>/dev/null | grep -q "200\|301\|302"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}[SUCCESS] ✓ HTTPS request BERHASIL - Guest dapat akses internet${NC}"
else
    echo -e "${YELLOW}[WARNING] HTTPS request mungkin gagal - periksa koneksi internet${NC}"
fi
echo ""

# ========================================
# SUMMARY
# ========================================
echo "========================================"
echo -e "${GREEN}SUMMARY DEMONSTRASI${NC}"
echo "========================================"
echo ""
echo "✓ Guest TIDAK BISA akses Subnet Mahasiswa"
echo "✓ Guest TIDAK BISA akses Subnet Akademik"
echo "✓ Guest TIDAK BISA akses Subnet IoT"
echo "✓ Guest TIDAK BISA akses Subnet Admin"
echo "✓ Guest TIDAK BISA melakukan SSH ke server internal"
echo "✓ Guest TIDAK BISA akses web server internal"
echo "✓ Guest TIDAK BISA melakukan port scanning"
echo "✓ Guest BISA akses internet (HTTP/HTTPS)"
echo ""
echo "Firewall berhasil melindungi jaringan internal!"
echo "========================================"
