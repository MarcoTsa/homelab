# DeNode (DeNet-Datakeeper)

[Übersicht](../../README.md) · [QNAP](qnap.md) · [Betrieb](../betrieb.md)

Dezentraler Storage-Knoten im DeNet-Netzwerk; Aktivität ist auf der peaq-Chain nachvollziehbar.

| Eigenschaft | Wert (06.12.2026) |
|---|---|
| Plattform | VM 101 auf Proxmox, 4 vCPU, 4 GiB RAM, 32 GB Disk, qemu-guest-agent aktiv |
| OS | Ubuntu 26.04.1 LTS (Kernel 7.0.0-44) |
| IP | `192.168.129.208/23`, DNS AdGuard |
| Version | **DeNode v4.1.4** (seit 05.11.2026) |
| Datakeeper | Nr. 814, Wallet `0xE6Df64b9566eC163c661c0020d83D79F78b8DCBB` ([Subscan](https://peaq.subscan.io/account/0xE6Df64b9566eC163c661c0020d83D79F78b8DCBB?tab=transaction)) |
| Installation | Binary `/home/admin-tsapanos/denet/denode`, **kein Docker** |
| Dienst | `denode.service` (systemd), läuft als `admin-tsapanos` |
| Port | TCP 55050, im Router an diese VM weitergeleitet |
| Speicher | QNAP per NFSv4.1 unter `/mnt/qnap`, Daten in `/mnt/qnap/denode_storage` |

## systemd-Unit

`/etc/systemd/system/denode.service` (Lizenz geschwärzt):

```ini
[Unit]
Description=DeNet DeNode
Wants=network-online.target
After=network-online.target remote-fs.target
RequiresMountsFor=/mnt/qnap/denode_storage

[Service]
Type=simple
User=admin-tsapanos
Group=admin-tsapanos
WorkingDirectory=/home/admin-tsapanos/denet
EnvironmentFile=/etc/denode.env
ExecStart=/home/admin-tsapanos/denet/denode --address 0xE6Df64b9566eC163c661c0020d83D79F78b8DCBB --license <LIZENZ>
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

`RequiresMountsFor` sorgt dafür, dass DeNode erst startet, wenn der QNAP-Mount da ist, und nie versehentlich auf die lokale VM-Disk schreibt.

## NFS-Mount

`/etc/fstab`:

```text
192.168.129.124:/QNAP /mnt/qnap nfs defaults,vers=4.1,_netdev,nofail,x-systemd.automount 0 0
```

## Update der Binary

1. Neue offizielle `denode-linux-amd64` aus den DeNet-Releases laden.
2. `sudo systemctl stop denode.service`
3. `cp ~/denet/denode ~/denet/denode-backup-$(date +%Y%m%d)`
4. Neue Binary nach `~/denet/denode` kopieren, `chmod +x ~/denet/denode`
5. `sudo systemctl start denode.service`
6. Prüfen: `systemctl status denode.service`, `journalctl -u denode.service -n 50 --no-pager` → „Status: RUNNING“, „Version: v…“, „Denode URL … reachable“

Rollback: gesicherte Binary zurückkopieren und Dienst neu starten. Unit, Lizenz, Wallet und Storage bei Updates nicht anfassen.

## Prüfen

```bash
systemctl status denode.service
journalctl -u denode.service -n 80 --no-pager
findmnt /mnt/qnap
df -h /mnt/qnap
```

Im Log zeigen „Replication Summary“, „Datakeeper 814 Status: RUNNING“ und „Denode URL … Status: reachable“, dass der Knoten arbeitet. Nur „Prozess läuft“ reicht als Gesundheitsnachweis nicht.

## Sicherheit

- UFW: SSH nur aus dem LAN, 55050 offen.
- SSH nur per Key, kein Root-Login.
- Bekannte Schwäche: Die Lizenz steht im Startbefehl und ist für lokale Benutzer per `ps` sichtbar (siehe [Offene Punkte](../offene-punkte.md)).
