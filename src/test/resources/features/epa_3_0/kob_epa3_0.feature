# language: de
@KOB @EPA_3_0
Funktion: KOB Testsuite for EPA 3.0

  # Testfall: EML Download.
  # Aktenlokalisierung, VAU Handshake, User Session, Entitlement auf der Akte und das Einstellen von E-Rezepten sind nicht im Scope dieses Tests.
  # Das Format des Downloads kann frei gewählt werde (siehe kob.yaml)
  # Der Download wird entweder über die Testtreiber-API oder manuell über die UI getriggert (siehe kob.yaml)
  # Der Screenshot wird in TITUS separat hochgeladen und händisch von der gematik überprüft. Er soll die Anzeige des EML in der UI demonstrieren
  @Optional @IBM
  Szenariogrundriss: Download EML IBM
    # Bereite Testumgebung vor
    Gegeben sei TGR lösche aufgezeichnete Nachrichten
    Und TGR lösche die benutzerdefinierte Fehlermeldung

    # Wir triggern den Download der eML in dem konfigurierten Format
    Wenn KOB lade die EML für die KVNR "<kvnr>" im Format "<emlType>" von dem Aktensystem "<as>" herunter

    # Wir überprüfen noch den Verkehr des Downloads selbst. Dazu müssen wir zunächst die Abfrage zum Auslösen des Downloads finden
    Und TGR finde die letzte Anfrage mit Pfad ".*" und Knoten "$.body.decrypted.path.basicPath" der mit "/epa/medication/.*" übereinstimmt

    # Nun prüfen wir die Struktur der Anfrage
    Dann TGR prüfe aktueller Request stimmt im Knoten "$.method" überein mit "POST"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.header.[~'content-type']" überein mit "application/octet-stream"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.header.[~'host']" überein mit "<fqdn>.*"

    # Und nun die Struktur der inneren Anfrage (der VAU-verschlüsselte HTTP-Request)
    Und TGR prüfe aktueller Request stimmt im Knoten "$.body.decrypted.method" überein mit "GET"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.body.decrypted.header.['x-insurantid']" überein mit "<kvnr>"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.body.decrypted.header.['x-useragent']" überein mit "^[a-zA-Z0-9\-]{1,20}\/[a-zA-Z0-9\-\.]{1,15}$"

    # Nun prüfen wir die Antwort des Downloads. Damit stellen wir sicher, dass der Server die Anfrage korrekt verstanden hat
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.header.[~'content-type']" überein mit "application/octet-stream"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.responseCode" überein mit "200"

    # Als letztes prüfen wir die Struktur der inneren Antwort (der VAU-verschlüsselte HTTP-Response)
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.header.[~'content-type']" überein mit "application/.*"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.responseCode" überein mit "200"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.body" überein mit ".*"

    Und TGR setze globale Variable "exec" auf "doneIBM"

    Beispiele:
      | kvnr | emlType | as | fqdn |
      | ${kob.kvnrIBM} | ${kob.emlType} | IBM | epa-as-1.dev.epa4all.de |

  @Optional @RISE
  Szenariogrundriss: Download EML RISE
    # Bereite Testumgebung vor
    Gegeben sei TGR lösche aufgezeichnete Nachrichten
    Und TGR lösche die benutzerdefinierte Fehlermeldung

    # Wir triggern den Download der eML in dem konfigurierten Format
    Wenn KOB lade die EML für die KVNR "<kvnr>" im Format "<emlType>" von dem Aktensystem "<as>" herunter

    # Wir überprüfen noch den Verkehr des Downloads selbst. Dazu müssen wir zunächst die Abfrage zum Auslösen des Downloads finden
    Und TGR finde die letzte Anfrage mit Pfad ".*" und Knoten "$.body.decrypted.path.basicPath" der mit "/epa/medication/.*" übereinstimmt

    # Nun prüfen wir die Struktur der Anfrage
    Dann TGR prüfe aktueller Request stimmt im Knoten "$.method" überein mit "POST"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.header.[~'content-type']" überein mit "application/octet-stream"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.header.[~'host']" überein mit "<fqdn>.*"

    # Und nun die Struktur der inneren Anfrage (der VAU-verschlüsselte HTTP-Request)
    Und TGR prüfe aktueller Request stimmt im Knoten "$.body.decrypted.method" überein mit "GET"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.body.decrypted.header.['x-insurantid']" überein mit "<kvnr>"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.body.decrypted.header.['x-useragent']" überein mit "^[a-zA-Z0-9\-]{1,20}\/[a-zA-Z0-9\-\.]{1,15}$"

    # Nun prüfen wir die Antwort des Downloads. Damit stellen wir sicher, dass der Server die Anfrage korrekt verstanden hat
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.header.[~'content-type']" überein mit "application/octet-stream"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.responseCode" überein mit "200"

    # Als letztes prüfen wir die Struktur der inneren Antwort (der VAU-verschlüsselte HTTP-Response)
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.header.[~'content-type']" überein mit "application/.*"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.responseCode" überein mit "200"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.body" überein mit ".*"

    Und TGR setze globale Variable "exec" auf "doneRISE"

    Beispiele:
      | kvnr | emlType | as | fqdn |
      | ${kob.kvnrRISE} | ${kob.emlType} | RISE | epa-as-2.dev.epa4all.de |

    @Mandatory @IBM @RISE
    Szenario: Ausführungsüberprüfung
      Gegeben sei TGR prüfe das "${exec}" mit "(doneIBM|doneRISE)" überein stimmt
