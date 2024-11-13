# language: de
@KOB @MANDATORY @EPA_3_0
Funktion: KOB Testsuite for EPA 3.0

  # Testfall: EML Download.
  # Aktenlokalisierung, VAU Handshake, User Session, Entitlement auf der Akte und das Einstellen von E-Rezepten sind nicht im Scope dieses Tests.
  # Das Format des Downloads kann frei gewählt werde (siehe kob.yaml)
  # Der Download wird entweder über die Testtreiber-API oder manuell über die UI getriggert (siehe kob.yaml)
  # Der Screenshot wird in TITUS separat hochgeladen und händisch von der gematik überprüft. Er soll die Anzeige des EML in der UI demonstrieren
  Szenario: Download EML
    # Bereite Testumgebung vor
    Gegeben sei TGR lösche aufgezeichnete Nachrichten
    Und TGR lösche die benutzerdefinierte Fehlermeldung

    # Wir triggern den Download der eML in dem konfigurierten Format
    Wenn KOB downloade die EML für die KVNR "${kob.kvnr}" im Format "${kob.emlType}"

    # Wir überprüfen noch den Verkehr des Downloads selbst. Dazu müssen wir zunächst die Abfrage zum Auslösen des Downloads finden
    Dann TGR die Fehlermeldung wird gesetzt auf: "Eine EML-Download Nachricht konnte nicht gefunden werden!"
    Und TGR finde die letzte Anfrage mit Pfad ".*" und Knoten "$.body.decrypted.path.basicPath" der mit "/epa/medication/.*" übereinstimmt

    # Nun prüfen wir die Struktur der Anfrage
    Und TGR die Fehlermeldung wird gesetzt auf: "Der äußere Request des EML Downloads ist nicht korrekt"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.method" überein mit "POST"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.header.[~'accept']" überein mit ".*application/octet-stream.*"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.header.[~'content-type']" überein mit "application/octet-stream"

    # Und nun die Struktur der inneren Anfrage (der VAU-verschlüsselte HTTP-Request)
    Und TGR die Fehlermeldung wird gesetzt auf: "Der innere Request des EML Downloads ist nicht korrekt"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.body.decrypted.method" überein mit "GET"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.body.decrypted.header.[~'accept']" überein mit ".*/.*"

    # Nun prüfen wir die Antwort des Downloads. Damit stellen wir sicher, dass der Server die Anfrage korrekt verstanden hat
    Und TGR die Fehlermeldung wird gesetzt auf: "Die äußere Response des EML Downloads ist nicht korrekt"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.header.[~'content-type']" überein mit "application/octet-stream"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.responseCode" überein mit "200"

    # Als letztes prüfen wir die Struktur der inneren Antwort (der VAU-verschlüsselte HTTP-Response)
    Und TGR die Fehlermeldung wird gesetzt auf: "Die innere Response des EML Downloads ist nicht korrekt"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.header.[~'content-type']" überein mit "application/.*"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.responseCode" überein mit "200"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.body" überein mit ".*"
