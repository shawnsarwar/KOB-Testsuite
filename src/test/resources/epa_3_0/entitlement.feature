@optional @epa_3_0
Feature: Test set entitlements by PS

  Scenario: Set entitlements by ps
    Given TGR clear recorded messages

    When TGR show banner "Testfall: Befugnisvergabe durch ein Primärsystem"
    # For customers who trigger the post request for a new entitlement manually via UI
    Then TGR pause test run execution with message "Bitte initiiere die Befugnisvergabe durch ein Primärsystem!"

    # For gematik who triggers set entitlement by ps via an API call
#    And TGR send POST request to "http://ps/services/epa/testdriver/api/v1/entitlements" with contentType "application/json" and multiline body:
#    """
#          {
#          "telematikId": "5-SMC-B-Testkarte-883110000117894",
#          "kvnr": "X110435031"
#          }
#         """

    ### set entitlements
    And TGR find last request to path ".*" with "$.body.decrypted.path.basicPath" matching "/epa/basic/api/v1/ps/entitlements"
        # outer request
    And TGR current request with attribute "$.method" matches "POST"
    And TGR current request with attribute "$.header.[~'accept']" matches "application/octet-stream"
    And TGR current request with attribute "$.header.[~'content-type']" matches "application/octet-stream"
    And TGR current request with attribute "$.header.['VAU-nonPU-Tracing']" matches ".* .*"
    # inner request
    And TGR current request with attribute "$.body.decrypted.method" matches "POST"
    And TGR current request with attribute "$.body.decrypted.header.[~'accept']" matches "application/json"
    And TGR current request with attribute "$.body.decrypted.header.['x-useragent']" matches ".*"
    And TGR current request with attribute "$.body.decrypted.header.['x-insurantid']" matches ".*"
    And TGR current request at "$.body.decrypted.body" matches as JSON:
    """
      {
        "jwt" : "${json-unit.ignore}"
      }
    """

    And TGR current request at "$.body.decrypted.body.jwt.content.header" matches as JSON:
    """
    {
      "typ" : "${json-unit.ignore}",
      "x5c" : "${json-unit.ignore}",
      "alg" : "${json-unit.ignore}"
    }
    """

    And TGR current request at "$.body.decrypted.body.jwt.content.body" matches as JSON:
    """
      {
        "iat" : "[\\d]*",
        "exp" : "[\\d]*",
        "auditEvidence" : "${json-unit.ignore}"
      }
      """

    And TGR current request contains node "$.body.decrypted.body.jwt.content.signature"
    # And TGR current request with attribute "$.body.decrypted.body.jwt.content.signature" matches "true"


   # outer response
    And TGR current response with attribute "$.header.[~'content-type']" matches "application/octet-stream"
    And TGR current response with attribute "$.responseCode" matches "200"

    # inner response
    And TGR current response with attribute "$.body.decrypted.responseCode" matches "201"
    And TGR current response with attribute "$.body.decrypted.reasonPhrase" matches "Created"
    And TGR current response with attribute "$.body.decrypted.header.[~'content-type']" matches "application/json"
    And TGR current response at "$.body.decrypted.body" matches as JSON:
    """
    {
      "validTo" : "${json-unit.ignore}"
    }
    """
