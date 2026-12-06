# Offene Punkte

[Übersicht](../README.md) · [Historie](historie.md)

Stand 06.12.2026.

## Noch zu prüfen

| Thema | Was fehlt |
|---|---|
| Router | genauer DHCP-Bereich, UPnP, IPv6-Einstellungen, aktuelle Portweiterleitungen |
| QNAP | RAID-Level, Firmware, SMART der 4 Platten, Freigaben |
| Cloudflare | öffentliche DNS-Einträge von `tsapanos.com` |
| Tailscale | Proxmox-Host und Windows tauchen in der Geräteliste des Routers nicht auf – Konto/Key-Ablauf prüfen |
| Brother | Scan-to-E-Mail-Status, genaues Modell |

## Sicherheit

| Punkt | Idee |
|---|---|
| DeNode-Lizenz steht im Startbefehl (per `ps` sichtbar) | prüfen, ob DeNode die Lizenz aus Datei/Umgebung lesen kann; sonst `/proc` mit `hidepid=invisible` mounten |
| QNAP exportiert `/Public` per NFS an alle | Export einschränken oder deaktivieren |
| IPv6-DNS vom Router umgeht AdGuard | im Router AdGuard als IPv6-DNS eintragen oder RDNSS abschalten |
| Ungenutztes Zertifikat `proxmox.tsapanos.com` | mit `certbot delete` entfernen |

## Geplant / Ideen

| Vorhaben | Status |
|---|---|
| QNAP auf eine neue IP umziehen | Idee – NFS-Mount, nginx-VHost und Export-Freigabe müssen mit |
| Brother Scan-to-Folder auf die QNAP | Ziel fehlt seit TrueNAS-Abschaltung |
| Backups (vzdump auf QNAP) | zurückgestellt |
| Monitoring (Uptime Kuma oder Checkmk, DeNode-Healthcheck mit systemd-Timer) | Idee, nicht umgesetzt |
| Immich, Paperless-ngx, Home Assistant | Ideen; RAM (~11 GiB) begrenzt |
| Lose Festplatten wieder nutzen | braucht SATA-Gehäuse/NAS; kein Budget im Moment |
| Windows-AD-Lernlab (Domäne `lab.tsapanos.com`) | geplant, isolierte Bridge `vmbr1` |
