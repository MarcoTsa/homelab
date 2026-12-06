# Betrieb und Wartung

[Übersicht](../README.md) · [Sicherheit](sicherheit.md)

## Updates

| System | Befehl | Hinweise |
|---|---|---|
| Proxmox | `sudo apt update && sudo apt full-upgrade` | nie nur `apt upgrade`; nach Kernel-Update Neustart |
| DeNode-VM | `sudo apt update && sudo apt full-upgrade` | Neustart nur, wenn `/var/run/reboot-required` existiert |
| Container | auf Proxmox: `sudo pct exec <ID> -- sh -c "apt update && apt full-upgrade -y"` | |
| AdGuard Home | WebUI → *Check for updates* | |
| DeNode-Binary | siehe [DeNode](dienste/denode.md#update-der-binary) | |

**Neustart des Hosts:** `sudo qm shutdown 101` (DeNode sauber beenden), dann `sudo systemctl reboot`. Alle Gäste haben Autostart; DeNode startet 60 s verzögert.

## Gesundheitscheck in 1 Minute

```bash
# Proxmox
ssh admin-tsapanos@192.168.129.200 'qm list; sudo pct list; sudo pvesm status; uptime'
# DeNode
ssh admin-tsapanos@192.168.129.208 'systemctl is-active denode.service; findmnt /mnt/qnap; journalctl -u denode.service -n 30 --no-pager | grep -E "Status|Version|reachable"'
# DNS + Proxy
nslookup proxmox.tsapanos.com 192.168.129.210
curl -sI https://proxmox.tsapanos.com | head -1
```

## Komplett-Audit

Die Skripte unter [`scripts/`](../scripts/) lesen den kompletten Ist-Stand aus und schwärzen Passwörter/Tokens/Lizenzen:

```bash
scp scripts/audit-proxmox.sh admin-tsapanos@192.168.129.200:~
ssh -t admin-tsapanos@192.168.129.200 "sudo bash audit-proxmox.sh"   # Host + alle laufenden Container
scp scripts/audit-denode.sh admin-tsapanos@192.168.129.208:~
ssh -t admin-tsapanos@192.168.129.208 "bash audit-denode.sh"
```

Ergebnis liegt jeweils als `~/homelab-audit-*.txt` im Home-Verzeichnis. Vor dem Teilen trotzdem selbst auf Geheimnisse und die WAN-IP prüfen.

## Fehlersuche – erste Schritte

| Symptom | Prüfen |
|---|---|
| Keine Webseiten im LAN | AdGuard: `ping 192.168.129.210`, `nslookup example.com 192.168.129.210`; CT 102 läuft? |
| `*.tsapanos.com` geht nicht | Rewrite in AdGuard? `nginx -t` im CT 103? Zertifikat gültig (`certbot certificates`)? |
| DeNode „unreachable“ | Router-Weiterleitung 55050, UFW auf der VM, `ss -tlnp | grep 55050` |
| DeNode startet nicht | `findmnt /mnt/qnap` – ohne Mount startet der Dienst absichtlich nicht; QNAP erreichbar? |
| Fernzugriff geht nicht | CT 104 läuft? Route `192.168.128.0/23` im Tailscale-Admin freigegeben? |
