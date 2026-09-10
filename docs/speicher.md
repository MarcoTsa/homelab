# Speicher, Freigaben und Berechtigungen

[Zur Übersicht](../README.md) · [TrueNAS](dienste/truenas.md) · [Backups](backups.md)

## Datenwege

```mermaid
flowchart TD
    NVMe["NVMe für Proxmox"] --> PVE["Proxmox"]
    HDD["HDDs mit Passthrough"] --> TN["TrueNAS VM"]
    TN --> DS["Datasets und SMB-Freigaben"]
    Scanner["Brother"] -->|"Netzwerk-Scan"| DS
    Windows["Persönlicher SMB-Zugriff"] --> DS
    QNAP["QNAP mit vier HDDs"] -->|"NFS"| Mount["Mount in denode"]
    Mount --> Node["DeNet-Daten"]
```

Belegt sind diese Beziehungen, nicht die physischen Disk-IDs oder Datasetnamen. TrueNAS und QNAP bilden getrennte Speicherwege. Eine Replikation zwischen ihnen ist nicht dokumentiert.

## Speicherinventar

| Bereich | Bestätigt | Fehlende Rekonstruktionswerte |
|---|---|---|
| Proxmox NVMe | Für Proxmox vorgesehen | Partitionierung, Storage-IDs, Gastdisk-Ablage, Kapazität |
| TrueNAS HDDs | An VM durchgereicht | Anzahl/Größe, Zuordnung, Passthrough-Art, Poolname und VDev-Layout |
| TrueNAS Daten | Am 07.09. neu eingerichtet, zuvor alte Daten gelöscht | Namen, Mountpfade, Kompression, Quotas, Verschlüsselung |
| TrueNAS Admin-Home | Neues Dataset angelegt und dem User zugeordnet; funktioniert am 08.09. | Datasetname, Home-Pfad, Besitzer und genaue ACL |
| SMB persönlich | `truenas_mt`, kein Admin/SSH | Freigabenamen, vollständige ACL und Gruppen |
| SMB Scan | Scan-to-Netzwerkordner erfolgreich | Share-/Unterordnername, Scannerkonto, Rechte |
| QNAP | TS-431P, vier HDDs | RAID, Pool/Volume, Kapazität und SMART-Status |
| NFS auf denode | QNAP als alleiniger belegter Node-Speicher | Export, lokaler Mountpoint, NFS-Version, Optionen, UID/GID-Mapping |

## Rechtekonzept

Administration und Datenzugriff sind getrennt: `admin-tsapanos` verwaltet TrueNAS, `truenas_mt` nutzt SMB. Der Admin hat kein SMB. Der SMB-Nutzer hat keine Admin-/SSH-Rolle. Welche Identität der Brother verwendet, ist nicht überliefert.

Beim Wiederaufbau müssen sowohl SMB-Freigaberechte als auch Dateisystem-/Datasetrechte passen. Eine erfolgreiche Anmeldung allein beweist kein Schreibrecht. Kein rekursives `chmod 777` als Reparatur verwenden; es würde das dokumentierte Trennungsprinzip unterlaufen und vorhandene ACLs beschädigen können.

### Vorgeschlagene Rechteprüfung nach Restore

1. Als `truenas_mt` die persönliche Freigabe öffnen, Testdatei erstellen, lesen und – soweit für diesen Bereich vorgesehen – löschen.
2. Prüfen, dass keine Administratorfunktion oder SSH-Shell mit diesem Konto zugänglich ist.
3. Am Brother einen Testscan auslösen; Datei im erwarteten Zielordner finden und öffnen.
4. Die tatsächlichen Rechte des Scannerkontos mit dem vorgesehenen Zweck abgleichen. Eine ausschließlich schreibende Scanablage ist eine mögliche neue Entscheidung, kein belegter bisheriger Zustand.

## QNAP-NFS und denode

QNAP muss vor dem Node-Dienst verfügbar und der Export am richtigen lokalen Pfad eingehängt sein. Sonst kann eine Anwendung versehentlich in ein lokales Verzeichnis auf der VM-Bootdisk schreiben oder den Start abbrechen.

**Vorgeschlagene Diagnose auf der denode-VM, kein nachträglicher Bestandsbeleg:**

```bash
findmnt -t nfs,nfs4
df -hT
```

Für einen bekannten tatsächlichen Mountpoint:

```bash
findmnt --mountpoint /ABSOLUTER/NFS/MOUNTPOINT
```

`/ABSOLUTER/NFS/MOUNTPOINT` ist ein Platzhalter, kein historischer Pfad. Erwartet wird als Quelle der QNAP-NFS-Export. Erst danach den Node starten. `/etc/fstab` ist ein möglicher Linux-Konfigurationsort; ob hier fstab, eine systemd-Mount-Unit oder ein anderes Verfahren benutzt wurde, ist unbekannt.

**Nicht ausführen, solange Export und Optionen fehlen:** einen erfundenen Mount oder einen Ersatzdatenpfad einrichten. Ein altes TrueNAS-Mountziel ist ebenfalls nicht wieder einzusetzen.

## Poolimport und Datenverlust

Beim Ausfall der TrueNAS-Bootumgebung können Daten auf den HDDs noch vorhanden sein. Dann den bestehenden Pool importieren. **Keinen neuen Pool auf diesen HDDs erstellen, nicht formatieren und kein Wipe ausführen.** Die Löschung vom 07.09. war eine damalige Einrichtungshandlung, kein regulärer Wiederherstellungsschritt.

Sind auch die Datenplatten verloren, werden unabhängige Datensicherungen benötigt. Ein Config-Export stellt keine Nutzdaten wieder her. Der [Wiederaufbauplan](wiederaufbau.md) trennt diese Fälle.
