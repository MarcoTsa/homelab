# nginx Reverse Proxy

[Übersicht](../../README.md) · [Netzwerk](../netzwerk.md)

Bewusst **handkonfiguriertes nginx** (kein Nginx Proxy Manager), um die Konfiguration zu verstehen.

| Eigenschaft | Wert (06.12.2026) |
|---|---|
| Plattform | CT 103, Debian 13, 1 vCPU, 512 MiB, 8 GB |
| IP | `192.168.129.211/23` |
| Version | nginx 1.26.3, Certbot 4.0.0 |
| TLS | TLS 1.2/1.3, `server_tokens off` |

## VHosts

Alle in `/etc/nginx/sites-available/`, verlinkt nach `sites-enabled/`. Port 80 leitet immer auf HTTPS um.

| Name | Ziel | Datei |
|---|---|---|
| `proxmox.tsapanos.com` | `https://192.168.129.200:8006` | `proxmox.conf` |
| `qnap.tsapanos.com` | `https://192.168.129.124` | `qnap.conf` |
| `adguard.tsapanos.com` | `http://192.168.129.210` | `adguard.conf` |

Muster eines VHosts:

```nginx
server {
    listen 80;
    server_name proxmox.tsapanos.com;
    return 301 https://$host$request_uri;
}
server {
    listen 443 ssl;
    server_name proxmox.tsapanos.com;
    ssl_certificate     /etc/letsencrypt/live/tsapanos.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/tsapanos.com/privkey.pem;
    location / {
        proxy_pass https://192.168.129.200:8006;
        proxy_ssl_verify off;                 # Proxmox hat ein selbstsigniertes Zertifikat
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto https;
        proxy_set_header Upgrade $http_upgrade;     # WebSocket für noVNC/Shell
        proxy_set_header Connection "upgrade";
        proxy_read_timeout 3600;
        proxy_send_timeout 3600;
    }
}
```

Beim QNAP-VHost zusätzlich `proxy_redirect https://192.168.129.124/ https://qnap.tsapanos.com/;`, damit Weiterleitungen der QNAP nicht auf die IP springen.

## Zertifikate

| Zertifikat | Domains | Verwendung |
|---|---|---|
| `tsapanos.com` | `tsapanos.com`, `*.tsapanos.com` | alle VHosts |
| `proxmox.tsapanos.com` | `proxmox.tsapanos.com` | ungenutzt (Altlast) |

Erneuerung: Certbot mit Plugin `dns-cloudflare`, ECDSA, 60 s Propagation, automatisch über `certbot.timer`. Die Cloudflare-API-Zugangsdaten liegen in `/root/.secrets/cloudflare.ini` (Rechte 600, **nie ins Repo**).

Neues Wildcard-Zertifikat von Hand (Beispiel):

```bash
certbot certonly --dns-cloudflare \
  --dns-cloudflare-credentials /root/.secrets/cloudflare.ini \
  --dns-cloudflare-propagation-seconds 60 \
  --key-type ecdsa -d tsapanos.com -d '*.tsapanos.com'
```

## Neuen Dienst veröffentlichen

1. VHost-Datei nach obigem Muster in `sites-available/` anlegen, nach `sites-enabled/` verlinken.
2. `nginx -t && systemctl reload nginx`
3. In AdGuard einen Rewrite `name.tsapanos.com → 192.168.129.211` anlegen.

## Firewall

UFW: 80/443 von überall (es gibt keine Router-Weiterleitung, also nur LAN/Tailnet), 22 nur aus dem LAN.
