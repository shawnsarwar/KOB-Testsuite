@optional @epa_3_0
Feature: Test ePA VAU handshake

  Scenario: VAU handshake
    When TGR show banner "Testfall: VAU Handshake mit der VAU Instanz"
    # For customers who trigger the handshake manually via UI
    Then TGR pause test run execution with message "Bitte initiiere ein VAU Handshake mit dem Primärsystem!"
    # For gematik who triggers the handshake via an API call
    #Then TGR send empty GET request to "http://ps/services/epa/testdriver/api/v1/login?telematikId=5-SMC-B-Testkarte-883110000117894&fqdn=gematik.de"

    ### VAU Handshake
    # Message 1
    And TGR wait for message with node "$.path" matching "/VAU"
    And TGR find last request to path "/VAU"
    And TGR current request with attribute "$.method" matches "POST"
    And TGR current request with attribute "$.header.[~'content-type']" matches "application/cbor"
    And TGR current request with attribute "$.body.MessageType" matches "M1"
    And TGR current request with attribute "$.body.ECDH_PK.crv" matches "P-256"
    And the current request at node "$.body.ECDH_PK.x" has a CBOR byte string with length 32
    And the current request at node "$.body.ECDH_PK.y" has a CBOR byte string with length 32
    # check body structure
    And TGR current request at "$.body" matches as JSON:
    """
    {
      "MessageType" : "M1",
      "ECDH_PK" : {
        "crv" : "P-256",
        "x" : "${json-unit.ignore}",
        "y" : "${json-unit.ignore}"
      },
      "Kyber768_PK" : "${json-unit.ignore}",
    }
    """

    # Message 2
    Then TGR wait for message with node "$.body.MessageType" matching "M2"
    And TGR current response with attribute "$.responseCode" matches "200"
    And TGR current response with attribute "$.header.[~'content-type']" matches "application/cbor"
    And TGR current response contains node "$.header.VAU-CID"
    And TGR set global variable "vauCid" to "!{rbel:currentResponseAsString('$.header.VAU-CID')}"
    And TGR current response with attribute "$.body.MessageType" matches "M2"
    And TGR current response with attribute "$.body.ECDH_ct.crv" matches "P-256"
    # check body structure
    And TGR current response at "$.body" matches as JSON:
    """
    {
      "MessageType" : "M2",
      "ECDH_ct" : {
        "crv" : "P-256",
        "x" : "${json-unit.ignore}",
        "y" : "${json-unit.ignore}"
      },
      "Kyber768_ct" : "${json-unit.ignore}",
      "AEAD_ct" : "${json-unit.ignore}"
    }
    """
    And TGR current response with attribute "$.body.AEAD_ct.decrypted_content.cdv" matches "1"
    And TGR current response at "$.body.AEAD_ct.decrypted_content" matches as JSON:
    """
    {
      "signed_pub_keys" : "${json-unit.ignore}",
      "signature-ES256" : "${json-unit.ignore}",
      "cert_hash" : "${json-unit.ignore}",
      "cdv" : 1,
      "ocsp_response" : "${json-unit.ignore}"
    }
    """
    And TGR current response with attribute "$.body.AEAD_ct.decrypted_content.signed_pub_keys.content.ECDH_PK.crv" matches "P-256"
    And TGR current response with attribute "$.body.AEAD_ct.decrypted_content.signed_pub_keys.content.comment" matches "VAU Server Keys"
    And TGR current response at "$.body.AEAD_ct.decrypted_content.signed_pub_keys.content" matches as JSON:
    """
      {
        "ECDH_PK" : {
          "crv" : "P-256",
          "x" : "${json-unit.ignore}",
          "y" : "${json-unit.ignore}"
        },
        "Kyber768_PK" : "${json-unit.ignore}",
        "iat" : "${json-unit.ignore}",
        "exp" : "${json-unit.ignore}",
        "comment" : "VAU Server Keys"
      }
    """

    # Message 3
    Then TGR find next request to path "${vauCid}" containing node "$.body.MessageType"
    And TGR current request with attribute "$.method" matches "POST"
    And TGR current request with attribute "$.header.[~'content-type']" matches "application/cbor"
    And TGR current request with attribute "$.body.MessageType" matches "M3"
    And the current request at node "$.body.AEAD_ct" is a CBOR byte string
    And the current request at node "$.body.AEAD_ct_key_confirmation" is a CBOR byte string
    # check body structure
    And TGR current request at "$.body" matches as JSON:
    """
    {
      "MessageType" : "M3",
      "AEAD_ct" : "${json-unit.ignore}",
      "AEAD_ct_key_confirmation" : "${json-unit.ignore}"
    }
    """
    And TGR current request with attribute "$.body.AEAD_ct.decrypted_content.ECDH_ct.crv" matches "P-256"
    And the current request at node "$.body.AEAD_ct.decrypted_content.ECDH_ct.x" has a CBOR byte string with length 32
    And the current request at node "$.body.AEAD_ct.decrypted_content.ECDH_ct.y" has a CBOR byte string with length 32
    And TGR current request with attribute "$.body.AEAD_ct.decrypted_content.ERP" matches "[f|F]alse"
    And TGR current request with attribute "$.body.AEAD_ct.decrypted_content.ESO" matches "[f|F]alse"
    And TGR current request at "$.body.AEAD_ct.decrypted_content" matches as "JSON":
    """
    {
      "ECDH_ct" : {
        "crv" : "P-256",
        "x" : "${json-unit.ignore}",
        "y" : "${json-unit.ignore}"
      },
      "Kyber768_ct" : "${json-unit.ignore}",
      "ERP" : False,
      "ESO" : False
    }
    """

    # Message 4
    Then TGR wait for message with node "$.body.MessageType" matching "M4"
    And TGR current response with attribute "$.responseCode" matches "200"
    And TGR current response with attribute "$.header.[~'content-type']" matches "application/cbor"
    And TGR current response with attribute "$.body.MessageType" matches "M4"
    And TGR current response at "$.body" matches as "JSON":
    """
    {
     "MessageType" : "M4",
     "AEAD_ct_key_confirmation" : "${json-unit.ignore}"
   }
    """
