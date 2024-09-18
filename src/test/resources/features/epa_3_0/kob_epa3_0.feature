# language: de
@KOB @MANDATORY @EPA_3_0
Funktion: KOB Testsuite for EPA 3.0

  Szenario: Download EML
    Gegeben sei TGR lösche aufgezeichnete Nachrichten
    Und TGR lösche die benutzerdefinierte Fehlermeldung
    Und KOB setze alle EPA sessions des Primärsystems zurück
    Und KOB stecke EGK mit der KVNR "${kob.kvnr}"

    Wenn KOB downloade die EML für die KVNR "${kob.kvnr}" im Format "${kob.emlType}"
    Und KOB speichere einen Screenshot der letzten Aktion in der Datei "target/screenshots/eml_${kob.emlType}.png"

    Dann TGR die benutzerdefinierte Fehlermeldung ist auf "Could not find EML download message" gesetzt
    Und TGR finde die letzte Anfrage mit Pfad ".*" und Knoten "$.body.decrypted.path.basicPath" der mit "/epa/medication/render/v1/eml/.*" übereinstimmt

    Und TGR die benutzerdefinierte Fehlermeldung ist auf "Der äußere Request des EML Downloads ist nicht korrekt" gesetzt
    Und TGR prüfe aktueller Request stimmt im Knoten "$.method" überein mit "POST"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.header.[~'accept']" überein mit "application/octet-stream"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.header.[~'content-type']" überein mit "application/octet-stream"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.header.[~'VAU-nonPU-Tracing']" überein mit ".* .*"

    Und TGR die benutzerdefinierte Fehlermeldung ist auf "Der innere Request des EML Downloads ist nicht korrekt" gesetzt
    Und TGR prüfe aktueller Request stimmt im Knoten "$.body.decrypted.method" überein mit "GET"
    Und TGR prüfe aktueller Request stimmt im Knoten "$.body.decrypted.header.[~'accept']" überein mit ".*/.*"

    Und TGR die benutzerdefinierte Fehlermeldung ist auf "Die äußere Response des EML Downloads ist nicht korrekt" gesetzt
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.header.[~'content-type']" überein mit "application/octet-stream"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.responseCode" überein mit "200"

    Und TGR die benutzerdefinierte Fehlermeldung ist auf "Die innere Response des EML Downloads ist nicht korrekt" gesetzt
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.header.[~'content-type']" überein mit "application/pdf"
    Und TGR prüfe aktuelle Antwort stimmt im Knoten "$.body.decrypted.body" überein mit ".*"
