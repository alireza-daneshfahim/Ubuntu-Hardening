# Ubuntu/Debian Initial Server Hardening Script

A fully automated and user-friendly bash script to securely set up a fresh Ubuntu or Debian server in just a few minutes.

### What this script does:

1. Ensures the script is run as root  
2. Changes the server hostname  
3. Switches default boot target from graphical to console (multi-user.target) – ideal for servers  
4. Sets the correct timezone (e.g., Asia/Tehran, Europe/London, etc.)  
5. Creates a non-root sudo user  
   - Asks for full name, username, and password  
   - Automatically adds the user to the sudo group  
6. Hardens SSH security  
   - Disables direct root login (`PermitRootLogin no`)  
   - Changes SSH port to a custom value  
   - Automatically backs up `/etc/ssh/sshd_config`  
7. Installs and configures Fail2Ban  
   - Enables SSH protection against brute-force attacks  
   - Default policy: 5 failed attempts → 20-minute ban  
8. Sets up UFW (Uncomplicated Firewall)  
   - Interactively asks which ports to allow (e.g., new SSH port, 80, 443, etc.)  
   - Enables the firewall at the end  
9. Safely restarts the SSH service only after all changes are complete  
   → Prevents lockout during configuration

### Ideal for:
- Fresh VPS setups (DigitalOcean, Hetzner, Linode, Vultr, etc.)
- Dedicated Ubuntu/Debian servers
- Anyone wanting a secure baseline server in under 5 minutes

### Usage:
```bash
sudo bash initial-server-hardening.sh
