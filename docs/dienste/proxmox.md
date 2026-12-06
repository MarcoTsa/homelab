# Proxmox VE (`node1`)

[Übersicht](../../README.md) · [Inventar](../inventar.md) · [Betrieb](../betrieb.md)

| Eigenschaft | Wert (06.12.2026) |
|---|---|
| Version | Proxmox VE 9.3 (pve-manager 9.3.1, Kernel 7.0.14-32-pve), Debian 13 „trixie“ |
| Hostname | `node1` (`node1.lan`) |
| IP | `192.168.129.200/23` auf `vmbr0` (Bridge an `nic0`), Gateway `192.168.128.1` |
| Repositories | `pve-no-subscription`, Ceph `no-subscription`; Enterprise-Repos deaktiviert; Tailscale-Repo |
| Firewall | Proxmox-Firewall aktiv, `policy_in: DROP` auf Cluster-Ebene; Gast-NICs mit `firewall=1` |
| Zusatzdienste | Tailscale (eigener Knoten), smartd, postfix (nur lokal für Systemmails) |
| Benutzer | `root@pam`, `admin-tsapanos@pam` |

## Speicher

```text
nvme0n1  Crucial P1 500 GB
├─ p2   1 GB    /boot/efi
└─ p3   465 GB  LVM-VG "pve"
   ├─ swap   8 GB
   ├─ root  96 GB  ext4  /
   ├─ data 338 GB  LVM-thin  (Gastdisks)
   └─ frei  16 GB
```

| Storage | Typ | Inhalt |
|---|---|---|
| `local` | Verzeichnis `/var/lib/vz` | ISOs, Templates, Backups, Import |
| `local-lvm` | LVM-thin `pve/data` | VM- und CT-Disks |

NVMe-Zustand 06.12.2026: SMART PASSED, 1 % verbraucht, ~7.700 Betriebsstunden, 35 °C.

## Gäste

Siehe [Inventar](../inventar.md#gäste-auf-proxmox). DeNode startet mit `startup: up=60`, damit Netzwerk und NFS bereitstehen.

## Zugang

- WebUI: `https://192.168.129.200:8006` oder `https://proxmox.tsapanos.com` (über nginx).
- SSH: `ssh admin-tsapanos@192.168.129.200`, Root-Login per SSH ist gesperrt, Adminrechte über `sudo`.

## Wartung

```bash
sudo apt update && sudo apt full-upgrade     # nie nur "apt upgrade" auf Proxmox
pveversion
qm list; pct list
sudo pvesm status
```

Nach Kernel-Updates Neustart planen: DeNode vorher mit `qm shutdown 101` sauber stoppen; alle Gäste starten automatisch wieder.
