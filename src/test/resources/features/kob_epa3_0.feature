@kob
Feature: KOB Testsuite for EPA 3.0

  Scenario: Download EML
    Given TGR clear recorded messages
    And KOB reset EPA sessions of Primärsystem
    And KOB insert EGK card with KVNR "${kob.kvnr}"
    When KOB download EML for KVNR "${kob.kvnr}" as "${kob.emlType}"
    When KOB save screenshot of last action to "target/screenshots/eml_${kob.emlType}.png"

    And TGR find last request to path ".*" with "$.body.decrypted.path.basicPath" matching "/epa/medication/render/v1/eml/.*"

    # outer request
    And TGR current request with attribute "$.method" matches "POST"
    And TGR current request with attribute "$.header.[~'accept']" matches "application/octet-stream"
    And TGR current request with attribute "$.header.[~'content-type']" matches "application/octet-stream"
    And TGR current request with attribute "$.header.['VAU-nonPU-Tracing']" matches ".* .*"

    # inner request
    And TGR current request with attribute "$.body.decrypted.method" matches "GET"
    And TGR current request with attribute "$.body.decrypted.header.[~'accept']" matches "*/*"

    # outer response
    And TGR current response with attribute "$.header.[~'content-type']" matches "application/octet-stream"
    And TGR current response with attribute "$.responseCode" matches "200"

    # inner response
    And TGR current response with attribute "$.body.decrypted.header.[~'content-type']" matches "application/pdf"
    And TGR current response with attribute "$.body.decrypted.body" matches "*.*"
