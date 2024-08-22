# kob-testsuite

## Port Tabelle

| Service                | Port | Protocol |
|------------------------|------|----------|
| Tiger Testsuite        | 9000 | http     |
| Tiger-Proxy Admin Port | 9010 | http     |
| Tiger-Proxy Proxy Port | 9011 | http     |

## Setup

![kob-distribution.png](/doc/img/draw-io/kob-distribution.png)

## KOB-Testsuite

The KOB-Testsuite is a test suite to verify specific functionality... TODO

### Running the KOB-Testsuite Container in Docker

Start the testsuite container with the following command
```bash
docker-compose -f dc-testsuite.yml up
```