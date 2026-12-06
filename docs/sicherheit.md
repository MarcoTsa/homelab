# Sicherheit und Härtung

[Übersicht](../README.md) · [Netzwerk](netzwerk.md)

Stand 06.12.2026, live geprüft.

## SSH

| System | Root-Login | Passwort-Login | Key-Login | Erreichbar aus |
|---|---|---|---|---|
| Proxmox `node1` | aus | aus | ja | LAN, Tailnet |
| DeNode | aus | aus | ja | nur LAN (UFW) |
| AdGuard | aus | aus | ja | nur LAN (UFW) |
| nginx | aus | aus | ja | nur LAN (UFW) |
| Tailscale-Router | – | – | – | kein SSH-Dienst |

- Admin-Benutzer überall: `admin-tsapanos` mit `sudo` (Passwort nötig).
- Auf Proxmox steht `PermitRootLogin no` in `/etc/ssh/sshd_config.d/00-hardening.conf` (die Hauptdatei sagt noch `yes`, die Drop-in-Datei gewinnt).
- **SSH-Keys** liegen im **Bitwarden-SSH-Agent** (je ein Key pro System). Am Client zeigt `SSH_AUTH_SOCK` auf den Bitwarden-Socket; unter Windows nutzt OpenSSH den Agent direkt.

## Firewalls

| Ebene | Stand |
|---|---|
| Router | Firewall „Medium“, DMZ aus, nur TCP 55050 weitergeleitet |
| Proxmox | Proxmox-Firewall an, `policy_in: DROP`; Gast-NICs mit `firewall=1` |
| DeNode | UFW: 22 aus LAN, 55050 von überall |
| AdGuard | UFW: 22/53/80 aus LAN |
| nginx | UFW: 80/443 überall, 22 aus LAN |
| Tailscale-Router | nur Tailscale-eigene nftables-Regeln |

## Updates

| System | Automatische Sicherheitsupdates |
|---|---|
| Proxmox | nein (bewusst manuell) |
| DeNode | `unattended-upgrades` an |
| AdGuard, nginx | `unattended-upgrades` an |
| Tailscale-Router | `unattended-upgrades` seit 06.12.2026 |

## Geheimnisse – wo sie liegen (nicht im Repo)

| Geheimnis | Ablage |
|---|---|
| SSH-Keys, Passwörter | Bitwarden |
| Cloudflare-API-Token | nginx-CT `/root/.secrets/cloudflare.ini` (600) |
| DeNode-Lizenz | `denode.service` auf der VM |
| Tailscale-Auth | Tailscale-Konto |

## Bekannte Schwächen

Siehe [Offene Punkte](offene-punkte.md#sicherheit).
