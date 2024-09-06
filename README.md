# KOB-Testsuite

## Einführung

Vorab-Version der KOB-Testsuite. Dies ist die Testsuite mit welcher die Konformitätsbestätigung der gematik für EPA 3.0 erreicht werden kann. 

## Port Tabelle

| Service                | Port | Protocol |
|------------------------|------|----------|
| Tiger Testsuite        | 9000 | http     |
| Tiger-Proxy Admin Port | 9010 | http     |
| Tiger-Proxy Proxy Port | 9011 | http     |

## Setup

Die relevanten Konfigurationsoptionen sind in `.env` zu finden. Dort können sie ändern:

| Wert          | Beschreibung                                                     |
|---------------|------------------------------------------------------------------|
| PS_URL        | Die URL des Primärsystems (bzw der testdriver-API)               |
| START_BROWSER | Soll der Browser gestartet werden? (oder headless?)              |
| KOB_KVNR      | Die KVNR, welche beim Testlauf verwendet werden soll             |
| KOB_EMLTYPE   | Welcher EML-Typ soll herunter geladen werden? (pdf, fhir, xhtml) |

![kob-distribution.png](/doc/img/draw-io/kob-distribution.png)

### Running the KOB-Testsuite Container in Docker

Start the testsuite container with the following command
```bash
docker-compose -f dc-testsuite.yml up
```
