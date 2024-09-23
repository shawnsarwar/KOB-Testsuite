# KOB-Testsuite

## Einführung

Vorab-Version der KOB-Testsuite. Dies ist die Testsuite mit welcher die Konformitätsbestätigung der gematik für EPA 3.0 erreicht werden kann. 

Momentan sind nur die verpflichtenden Tests implementiert. Die optionalen Tests sind vorhanden, aber noch nicht in einem aufgeräumten Zustand. In näherer Zukunft werden diese Tests auch in einen voll automatisierbaren Zustand gebracht, so dass automatisierbar Regressionstests durchgeführt werden können.

> **_ACHTUNG:_** Für eine ordnungsgemäße Ausführung der KOB-Testsuite dürfen nur bestimmte Dateien angepasst werden. Diese sind: 
> * `kob.yaml` (Konfiguration der Testsuite)
> * `dc-testsuite.yml` (Konfiguration des Docker-Containers)
> * `.env` (Konfiguration des Docker-Containers)
> 
> Alle übrigen Dateien dürfen nicht verändert werden!

## Setup

Die KOB-Testsuite kann entweder lokal (per maven) oder in einem Docker-Container ausgeführt werden.

### Lokal (Maven)

<<<<<<< HEAD
Die Testsuite kann lokal mit Maven ausgeführt werden. Dazu reicht ein einfaches `mvn clean install` im Root-Verzeichnis des Projekts. Um nur die Testfälle für die KOB EPA 3.0 auszuführen kann der Befehl `mvn clean install -Dcucumber.filter.tags="@KOB"` verwendet werden. Ohne diesen Filter werden alle Tests ausgeführt.
=======
Die Testsuite kann lokal mit Maven ausgeführt werden. Dazu reicht ein einfaches `mvn clean install` im Root-Verzeichnis des Projekts. Um nur die Testfälle für die KOB EPA 3.0 auszuführen kann der Befehl `mvn clean install -Dcucumber.filter.tags="@KOB"` verwendet werden.
>>>>>>> main

### Lokal (Docker)

In dieser vorab Version gibt es noch kein offiziell verfügbares Docker-Image, daher muss das Image immer frisch gebaut werden. Erst dann kann die Testsuite gestartet werden.

```bash
docker build --tag 'kob-testsuite' . && docker-compose -f dc-testsuite.yml up
```

Die Test-Ergebnisse sind dann unter `target/site/serenity/index.html` zu finden.

<<<<<<< HEAD
Die Docker-Compose Variante startet per default momentan nur die verpflichtenden KOB-Testfälle.

=======
>>>>>>> main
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

### Running the KOB-Testsuite Container in Docker

Start the testsuite container with the following command
```bash
docker-compose -f dc-testsuite.yml up
```
