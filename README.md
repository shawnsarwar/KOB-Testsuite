<img width="250" height="47" src="doc/Gematik_Logo_Flag_With_Background.png" />

# KOB-Testsuite

## Einführung

Vorab-Version der KOB-Testsuite. Dies ist die Testsuite mit welcher die Konformitätsbestätigung der gematik für EPA 3.0 erreicht werden kann. 

Momentan sind nur die verpflichtenden Tests implementiert. Die optionalen Tests sind vorhanden, aber noch nicht in einem aufgeräumten Zustand. In näherer Zukunft werden diese Tests auch in einen voll automatisierbaren Zustand gebracht, sodass automatisierbar Regressionstests durchgeführt werden können.

> **_ACHTUNG:_** Für eine ordnungsgemäße Ausführung der KOB-Testsuite dürfen nur bestimmte Dateien angepasst werden. Diese sind: 
> * `kob.yaml` (Konfiguration der Testsuite)
> * `dc-testsuite.yml` (Konfiguration des Docker-Containers)
> * `.env` (Konfiguration des Docker-Containers)
> 
> Alle übrigen Dateien dürfen nicht verändert werden!

## Setup

Die KOB-Testsuite kann entweder lokal (per maven) oder in einem Docker-Container ausgeführt werden.

### Lokal (Maven)

Die Testsuite kann lokal mit Maven ausgeführt werden. Dazu reicht ein einfaches `mvn clean install` im Root-Verzeichnis des Projekts. Um nur die Testfälle für die KOB EPA 3.0 auszuführen kann der Befehl `mvn clean install -Dcucumber.filter.tags="@KOB"` verwendet werden. Ohne diesen Filter werden alle Tests ausgeführt.

### Lokal (Docker)

In dieser vorab Version gibt es noch kein offiziell verfügbares Docker-Image, daher muss das Image immer frisch gebaut werden. Erst dann kann die Testsuite gestartet werden.

```bash
docker build --tag 'kob-testsuite' . && docker-compose -f dc-testsuite.yml up
```

Die Test-Ergebnisse sind dann unter `target/site/serenity/index.html` zu finden.

Die Docker-Compose Variante startet per Default momentan nur die verpflichtenden KOB-Testfälle.

> **_Hinweis:_**  Die Docker-Compose Datei sowie die .env-Datei können angepasst werden, um die Testsuite zu konfigurieren.

## Port Tabelle

| Service                | Port | Protocol |
|------------------------|------|----------|
| Tiger Testsuite        | 9000 | http     |
| Tiger-Proxy Admin Port | 9010 | http     |
| Tiger-Proxy Proxy Port | 9011 | http     |

## Konfiguration

Die relevanten Konfigurationsoptionen sind in `kob.yaml` zu finden. Sie sind dort beschrieben und können angepasst werden.

![kob-distribution.png](/doc/img/draw-io/kob-distribution.png)

### TLS Konfiguration

Der Tiger-Proxy verwendet intern das unter ca.p12 befindliche Zertifikat zum Ausstellen von TLS-Zertifikaten. Entsprechend muss dieses Zertifikat im Truststore des Primärsystems eingepflegt werden.

## License

Copyright [Jahr] gematik GmbH

Licensed under the Apache License, Version 2.0 (the "License"); you may not use this file except in compliance with the License.

See the [LICENSE](./LICENSE) for the specific language governing permissions and limitations under the License.

Unless required by applicable law the software is provided "as is" without warranty of any kind, either express or implied, including, but not limited to, the warranties of fitness for a particular purpose, merchantability, and/or non-infringement. The authors or copyright holders shall not be liable in any manner whatsoever for any damages or other claims arising from, out of or in connection with the software or the use or other dealings with the software, whether in an action of contract, tort, or otherwise.

The software is the result of research and development activities, therefore not necessarily quality assured and without the character of a liable product. For this reason, gematik does not provide any support or other user assistance (unless otherwise stated in individual cases and without justification of a legal obligation). Furthermore, there is no claim to further development and adaptation of the results to a more current state of the art.

Gematik may remove published results temporarily or permanently from the place of publication at any time without prior notice or justification.