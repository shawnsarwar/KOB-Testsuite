Feature: Test Tiger BDD

  Scenario: Test show HTML
    Given TGR clear recorded messages
    When TGR show banner "Testfall: Lade eML als PDF/A Dokument"
    # For customers who trigger the eML manually via UI
    # Then TGR pause test run execution with message "Bitte lade eML als PDF/A!"
    # For gematik to trigger eML as PDF/A
    Then TGR send empty GET request to "http://ps/services/medication/render/eml/pdf?recordId=Z1234567891"

    And TGR find last request to path ".*" with "$.body.decrypted.path.basicPath" matching "/epa/medication/render/v1/eml/pdf"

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



