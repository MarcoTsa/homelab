# Tailscale

[Übersicht](../../README.md) · [Netzwerk](../netzwerk.md)

## Subnet Router (CT 104)

| Eigenschaft | Wert (06.12.2026) |
|---|---|
| Plattform | CT 104 `tailscale-router`, Debian 13, 1 vCPU, 512 MiB, 6 GB, `/dev/net/tun` durchgereicht |
| IP | `192.168.129.212/23` |
| Version | Tailscale 1.104.5 |
| Route | `192.168.128.0/23` (im Admin-Panel freigegeben) |
| IP-Forwarding | `net.ipv4.ip_forward=1`, `net.ipv6.conf.all.forwarding=1` |
| Exit Node | nein |
| SSH-Dienst | keiner (Verwaltung über `pct enter 104` auf Proxmox) |

Einrichtung in Kurzform (im CT):

```bash
curl -fsSL https://tailscale.com/install.sh | sh
echo 'net.ipv4.ip_forward = 1' >> /etc/sysctl.d/99-tailscale.conf
echo 'net.ipv6.conf.all.forwarding = 1' >> /etc/sysctl.d/99-tailscale.conf
sysctl -p /etc/sysctl.d/99-tailscale.conf
tailscale up --advertise-routes=192.168.128.0/23
```

Danach die Route in der Tailscale-Admin-Konsole unter *Machines → tailscale-router → Edit route settings* freigeben. Achtung: **/23**, nicht /24.

Für LXC zusätzlich in `/etc/pve/lxc/104.conf` das TUN-Device durchreichen (`dev0: /dev/net/tun`).

## Weitere Knoten

| Gerät | Rolle |
|---|---|
| Proxmox-Host `node1` | eigener Tailscale-Knoten |
| `mt-rechner` | Arbeitsplatz (CachyOS) |
| `smartphone-mt` | Handy |

## Sicherheit

- Auth-Keys, Tailnet-Name und ACL-Details gehören nicht ins Repo.
- Key-Ablauf für Server-Knoten im Admin-Panel beachten (*Disable key expiry* nur bewusst setzen).
