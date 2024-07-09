Feature: Invalid FHIR resource

  Scenario: FHIR-Validation of invalid medication-request
    Given TGR reads the following .tgr file 'src/test/resources/epa-tgr-files/epa-medication-request-invalid.tgr'
    When TGR find request to path '/epa-medication/42'