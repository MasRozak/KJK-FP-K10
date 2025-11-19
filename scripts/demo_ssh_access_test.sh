#!/bin/bash

# ========================================
# DEMO: Testing SSH Access ke ServerJarkom
# ========================================
# Script ini mendemonstrasikan kontrol akses SSH
# ServerJarkom hanya bisa diakses oleh Admin dan Akademik

echo "========================================"
echo "DEMO: SSH Access Control Test"
echo "Target: ServerJarkom (10.20.14.3:22)"
echo "========================================"
echo ""

# Warna untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}Script ini harus dijalankan dari berbagai node untuk testing:${NC}"
echo "1. Dari KomputerAdmin (10.20.16.3) - HARUS BERHASIL"
echo "2. Dari LaptopPakFuad (10.20.14.10) - HARUS BERHASIL"
echo "3. Dari LaptopArul (10.20.8.3) - HARUS GAGAL (SSH diblokir)"
echo "4. Dari BapaknyaArkan (10.20.12.3) - HARUS GAGAL"
echo ""

# Detect current IP to determine which subnet we're in
CURRENT_IP=$(hostname -I | awk '{print $1}')
echo -e "${YELLOW}Current IP: $CURRENT_IP${NC}"
echo ""

# Determine subnet
if [[ $CURRENT_IP =~ ^10\.20\.16\. ]]; then
    SUBNET="Admin"
    EXPECTED="ALLOWED"
elif [[ $CURRENT_IP =~ ^10\.20\.14\. ]]; then
    SUBNET="Akademik"
    EXPECTED="ALLOWED"
elif [[ $CURRENT_IP =~ ^10\.20\.8\. ]]; then
    SUBNET="Mahasiswa"
    EXPECTED="BLOCKED"
elif [[ $CURRENT_IP =~ ^10\.20\.12\. ]]; then
    SUBNET="Guest"
    EXPECTED="BLOCKED"
elif [[ $CURRENT_IP =~ ^10\.20\.15\. ]]; then
    SUBNET="IoT"
    EXPECTED="BLOCKED"
else
    SUBNET="Unknown"
    EXPECTED="UNKNOWN"
fi

echo -e "${BLUE}Testing dari subnet: ${YELLOW}$SUBNET${NC}"
echo -e "${BLUE}Expected result: ${YELLOW}$EXPECTED${NC}"
echo ""

# ========================================
# TEST 1: Check SSH port accessibility
# ========================================
echo -e "${YELLOW}[TEST 1] Checking SSH port 22 accessibility${NC}"
echo "Command: nc -zv -w 3 10.20.14.3 22"
echo ""

timeout 3 nc -zv 10.20.14.3 22 2>&1 | grep -q "succeeded\|open"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ Port 22 ACCESSIBLE${NC}"
    PORT_OPEN=true
else
    echo -e "${RED}✗ Port 22 NOT ACCESSIBLE${NC}"
    PORT_OPEN=false
fi
echo ""

# ========================================
# TEST 2: Try SSH connection (with timeout)
# ========================================
echo -e "${YELLOW}[TEST 2] Attempting SSH connection${NC}"
echo "Command: ssh -o ConnectTimeout=3 -o StrictHostKeyChecking=no admin@10.20.14.3"
echo ""

timeout 5 ssh -o ConnectTimeout=3 -o StrictHostKeyChecking=no -o BatchMode=yes admin@10.20.14.3 echo "SSH Connected" 2>&1 | head -5

SSH_RESULT=$?

if [ $SSH_RESULT -eq 0 ]; then
    echo -e "${GREEN}✓ SSH Connection SUCCESSFUL${NC}"
    SSH_SUCCESS=true
elif [[ $SSH_RESULT -eq 124 || $SSH_RESULT -eq 255 ]]; then
    echo -e "${RED}✗ SSH Connection FAILED (Timeout or Connection Refused)${NC}"
    SSH_SUCCESS=false
else
    echo -e "${YELLOW}⚠ SSH Authentication required (Connection reached server)${NC}"
    SSH_SUCCESS=true
fi
echo ""

# ========================================
# TEST 3: Try Telnet to port 22
# ========================================
echo -e "${YELLOW}[TEST 3] Testing raw connection to port 22${NC}"
echo "Command: timeout 3 telnet 10.20.14.3 22"
echo ""

(echo "quit"; sleep 2) | timeout 3 telnet 10.20.14.3 22 2>&1 | grep -q "Connected\|SSH"
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ TCP Connection to SSH port SUCCESSFUL${NC}"
    TELNET_SUCCESS=true
else
    echo -e "${RED}✗ TCP Connection to SSH port FAILED${NC}"
    TELNET_SUCCESS=false
fi
echo ""

# ========================================
# TEST 4: Check firewall logs (if root)
# ========================================
if [ "$EUID" -eq 0 ]; then
    echo -e "${YELLOW}[TEST 4] Checking firewall logs${NC}"
    echo ""
    
    # Check for recent drops to ServerJarkom
    DROPS=$(dmesg | grep -c "DST=10.20.14.3.*DPT=22")
    if [ $DROPS -gt 0 ]; then
        echo -e "${YELLOW}Found $DROPS SSH packets dropped to ServerJarkom in firewall logs${NC}"
    else
        echo -e "${GREEN}No SSH packets dropped in recent logs${NC}"
    fi
    echo ""
fi

# ========================================
# RESULT SUMMARY
# ========================================
echo "========================================"
echo -e "${BLUE}TEST SUMMARY${NC}"
echo "========================================"
echo ""
echo -e "Testing from subnet: ${YELLOW}$SUBNET${NC}"
echo -e "Source IP: ${YELLOW}$CURRENT_IP${NC}"
echo -e "Target: ${YELLOW}ServerJarkom (10.20.14.3:22)${NC}"
echo ""

if [ "$EXPECTED" == "ALLOWED" ]; then
    if [ "$PORT_OPEN" = true ] || [ "$SSH_SUCCESS" = true ] || [ "$TELNET_SUCCESS" = true ]; then
        echo -e "${GREEN}✓ RESULT: SSH ACCESS ALLOWED (as expected)${NC}"
        echo -e "${GREEN}✓ Firewall policy is working correctly!${NC}"
        EXIT_CODE=0
    else
        echo -e "${RED}✗ RESULT: SSH ACCESS BLOCKED (unexpected!)${NC}"
        echo -e "${RED}✗ Firewall policy may have issues${NC}"
        EXIT_CODE=1
    fi
elif [ "$EXPECTED" == "BLOCKED" ]; then
    if [ "$PORT_OPEN" = false ] && [ "$SSH_SUCCESS" = false ] && [ "$TELNET_SUCCESS" = false ]; then
        echo -e "${GREEN}✓ RESULT: SSH ACCESS BLOCKED (as expected)${NC}"
        echo -e "${GREEN}✓ Firewall policy is working correctly!${NC}"
        EXIT_CODE=0
    else
        echo -e "${RED}✗ RESULT: SSH ACCESS ALLOWED (unexpected!)${NC}"
        echo -e "${RED}✗ Firewall policy may have issues${NC}"
        EXIT_CODE=1
    fi
else
    echo -e "${YELLOW}⚠ RESULT: Cannot determine (unknown subnet)${NC}"
    EXIT_CODE=2
fi

echo ""
echo "========================================"
echo -e "${YELLOW}Access Control Policy:${NC}"
echo "  ✓ Admin (10.20.16.0/24) → SSH ALLOWED"
echo "  ✓ Akademik (10.20.14.0/24) → SSH ALLOWED"
echo "  ✗ Mahasiswa (10.20.8.0/22) → SSH BLOCKED"
echo "  ✗ IoT (10.20.15.0/24) → SSH BLOCKED"
echo "  ✗ Guest (10.20.12.0/23) → SSH BLOCKED"
echo "========================================"
echo ""

exit $EXIT_CODE
