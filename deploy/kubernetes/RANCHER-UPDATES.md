# Leitweb in Rancher aktualisieren

Wer die Einstellungen im Rancher-Formular pflegt, kann Rancher regelmäßig
nach neuen Chart-Versionen suchen lassen und jedes Upgrade selbst freigeben.
Für automatische Rollouts mit Fleet liegen die maßgeblichen Einstellungen in Git.
Pro Helm-Release nur einen der beiden Wege verwenden.

## Automatisch prüfen und im Formular aktualisieren

Ab Rancher 2.10 aktualisiert Rancher den Katalog standardmäßig stündlich.
Für eine Prüfung alle 15 Minuten im **Zielcluster** wie folgt vorgehen.

1. **Apps → Repositories → leitweb → ⋮ → Edit YAML** öffnen.
2. Unter dem vorhandenen `spec` den Eintrag `refreshInterval: 900` setzen
   und speichern. Die Einheit ist Sekunden. Für ein neues Repository steht
   ein [vollständiges Beispiel](rancher/clusterrepo.example.yaml) bereit.
3. Für eine sofortige Prüfung **⋮ → Refresh** wählen und auf **Active** warten.
4. Unter **Apps → Installed Apps** die Spalte **Upgradable** prüfen.
   Bei einem Angebot für Leitweb über **⋮ → Upgrade** das Repository
   `leitweb` und die gewünschte Version auswählen. Rancher kann auch
   gleichnamige Charts anderer Repositories berücksichtigen.
5. Die bisherigen Werte mit dem Formular und dem YAML-Editor abgleichen.
   Insbesondere Ressourcenname, Secret, PVC, Image-Tags und Node-Selektoren
   prüfen. Vor Datenmigrationen die Datenbank sichern. Upgrade starten und
   unter **Apps → Recent Operations** sowie in den Pod-Logs kontrollieren.

Das Intervall gehört zum Rancher-Objekt `ClusterRepo`. Es lässt sich daher
bereits vor der Installation einstellen. Ein Refresh ändert keine laufenden Pods.
Bei einer vorhandenen externen Helm-Installation zuerst Release und Namespace
prüfen. Keine zweite Instanz mit denselben Ressourcen anlegen.

## Wann ist ein Update sichtbar?

- **Chart** – Für jede neue Version im Katalog `version` in
  [Chart.yaml](helm/leitweb/Chart.yaml) erhöhen. Eine Änderung von
  `appVersion` allein genügt nicht.
- **Container** – Der [Image-Workflow](../../.github/workflows/container-images.yml)
  veröffentlicht für passende Änderungen auf `main` unter anderem Tags wie
  `sha-abcdef1`. Das aktualisiert weder das Chart noch die installierten Werte.
  Nach erfolgreichem Build den veröffentlichten Tag für `images.api.tag`
  bzw. `images.qgis.tag` im Formular setzen oder für Fleet in Git übernehmen.
  Ein neues Image unter `latest` löst allein keinen Pod-Rollout aus.
- **Beispiel** – Das Upgrade auf Chart 0.3.3 ergänzt das Formular.
  Die im POC festgelegten API- und QGIS-Tags bleiben unverändert.

## Optional automatisch mit Fleet ausrollen

Für eine neue, von Fleet verwaltete POC-Installation zuerst Namespace,
Secret und Node-Labels gemäß [POC-Anleitung](RANCHER-POC.md) einrichten.
Den dortigen Helm-Installationsschritt auslassen. Bei einem vorhandenen
Release zuerst Werte und Daten sichern und die Übernahme separat planen.
Ein identischer Release-Name allein gewährleistet keine Übernahme.

1. Auf dem überwachten Git-Branch im Verzeichnis
   `deploy/kubernetes/helm/leitweb/` neben `Chart.yaml` eine Datei
   `fleet.yaml` mit folgendem Inhalt einchecken. Die referenzierten
   HTTP-Werte gelten nur für den privaten Testcluster.

   ```yaml
   defaultNamespace: leitweb
   helm:
     releaseName: leitweb
     valuesFiles:
       - values-rancher-poc.yaml
   ```

2. In Rancher **Continuous Delivery → Git Repos** im passenden Workspace
   öffnen. Als Repository `https://github.com/thilob/Leitweb.git` und als
   Branch den Branch mit der Datei auswählen. Für direkte Rollouts von
   `main` muss die Datei dort vorliegen.
3. Nur den Pfad `deploy/kubernetes/helm/leitweb` und ausdrücklich den
   vorgesehenen Zielcluster auswählen. So bleiben die separaten Manifeste
   in `plain` außerhalb des Rollouts. Für eine Prüfung alle fünf Minuten
   im Fleet-`GitRepo` unter `spec` den Wert `pollingInterval: 5m` setzen.
4. Den Status des Bundles und die Pods im Namespace `leitweb` prüfen.
   Künftige Änderungen an Chart und verwendeten Werten, etwa einen neuen
   SHA-Tag, über einen geprüften Merge freigeben. Fleet übernimmt die
   Änderungen automatisch. Ein Git-Revert kann die vorherigen Werte
   wiederherstellen, macht aber keine Datenbankmigration rückgängig.

Das Beispiel ist bewusst nur dokumentiert. Das Hinzufügen des App-Repositories
aktiviert keine Fleet-Verwaltung.

## Referenzen

- [Rancher – Katalog, Prüfintervall und Upgrades](https://ranchermanager.docs.rancher.com/how-to-guides/new-user-guides/helm-charts-in-rancher/)
- [Fleet – GitRepo und Prüfintervall](https://fleet.rancher.io/reference/ref-gitrepo)
- [Fleet – Helm-Einstellungen in fleet.yaml](https://fleet.rancher.io/reference/ref-fleet-yaml)
