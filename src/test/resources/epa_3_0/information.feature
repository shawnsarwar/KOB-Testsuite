@optional @epa_3_0
Feature: Test information operations by PS

  @information-record-status
  Scenario: Get record status by ps
    Given TGR clear recorded messages

    When TGR show banner "Testfall: Frage den Status eines existierenden Aktenkontos beim Aktensystem mit dem Primärsystem ab"
    # For customers who trigger the record status request manually via UI
    Then TGR pause test run execution with message "Bitte initiiere eine Abfrage des Status eines existierenden Aktenkontos beim Aktensystem durch ein Primärsystem!"

    ### get record status
    # request
    And TGR find last request to path "/information/api/v1/ehr" with "$.method" matching "GET"
    And TGR current request with attribute "$.header.['x-insurantid']" matches ".*"
    And TGR current request with attribute "$.header.['x-useragent']" matches ".*"

    # response
    And TGR current response with attribute "$.responseCode" matches "204"

  @information-consent-decisions
  Scenario: Get consent decisions by ps
    Given TGR clear recorded messages

    When TGR show banner "Testfall: Frage den Status von Widersprüchen eines existierenden Aktenkontos beim Aktensystem mit dem Primärsystem ab"
    # For customers who trigger the record status request manually via UI
    Then TGR pause test run execution with message "Bitte initiiere eine Abfrage des Status von Widersprüchen eines existierenden Aktenkontos beim Aktensystem durch ein Primärsystem!"

    ### get consent decisions
    # request
    And TGR find last request to path "/information/api/v1/ehr/consentdecisions" with "$.method" matching "GET"
    And TGR current request with attribute "$.header.['x-insurantid']" matches ".*"
    And TGR current request with attribute "$.header.['x-useragent']" matches ".*"

    # response
    And TGR current response with attribute "$.responseCode" matches "200"
    And TGR current response at "$.body" matches as JSON:
    """
      [
        {"functionId":"medication","decision":"${json-unit.ignore}"},
        {"functionId":"erp-submission","decision":"${json-unit.ignore}"}
      ]
    """

    And TGR current response with attribute "$.body.0.decision" matches "(permit|deny)"
    And TGR current response with attribute "$.body.1.decision" matches "(permit|deny)"
