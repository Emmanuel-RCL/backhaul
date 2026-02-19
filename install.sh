#!/bin/bash

clear
echo "=============================="
echo " Backhaul Auto Installer"
echo " TUN + TCP + IPX"
echo "=============================="

read -p "Is this server IRAN or KHAREJ? (iran/kharej): " TYPE

if [[ "$TYPE" != "iran" && "$TYPE" != "kharej" ]]; then
    echo "Invalid type"
    exit 1
fi

read -p "Enter tunnel port (example 443): " PORT

if [[ "$TYPE" == "iran" ]]; then
    read -p "Enter KHAREJ server IP: " REMOTE_IP
    LOCAL_IP="10.10.0.2/24"
    PEER_IP="10.10.0.1"
    SERVER_MODE=false
else
    LOCAL_IP="10.10.0.1/24"
    PEER_IP="10.10.0.2"
    SERVER_MODE=true
fi

echo "Installing Backhaul..."

bash <(curl -Ls https://github.com/Musixal/Backhaul/raw/main/install.sh)

mkdir -p /etc/backhaul

if [[ "$SERVER_MODE" == true ]]; then

cat > /etc/backhaul/config.json <<EOF
{
  "server": true,
  "listen": "0.0.0.0:$PORT",
  "transport": "tcp",
  "tunnel": {
    "type": "tun",
    "local_ip": "$LOCAL_IP",
    "mtu": 1400
  },
  "mux": true,
  "keepalive": true,
  "nodelay": true
}
EOF

else

cat > /etc/backhaul/config.json <<EOF
{
  "server": false,
  "remote": "$REMOTE_IP:$PORT",
  "transport": "tcp",
  "tunnel": {
    "type": "tun",
    "local_ip": "$LOCAL_IP",
    "mtu": 1400
  },
  "mux": true,
  "keepalive": true,
  "nodelay": true
}
EOF

fi

echo "Enabling IP Forward..."

sysctl -w net.ipv4.ip_forward=1
echo "net.ipv4.ip_forward=1" >> /etc/sysctl.conf

echo "Restarting Backhaul..."

systemctl restart backhaul
systemctl enable backhaul

sleep 2

echo "=============================="
echo "Tunnel Installed Successfully"
echo "=============================="
echo "Local TUN IP: $LOCAL_IP"
echo "Peer TUN IP: $PEER_IP"
echo ""
echo "Test with:"
echo "ping $PEER_IP"
