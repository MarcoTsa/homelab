# Backup und Wiederaufbau

[Übersicht](../README.md) · [Offene Punkte](offene-punkte.md)

## Stand

**Es gibt derzeit keine Backups** (keine vzdump-Jobs, kein Proxmox Backup Server). Das ist eine bewusste Entscheidung vom 06.12.2026: Die Dienste sind klein und mit dieser Doku neu aufsetzbar; die DeNode-Daten sind im DeNet-Netz repliziert.

## Was man für einen Wiederaufbau braucht

| Baustein | Quelle |
|---|---|
| Netz- und Gastkonfiguration | diese Doku ([Inventar](inventar.md), [Proxmox](dienste/proxmox.md)) |
| nginx-VHosts | [nginx](dienste/nginx.md) |
| AdGuard-Einstellungen und Rewrites | [AdGuard](dienste/adguard.md) |
| DeNode-Unit und fstab | [DeNode](dienste/denode.md) |
| Lizenz, Wallet-Zugang, Cloudflare-Token, SSH-Keys | Bitwarden (privat) |

## Reihenfolge nach Totalausfall des Hosts

1. Proxmox VE installieren: Hostname `node1`, IP `192.168.129.200/23`, Gateway `192.168.128.1`.
2. Repos auf `pve-no-subscription` umstellen, `apt full-upgrade`.
3. **AdGuard** (CT 102, `.210/23`) zuerst – sonst hat das LAN kein DNS.
4. **Tailscale-Router** (CT 104, `.212/23`) für Fernzugriff.
5. **nginx** (CT 103, `.211/23`), Zertifikat per DNS-01 neu ausstellen.
6. **DeNode** (VM 101, `.208/23`): Ubuntu LTS, fstab-Eintrag, Binary, Unit, Lizenz aus Bitwarden. Die vorhandenen Daten auf der QNAP (`denode_storage`) weiterverwenden.
7. Router prüfen: Weiterleitung TCP 55050 → `.208`, DNS → `.210`.

## Empfehlung für später

Mindestens ein wöchentlicher vzdump-Job (Modus *snapshot*, zstd) der vier Gäste auf eine eigene QNAP-Freigabe. Platzbedarf grob 10–20 GB pro Generation.
