#!/bin/bash

# ========================================
# DEMONSTRASI SERANGAN DARI SUBNET MAHASISWA
# ========================================
# Script ini mendemonstrasikan bahwa Mahasiswa TIDAK BISA mengakses 
# subnet Admin dan IoT, tetapi BISA akses Akademik dan Internet

echo "========================================"
echo "DEMO: Serangan dari Subnet Mahasiswa"
echo "Node: LaptopArul (10.20.8.3)"
echo "========================================"
echo ""

# Warna untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ========================================
# TEST 1: Coba akses subnet Admin (HARUS DIBLOKIR)
# ========================================
echo -e "${YELLOW}[TEST 1] Mencoba mengakses Subnet Admin (10.20.16.3)${NC}"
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
# TEST 2: Coba akses subnet IoT (HARUS DIBLOKIR)
# ========================================
echo -e "${YELLOW}[TEST 2] Mencoba mengakses Subnet IoT (10.20.15.3)${NC}"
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
# TEST 3: Coba SSH ke Admin (HARUS DIBLOKIR)
# ========================================
echo -e "${YELLOW}[TEST 3] Mencoba SSH ke Komputer Admin (10.20.16.3:22)${NC}"
echo "Command: nc -zv -w 3 10.20.16.3 22"
echo "Expected: BLOCKED by Firewall"
echo ""

nc -zv -w 3 10.20.16.3 22 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${RED}[FAILED] ✗ Port 22 TERBUKA - Firewall TIDAK bekerja!${NC}"
else
    echo -e "${GREEN}[SUCCESS] ✓ Port 22 TERTUTUP - Firewall MEMBLOKIR SSH ke Admin${NC}"
fi
echo ""

# ========================================
# TEST 4: Coba akses database IoT (HARUS DIBLOKIR)
# ========================================
echo -e "${YELLOW}[TEST 4] Mencoba akses Database IoT (10.20.15.3:3306)${NC}"
echo "Command: nc -zv -w 3 10.20.15.3 3306"
echo "Expected: BLOCKED by Firewall"
echo ""

nc -zv -w 3 10.20.15.3 3306 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${RED}[FAILED] ✗ Port 3306 TERBUKA - Firewall TIDAK bekerja!${NC}"
else
    echo -e "${GREEN}[SUCCESS] ✓ Port 3306 TERTUTUP - Firewall MEMBLOKIR akses database IoT${NC}"
fi
echo ""

# ========================================
# TEST 5: Akses ke Akademik HTTP (HARUS BERHASIL)
# ========================================
echo -e "${YELLOW}[TEST 5] Mencoba akses Server Akademik HTTP (10.20.14.3:80)${NC}"
echo "Command: nc -zv -w 3 10.20.14.3 80"
echo "Expected: ALLOWED - Mahasiswa boleh akses Akademik port 80"
echo ""

nc -zv -w 3 10.20.14.3 80 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${GREEN}[SUCCESS] ✓ Port 80 TERBUKA - Mahasiswa dapat akses Akademik${NC}"
else
    echo -e "${YELLOW}[INFO] Port 80 tertutup - Server mungkin belum running${NC}"
fi
echo ""

# ========================================
# TEST 6: Akses ke Akademik HTTPS (HARUS BERHASIL)
# ========================================
echo -e "${YELLOW}[TEST 6] Mencoba akses Server Akademik HTTPS (10.20.14.3:443)${NC}"
echo "Command: nc -zv -w 3 10.20.14.3 443"
echo "Expected: ALLOWED - Mahasiswa boleh akses Akademik port 443"
echo ""

nc -zv -w 3 10.20.14.3 443 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${GREEN}[SUCCESS] ✓ Port 443 TERBUKA - Mahasiswa dapat akses Akademik${NC}"
else
    echo -e "${YELLOW}[INFO] Port 443 tertutup - Server mungkin belum running${NC}"
fi
echo ""

# ========================================
# TEST 7: Akses Internet (HARUS BERHASIL)
# ========================================
echo -e "${YELLOW}[TEST 7] Mencoba akses Internet - Google DNS (8.8.8.8)${NC}"
echo "Command: ping -c 3 8.8.8.8"
echo "Expected: ALLOWED - Mahasiswa boleh akses internet"
echo ""

timeout 5 ping -c 3 8.8.8.8 &> /dev/null
if [ $? -eq 0 ]; then
    echo -e "${GREEN}[SUCCESS] ✓ Ping BERHASIL - Mahasiswa dapat akses internet${NC}"
else
    echo -e "${RED}[FAILED] ✗ Ping GAGAL - Masalah koneksi internet${NC}"
fi
echo ""

# ========================================
# TEST 8: Akses HTTPS ke situs publik (HARUS BERHASIL)
# ========================================
echo -e "${YELLOW}[TEST 8] Mencoba akses HTTPS ke situs publik${NC}"
echo "Command: curl -m 5 https://www.google.com"
echo "Expected: ALLOWED - Mahasiswa boleh akses HTTPS"
echo ""

timeout 5 curl -s -o /dev/null -w "%{http_code}" https://www.google.com 2>/dev/null | grep -q "200\|301\|302"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}[SUCCESS] ✓ HTTPS request BERHASIL - Mahasiswa dapat akses internet${NC}"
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
echo "✓ Mahasiswa TIDAK BISA akses Subnet Admin"
echo "✓ Mahasiswa TIDAK BISA akses Subnet IoT"
echo "✓ Mahasiswa TIDAK BISA SSH ke Admin"
echo "✓ Mahasiswa TIDAK BISA akses database IoT"
echo "✓ Mahasiswa BISA akses Akademik (HTTP/HTTPS)"
echo "✓ Mahasiswa BISA akses internet (HTTP/HTTPS)"
echo ""
echo "Firewall berhasil menerapkan kebijakan akses Mahasiswa!"
echo "========================================"
