#!/usr/bin/env bash
# Homelab-Ist-Stand: NUR LESEND. Auf dem Proxmox-Host als root ausführen:
#   sudo bash audit-proxmox.sh   (oder als root: bash audit-proxmox.sh)
# Ergebnis: Home des aufrufenden Users /homelab-audit-proxmox-<datum>.txt (Passwörter/Tokens/Keys werden geschwärzt)
set -u
OUTDIR="${SUDO_USER:+/home/$SUDO_USER}"; OUTDIR="${OUTDIR:-$HOME}"
OUT="$OUTDIR/homelab-audit-proxmox-$(date +%Y%m%d-%H%M).txt"
redact() { sed -E 's/((pass(word|wd)?|secret|token|api[_-]?key|private[_-]?key|seed|mnemonic|cipassword|auth[_-]?key)[A-Za-z_-]*[[:space:]]*[=:][[:space:]]*)[^[:space:],]+/\1<REDACTED>/Ig'; }
sec() { echo; echo "===== $* ====="; }
run() { sec "$*"; timeout 30 bash -c "$*" 2>&1 | redact; }
{
echo "Audit $(date -Is) auf $(hostname -f 2>/dev/null || hostname)"
run "pveversion -v"
run "uname -a; uptime"
run "lscpu | grep -E 'Model name|^CPU\(s\)|Thread|MHz'"
run "free -h; swapon --show"
run "command -v dmidecode >/dev/null && dmidecode -t memory | grep -E 'Size|Speed|Type:|Locator|Maximum Capacity|Number Of Devices' || echo 'dmidecode nicht installiert'"
run "lsblk -o NAME,SIZE,TYPE,MODEL,SERIAL,TRAN,MOUNTPOINT"
run "df -hT -x tmpfs -x devtmpfs"
run "pvesm status"
run "cat /etc/pve/storage.cfg"
run "lvs; vgs"
run "cat /etc/network/interfaces; ip -br addr; ip route; cat /etc/resolv.conf; cat /etc/hosts"
run "qm list"
run "pct list"
for id in $(qm list 2>/dev/null | awk 'NR>1{print $1}'); do run "qm config $id"; run "qm status $id --verbose | grep -E 'status|qmpstatus|uptime'"; done
for id in $(pct list 2>/dev/null | awk 'NR>1{print $1}'); do run "pct config $id"; done
run "cat /etc/pve/jobs.cfg 2>/dev/null; cat /etc/cron.d/vzdump 2>/dev/null; cat /etc/vzdump.conf | grep -v '^#'"
run "pve-firewall status; ls /etc/pve/firewall/ 2>/dev/null; cat /etc/pve/firewall/cluster.fw 2>/dev/null"
run "cut -d: -f1-3 /etc/pve/user.cfg"
run "ss -tulpn"
run "systemctl --failed --no-pager"
run "systemctl list-units --type=service --state=running --no-pager --plain | head -60"
run "grep -Ei '^(PermitRootLogin|PasswordAuthentication|PubkeyAuthentication)' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/* 2>/dev/null; sshd -T 2>/dev/null | grep -Ei '^(permitrootlogin|passwordauthentication|pubkeyauthentication) '"
run "apt list --upgradable 2>/dev/null | wc -l; cat /etc/apt/sources.list /etc/apt/sources.list.d/* 2>/dev/null | grep -v '^#'"
run "command -v smartctl >/dev/null && for d in /dev/nvme0 /dev/sd?; do [ -e \$d ] && smartctl -H -A \$d | grep -Ei 'result|percentage used|power on hours|temperature|reallocated|pending|media.*errors'; done || echo 'smartctl nicht installiert'"
run "showmount -e 192.168.129.124 2>&1 | head; ping -c1 -W1 192.168.129.124 >/dev/null && echo '.124 erreichbar'; ping -c1 -W1 192.168.129.205 >/dev/null && echo '.205 erreichbar'"
run "ip neigh | sort -t. -k3,3n -k4,4n"

# --- Innenansicht laufender Container (AdGuard, nginx, Tailscale, ...) ---
for id in $(pct list 2>/dev/null | awk 'NR>1 && $2=="running"{print $1}'); do
  sec "CT $id – Innenansicht"
  timeout 60 pct exec "$id" -- sh -c '
    echo "--- os"; cat /etc/os-release | grep -E "^(PRETTY_NAME|VERSION_ID)"; hostname; uptime
    echo "--- net"; ip -br addr; ip route; cat /etc/resolv.conf
    echo "--- ports"; ss -tulpn 2>/dev/null
    echo "--- services"; systemctl list-units --type=service --state=running --no-pager --plain 2>/dev/null | head -40; systemctl --failed --no-pager 2>/dev/null
    echo "--- disk/mem"; df -h / ; free -h
    echo "--- firewall"; ufw status verbose 2>/dev/null || echo "ufw nicht vorhanden"; nft list ruleset 2>/dev/null | head -40
    echo "--- ssh"; sshd -T 2>/dev/null | grep -Ei "^(permitrootlogin|passwordauthentication|pubkeyauthentication) "; systemctl is-active ssh ssh.socket sshd 2>/dev/null
    echo "--- updates"; (apt list --upgradable 2>/dev/null | wc -l); systemctl is-enabled unattended-upgrades 2>/dev/null
    if command -v nginx >/dev/null; then echo "--- nginx"; nginx -v 2>&1; ls -l /etc/nginx/sites-enabled/; nginx -T 2>/dev/null | grep -Ev "^\s*#|^\s*$"; echo "--- certbot"; certbot --version 2>&1; certbot certificates 2>&1; cat /etc/letsencrypt/renewal/*.conf 2>/dev/null; systemctl list-timers --no-pager 2>/dev/null | grep -i certbot; fi
    for f in /opt/AdGuardHome/AdGuardHome.yaml /opt/AdGuardHome/conf/AdGuardHome.yaml /etc/AdGuardHome/AdGuardHome.yaml; do
      [ -f "$f" ] && { echo "--- adguard $f"; /opt/AdGuardHome/AdGuardHome --version 2>/dev/null; grep -Ev "password|^\s*#" "$f" | head -250; }
    done
    if command -v tailscale >/dev/null; then echo "--- tailscale"; tailscale version; tailscale status 2>&1 | head -30; tailscale debug prefs 2>/dev/null | grep -Ei "AdvertiseRoutes|ExitNode|RouteAll|ShieldsUp|RunSSH|AdvertiseTags"; sysctl net.ipv4.ip_forward net.ipv6.conf.all.forwarding; fi
  ' 2>&1 | redact
done
echo; echo "Fertig: $(date -Is)"
} | tee "$OUT"
[ -n "${SUDO_USER:-}" ] && chown "$SUDO_USER" "$OUT"
echo; echo ">>> Gespeichert in $OUT"
