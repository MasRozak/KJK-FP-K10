# Edge Router Configuration
# Connects NAT to Firewall (gns3-ubuntu-1)

# Connection to NAT/Internet
auto eth0
iface eth0 inet dhcp

# Connection to Firewall gns3-ubuntu-1 (10.20.17.16/30)
auto eth1
iface eth1 inet static
	address 10.20.17.17
	netmask 255.255.255.252

up sysctl -w net.ipv4.ip_forward=1
up echo nameserver 192.168.122.1 > /etc/resolv.conf
up apt update -y

# Static Routing ke semua subnet internal via Firewall
up route add -net 10.20.8.0 netmask 255.255.252.0 gw 10.20.17.16
up route add -net 10.20.14.0 netmask 255.255.255.0 gw 10.20.17.16
up route add -net 10.20.15.0 netmask 255.255.255.0 gw 10.20.17.16
up route add -net 10.20.16.0 netmask 255.255.255.0 gw 10.20.17.16
up route add -net 10.20.12.0 netmask 255.255.254.0 gw 10.20.17.16
up route add -net 10.20.17.0 netmask 255.255.255.252 gw 10.20.17.16
up route add -net 10.20.17.4 netmask 255.255.255.252 gw 10.20.17.16
up route add -net 10.20.17.8 netmask 255.255.255.252 gw 10.20.17.16
up route add -net 10.20.17.12 netmask 255.255.255.252 gw 10.20.17.16

# NAT for outbound traffic
up iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE -s 10.20.0.0/16
