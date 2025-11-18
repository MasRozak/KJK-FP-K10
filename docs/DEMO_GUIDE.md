# Panduan Demonstrasi Mekanisme Pertahanan Firewall

## Overview
Dokumen ini menjelaskan cara mendemonstrasikan mekanisme pertahanan firewall yang telah diterapkan pada jaringan kampus dengan 5 subnet.

## Arsitektur Keamanan

```
Internet
    ↓
EdgeRouter (NAT)
    ↓
Firewall (gns3-ubuntu-1) ← Iptables Rules
    ↓
├── Mahasiswa (10.20.8.0/22)
├── Akademik (10.20.14.0/24)
├── IoT (10.20.15.0/24)
├── Admin (10.20.16.0/24)
└── Guest (10.20.12.0/23)
```

## Kebijakan Keamanan yang Diterapkan

### 1. Subnet Guest (10.20.12.0/23)
- ✅ **ALLOWED**: Akses internet (HTTP/HTTPS/DNS only)
- ❌ **BLOCKED**: Semua akses ke subnet internal (Mahasiswa, Akademik, IoT, Admin)

### 2. Subnet Mahasiswa (10.20.8.0/22)
- ✅ **ALLOWED**: 
  - Akses internet (HTTP/HTTPS/DNS)
  - Akses ke Akademik (port 80, 443, 8080)
- ❌ **BLOCKED**: 
  - Akses ke Admin
  - Akses ke IoT

### 3. Subnet Akademik (10.20.14.0/24)
- ✅ **ALLOWED**: 
  - Akses penuh ke internet
  - Akses ke Mahasiswa (SSH, ICMP)
  - Akses penuh ke IoT (untuk riset)
- ❌ **BLOCKED**: 
  - Akses ke Admin

### 4. Subnet IoT (10.20.15.0/24)
- ✅ **ALLOWED**: 
  - Akses penuh ke internet
  - Akses ke Akademik (HTTP, HTTPS, MQTT 1883/8883)
- ❌ **BLOCKED**: 
  - Akses ke Mahasiswa
  - Akses ke Admin
  - Akses ke Guest

### 5. Subnet Admin (10.20.16.0/24)
- ✅ **ALLOWED**: Akses penuh ke semua subnet dan internet

---

## Persiapan Demonstrasi

### 1. Setup Node untuk Testing

**Di Firewall (gns3-ubuntu-1):**
```bash
# Copy script monitoring
cd /root/kjk/KJK-FP-K10/scripts
chmod +x demo_monitoring_firewall.sh

# Jalankan monitoring (di terminal terpisah)
sudo bash demo_monitoring_firewall.sh
```

**Di Node Guest (BapaknyaArkan - 10.20.12.3):**
```bash
# Copy script demo serangan Guest
cd /root/kjk/KJK-FP-K10/scripts
chmod +x demo_attack_guest.sh

# Install tools yang diperlukan
apt update
apt install -y netcat-openbsd iputils-ping curl dnsutils
```

**Di Node Mahasiswa (LaptopArul - 10.20.8.3):**
```bash
# Copy script demo serangan Mahasiswa
cd /root/kjk/KJK-FP-K10/scripts
chmod +x demo_attack_mahasiswa.sh

# Install tools yang diperlukan
apt update
apt install -y netcat-openbsd iputils-ping curl dnsutils
```

---

## Skenario Demonstrasi

### **DEMO 1: Serangan dari Subnet Guest**

**Tujuan:** Menunjukkan bahwa Guest tidak bisa mengakses jaringan internal

**Langkah-langkah:**

1. **Setup 2 Terminal:**
   - Terminal 1: Di Firewall untuk monitoring
   - Terminal 2: Di Node Guest (BapaknyaArkan)

2. **Di Terminal 1 (Firewall):**
   ```bash
   sudo bash demo_monitoring_firewall.sh
   # Pilih opsi 3 atau 4 untuk monitoring real-time
   ```

3. **Di Terminal 2 (BapaknyaArkan):**
   ```bash
   bash demo_attack_guest.sh
   ```

4. **Hasil yang Diharapkan:**
   - ❌ Ping ke Mahasiswa (10.20.8.3) - BLOCKED
   - ❌ Ping ke Akademik (10.20.14.3) - BLOCKED
   - ❌ Ping ke IoT (10.20.15.3) - BLOCKED
   - ❌ Ping ke Admin (10.20.16.3) - BLOCKED
   - ❌ SSH ke server internal - BLOCKED
   - ❌ HTTP ke server internal - BLOCKED
   - ❌ Port scanning - BLOCKED
   - ✅ Ping ke internet (8.8.8.8) - ALLOWED
   - ✅ HTTPS ke situs publik - ALLOWED

5. **Di Terminal 1 (Monitoring):**
   - Akan melihat log paket yang di-DROP dari source 10.20.12.x

---

### **DEMO 2: Serangan dari Subnet Mahasiswa**

**Tujuan:** Menunjukkan bahwa Mahasiswa tidak bisa akses Admin & IoT, tapi bisa akses Akademik

**Langkah-langkah:**

1. **Setup 2 Terminal:**
   - Terminal 1: Di Firewall untuk monitoring
   - Terminal 2: Di Node Mahasiswa (LaptopArul)

2. **Di Terminal 1 (Firewall):**
   ```bash
   sudo bash demo_monitoring_firewall.sh
   # Pilih opsi 4 untuk melihat rules + monitoring
   ```

3. **Di Terminal 2 (LaptopArul):**
   ```bash
   bash demo_attack_mahasiswa.sh
   ```

4. **Hasil yang Diharapkan:**
   - ❌ Ping ke Admin (10.20.16.3) - BLOCKED
   - ❌ Ping ke IoT (10.20.15.3) - BLOCKED
   - ❌ SSH ke Admin - BLOCKED
   - ❌ Akses database IoT (port 3306) - BLOCKED
   - ✅ HTTP ke Akademik (port 80) - ALLOWED
   - ✅ HTTPS ke Akademik (port 443) - ALLOWED
   - ✅ Ping ke internet - ALLOWED
   - ✅ HTTPS ke situs publik - ALLOWED

---

### **DEMO 3: Manual Attack Testing**

**Testing Manual untuk demonstrasi lebih interaktif:**

#### Dari Node Guest (BapaknyaArkan):

```bash
# Test 1: Coba ping ke server internal (HARUS GAGAL)
ping -c 3 10.20.14.3    # Server Akademik
ping -c 3 10.20.16.3    # Komputer Admin
ping -c 3 10.20.15.3    # Server IoT

# Test 2: Coba SSH ke server (HARUS GAGAL)
ssh root@10.20.14.3
ssh root@10.20.16.3

# Test 3: Coba akses web internal (HARUS GAGAL)
curl http://10.20.14.3
curl http://10.20.16.3

# Test 4: Coba port scanning (HARUS GAGAL)
nc -zv 10.20.16.3 22 80 443 3306

# Test 5: Akses internet (HARUS BERHASIL)
ping -c 3 8.8.8.8
curl https://www.google.com
```

#### Dari Node Mahasiswa (LaptopArul):

```bash
# Test 1: Coba akses Admin (HARUS GAGAL)
ping -c 3 10.20.16.3
ssh root@10.20.16.3

# Test 2: Coba akses IoT (HARUS GAGAL)
ping -c 3 10.20.15.3
curl http://10.20.15.3

# Test 3: Akses Akademik (HARUS BERHASIL)
ping -c 3 10.20.14.3
curl http://10.20.14.3
nc -zv 10.20.14.3 80 443 8080

# Test 4: Akses internet (HARUS BERHASIL)
curl https://www.google.com
```

---

## Verifikasi di Firewall

### Melihat Aturan Iptables Aktif:

```bash
# Melihat semua rules FORWARD
iptables -L FORWARD -n -v --line-numbers

# Melihat NAT rules
iptables -t nat -L -n -v

# Melihat statistik (jumlah paket yang di-DROP)
iptables -L FORWARD -n -v | grep DROP
```

### Melihat Log Paket yang Di-DROP:

```bash
# Melihat kernel log (dmesg)
dmesg | grep "IPTABLES-DROPPED"

# Melihat log secara real-time
dmesg -wH | grep "IPTABLES-DROPPED"

# Melihat statistik per subnet
dmesg | grep "IPTABLES-DROPPED" | grep -oP "SRC=\K[0-9.]+" | sort | uniq -c
```

### Testing Konektivitas dari Firewall:

```bash
# Ping ke semua subnet (HARUS BERHASIL dari Firewall)
ping -c 2 10.20.8.3      # Mahasiswa
ping -c 2 10.20.14.3     # Akademik
ping -c 2 10.20.15.3     # IoT
ping -c 2 10.20.16.3     # Admin
ping -c 2 10.20.12.3     # Guest

# Test routing
traceroute 10.20.8.3
traceroute 10.20.14.3
```

---

## Troubleshooting

### Jika aturan firewall tidak bekerja:

```bash
# 1. Cek IP forwarding
sysctl net.ipv4.ip_forward
# Harus menampilkan: net.ipv4.ip_forward = 1

# 2. Restart networking
systemctl restart networking

# 3. Reload iptables rules
bash /root/kjk/KJK-FP-K10/scripts/gns3-ubuntu-1.sh

# 4. Cek status iptables
iptables -L -n -v
```

### Jika tidak ada log:

```bash
# Pastikan kernel logging enabled
dmesg -n 7

# Clear log dan test lagi
dmesg -c
# Lakukan serangan, lalu cek:
dmesg | grep IPTABLES
```

---

## Metrik Keberhasilan

Demonstrasi dianggap berhasil jika:

1. ✅ Guest **tidak bisa** mengakses subnet internal
2. ✅ Guest **bisa** akses internet (HTTP/HTTPS)
3. ✅ Mahasiswa **tidak bisa** akses Admin dan IoT
4. ✅ Mahasiswa **bisa** akses Akademik dan internet
5. ✅ Firewall mencatat (log) semua percobaan akses yang diblokir
6. ✅ Admin memiliki akses penuh ke semua subnet
7. ✅ Routing antar subnet yang diizinkan berfungsi dengan baik

---

## Tips untuk Presentasi

1. **Persiapkan 2-3 terminal yang visible:**
   - Terminal 1: Monitoring firewall (log real-time)
   - Terminal 2: Node attacker (Guest/Mahasiswa)
   - Terminal 3: Verifikasi iptables rules

2. **Gunakan warna terminal** untuk membedakan success/failure

3. **Tunjukkan sebelum dan sesudah:**
   - Before: Rules iptables
   - During: Attack attempts
   - After: Log yang menunjukkan paket di-DROP

4. **Skenario storytelling:**
   - "Seorang tamu (Guest) mencoba mengakses server admin..."
   - "Firewall mendeteksi dan memblokir..."
   - "Tapi tamu tetap bisa browsing internet..."

---

## Dokumentasi Hasil

Simpan output demonstrasi:

```bash
# Simpan iptables rules
iptables-save > /root/firewall-rules-backup.txt

# Simpan log serangan
dmesg | grep "IPTABLES-DROPPED" > /root/attack-logs.txt

# Simpan statistik
iptables -L FORWARD -n -v > /root/firewall-statistics.txt
```

---

## Contact & Support

Untuk pertanyaan atau troubleshooting:
- Repository: KJK-FP-K10
- Scripts location: `/root/kjk/KJK-FP-K10/scripts/`
