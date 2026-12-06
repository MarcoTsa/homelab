#!/usr/bin/env bash
# Homelab-Ist-Stand: NUR LESEND. Auf der denode-VM (192.168.129.208) als admin-tsapanos ausführen:
#   bash audit-denode.sh
# Startet/stoppt nichts und ruft die DeNode-Binary NICHT auf. Secrets in der Unit werden geschwärzt.
set -u
sudo -v || { echo "sudo nötig"; exit 1; }
OUT="$HOME/homelab-audit-denode-$(date +%Y%m%d-%H%M).txt"
redact() { sed -E 's/((pass(word|wd)?|secret|token|api[_-]?key|private[_-]?key|seed|mnemonic|license|licence|key)[A-Za-z_-]*[[:space:]]*[=:][[:space:]]*)[^[:space:],"]+/\1<REDACTED>/Ig; s/(--?[A-Za-z_-]*(pass|key|secret|token|license)[A-Za-z_-]*[ =])[^[:space:]]+/\1<REDACTED>/Ig'; }
sec() { echo; echo "===== $* ====="; }
run() { sec "$*"; timeout 30 bash -c "$*" 2>&1 | redact; }
{
echo "Audit $(date -Is) auf $(hostname -f 2>/dev/null || hostname)"
run "cat /etc/os-release | grep -E '^(PRETTY_NAME|VERSION_ID|VERSION_CODENAME)'; uname -r; uptime"
run "nproc; free -h; df -hT -x tmpfs -x devtmpfs"
run "ip -br addr; ip route; resolvectl status 2>/dev/null | grep -E 'DNS Servers|Current DNS' || cat /etc/resolv.conf"
run "systemctl list-unit-files --type=service --no-pager | grep -iE 'denode|denet|node'"
run "systemctl status denode.service --no-pager | head -15"
run "sudo systemctl cat denode.service"
run "systemctl show denode.service -p After -p Requires -p RequiresMountsFor -p WantedBy -p Restart -p User"
run "ls -la ~/denet/ 2>/dev/null; sha256sum ~/denet/denode 2>/dev/null"
run "sudo journalctl -u denode.service -n 80 --no-pager"
run "sudo journalctl -u denode.service --since '-24h' --no-pager | grep -ciE 'error|fail'"
run "findmnt /mnt/qnap; findmnt -t nfs,nfs4; grep -v '^#' /etc/fstab"
run "df -h /mnt/qnap; ls -la /mnt/qnap | head -20; ls /mnt/truenas 2>&1 | head -3"
run "ss -tulpn"
run "sudo ufw status verbose"
run "sudo sshd -T | grep -Ei '^(permitrootlogin|passwordauthentication|pubkeyauthentication) '"
run "systemctl is-enabled unattended-upgrades; apt list --upgradable 2>/dev/null | wc -l; pro status 2>/dev/null | head -5"
run "systemctl list-timers --no-pager | head -20"
run "systemctl --failed --no-pager"
run "systemctl is-active qemu-guest-agent"
echo; echo "Fertig: $(date -Is)"
} | tee "$OUT"
echo; echo ">>> Gespeichert in $OUT"
