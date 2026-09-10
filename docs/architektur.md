# Architektur und Betriebsprinzipien

[Zur Übersicht](../README.md) · [Inventar](inventar.md)

## Aufbau

Proxmox läuft auf einem Mini-PC. Eine NVMe ist für Proxmox vorgesehen; die genaue Ablage der virtuellen Bootdisks ist nicht dokumentiert. HDDs werden an die TrueNAS-VM durchgereicht. Das separate QNAP stellt über NFS Speicher für die Ubuntu-VM `denode` bereit. TrueNAS ist nicht mehr der Speicherlieferant des DeNet-Nodes.

Nginx und AdGuard laufen jeweils in einem eigenen LXC. Der Tailscale-Subnet-Router erschließt das LAN für Remote-Clients; seine konkrete Gastzuordnung ist noch offen. Nginx wird direkt konfiguriert, **ohne Nginx Proxy Manager**.

## Isolation und verbleibende Abhängigkeiten

Jeder unabhängige Dienst erhält eine eigene VM oder einen eigenen LXC. Insbesondere wird die denode-VM nicht als allgemeiner Docker-/Anwendungsserver verwendet. Neue Projekte wie Immich brauchen eine eigene Instanz.

Die Trennung reduziert Auswirkungen von Dienstupdates und Gastneustarts. Sie erzeugt keine Hochverfügbarkeit: Ein Proxmox-Ausfall betrifft alle dort laufenden Gäste. Ein DNS-Ausfall kann Namenszugriffe verhindern, obwohl Dienste per IP noch erreichbar sind. Ein QNAP-Ausfall betrifft den Speicherzugriff von denode. Ein TrueNAS-Ausfall verhindert das Ablegen neuer SMB-Scans.

```mermaid
flowchart TD
    PVE["Proxmox verfügbar"] --> TN["TrueNAS und SMB"]
    PVE --> DNS["AdGuard DNS"]
    PVE --> Proxy["Nginx HTTPS"]
    PVE --> Node["denode"]
    Disks["Durchgereichte HDDs"] --> TN
    QNAP["QNAP NFS"] --> Node
    TN --> Scan["Brother Netzwerk-Scan"]
    DNS --> Names["Namensbasierter Zugriff"]
    Proxy --> Names
```

Das Diagramm zeigt ausgewählte Betriebsabhängigkeiten. DNS ist beispielsweise keine Voraussetzung für einen lokalen Zugriff per IP. Für direktes Scan-to-Mail ist kein lokaler SMTP-Relay erforderlich.

## Zugang und öffentliche Erreichbarkeit

Administration erfolgt im Heimnetz beziehungsweise über den Tailscale-Zugangsweg. Als einzige öffentliche IPv4-Portweiterleitung ist der DeNet-Port 55050 belegt. HTTPS im LAN bedeutet nicht, dass der Router Port 443 aus dem Internet weiterleitet.

Der Router verwendet AdGuard als DNSv4-Server. Ob Clients unmittelbar AdGuard oder den Router als DNS-Adresse erhalten, ist nicht separat belegt. Cloudflare verwaltet die Domain `tsapanos.com`; DNS-Records, Proxy-Schalter, Zertifikatsanbieter und Erneuerungsverfahren fehlen im Detail.

## Dokumentationsprinzip

Die Ist-Konfiguration ist auf den Fachseiten festgehalten. Der [Zielstandard](zugang-und-standard.md) darf nur mit Umsetzungsbeleg auf weitere Systeme übertragen werden. [Wiederaufbau](wiederaufbau.md) und [Backupbedarf](backups.md) beschreiben einen vorgeschlagenen Ablauf und noch benötigte Grundlagen – keine bereits erfolgreich erprobte Gesamtrettung.
