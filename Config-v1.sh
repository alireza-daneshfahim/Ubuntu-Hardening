#!/bin/bash

# Ensure running as root
if [[ $EUID -ne 0 ]]; then
  echo "Please run this script as root."
  exit 1
fi

echo "=== Server Initial Setup Script ==="

# -------------------------------------------------------------
# Change Hostname
# -------------------------------------------------------------
read -p "Enter hostname for this server: " ServerName
hostnamectl set-hostname "$ServerName"
echo "Hostname changed to: $(hostname)"

# -------------------------------------------------------------
# Change Run Level (Graphical → Multi-User)
# -------------------------------------------------------------
systemctl set-default multi-user.target
echo "Runlevel changed to multi-user.target"
echo "$(runlevel)"

# -------------------------------------------------------------
# Change Time Zone
# -------------------------------------------------------------
read -p "Enter your timezone (e.g., Asia/Tehran): " Region
timedatectl set-timezone "$Region"
date

# -------------------------------------------------------------
# Create non-root user
# -------------------------------------------------------------
read -p "Enter your full name: " Name
read -p "Enter desired username: " Username
read -s -p "Enter password: " Password
echo

useradd -m -s /bin/bash -c "$Name" "$Username"
echo "$Username:$Password" | chpasswd
usermod -aG sudo "$Username"

echo "User $Username created and added to sudo group."

# -------------------------------------------------------------
# SSH Security Configuration (restart happens at end)
# -------------------------------------------------------------

# Backup sshd_config
cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak

# Disable root ssh login
sed -i 's/^#\?PermitRootLogin .*/PermitRootLogin no/' /etc/ssh/sshd_config

# Change SSH Port
read -p "Enter new SSH port: " Ssh
sed -i "s/^#\?Port .*/Port $Ssh/" /etc/ssh/sshd_config

echo "SSH configuration updated. sshd will restart at the end."

# -------------------------------------------------------------
# Install & Configure Fail2ban
# -------------------------------------------------------------
apt update
apt install -y fail2ban

cat > /etc/fail2ban/jail.d/ssh.conf <<EOF
[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = 5
findtime = 10m
bantime = 20m
banaction = iptables-multiport
EOF

systemctl restart fail2ban
fail2ban-client status sshd

# -------------------------------------------------------------
# Configure UFW
# -------------------------------------------------------------
echo "Configuring UFW Firewall..."

while true; do
    read -p "Enter port to allow (or type 'end' to finish): " port

    if [[ "$port" == "end" ]]; then
        echo "Firewall port entry finished."
        break
    fi

    if ! [[ "$port" =~ ^[0-9]+$ ]]; then
        echo "Invalid input! Please enter a numeric port."
        continue
    fi

    ufw allow "$port"
done

ufw enable

# -------------------------------------------------------------
# Restart SSHD at the END for safety
# -------------------------------------------------------------
systemctl restart sshd
echo "sshd restarted safely."

echo "=== Server setup completed successfully ==="

