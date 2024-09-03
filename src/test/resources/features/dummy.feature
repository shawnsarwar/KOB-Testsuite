Feature: Test Tiger BDD

  @optional
  Scenario: Test show HTML
    Given TGR clear recorded messages
    And KOB reset EPA sessions of Primärsystem
    And KOB insert EGK card with KVNR "${kob.kvnr}"
#    When KOB download EML for KVNR "${kob.kvnr}" as "${kob.emlType}"
    # For customers who trigger the eML manually via UI
    # Then TGR pause test run execution with message "Bitte lade eML als PDF/A!"
    # For gematik to trigger eML as PDF/A
 #   Then KOB perform EML download as PDF/A
#    Then TGR send empty GET request to "http://ps/services/epa/testdriver/api/v1/login?telematikId=5-SMC-B-Testkarte-883110000117894&fqdn=gematik.de"
#    Then TGR send empty GET request to "http://ps/services/medication/render/eml/pdf?recordId=Z1234567891"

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

 ### getNonce
    And TGR find last request to path ".*" with "$.body.decrypted.path.basicPath" matching "/epa/authz/v1/getNonce"
    # outer request
    And TGR current request with attribute "$.method" matches "POST"
    And TGR current request with attribute "$.header.[~'accept']" matches "application/octet-stream"
    And TGR current request with attribute "$.header.[~'content-type']" matches "application/octet-stream"
    And TGR current request with attribute "$.header.['VAU-nonPU-Tracing']" matches ".* .*"
    # inner request
    And TGR current request with attribute "$.body.decrypted.method" matches "GET"
    And TGR current request with attribute "$.body.decrypted.header.[~'accept']" matches "application/json"
    And TGR current request with attribute "$.body.decrypted.header.['x-useragent']" matches ".*"
    # outer response
    And TGR current response with attribute "$.header.[~'content-type']" matches "application/octet-stream"
    And TGR current response with attribute "$.responseCode" matches "200"
    # inner response
    And TGR current response with attribute "$.body.decrypted.responseCode" matches "200"
    And TGR current response with attribute "$.body.decrypted.body.nonce" matches ".*"
    And TGR current response at "$.body.decrypted.body" matches as JSON:
    """
    {
      "nonce" : "${json-unit.ignore}"
    }
    """

    ###  send_authorization_request_sc
    And TGR find last request to path ".*" with "$.body.decrypted.path.basicPath" matching "/epa/authz/v1/send_authorization_request_sc"
    # outer request
    And TGR current request with attribute "$.method" matches "POST"
    And TGR current request with attribute "$.header.[~'accept']" matches "application/octet-stream"
    And TGR current request with attribute "$.header.[~'content-type']" matches "application/octet-stream"
    And TGR current request with attribute "$.header.['VAU-nonPU-Tracing']" matches ".* .*"
    # inner request
    And TGR current request with attribute "$.body.decrypted.method" matches "GET"
    And TGR current request with attribute "$.body.decrypted.header.['x-useragent']" matches ".*"
    # outer response
    And TGR current response with attribute "$.header.[~'content-type']" matches "application/octet-stream"
    And TGR current response with attribute "$.responseCode" matches "200"
    # inner response
    And TGR current response with attribute "$.body.decrypted.responseCode" matches "302"
    And TGR current response with attribute "$.body.decrypted.reasonPhrase" matches "Found"
    And TGR current response with attribute "$.body.decrypted.header.[~'location']" matches "https://idp-ref.app.ti-dienste.de.*"
    And TGR current response with attribute "$.body.decrypted.header.[~'location'].redirect_uri" matches ".*"
    And TGR current response with attribute "$.body.decrypted.header.[~'location'].state" matches ".*"
    And TGR current response with attribute "$.body.decrypted.header.[~'location'].nonce" matches ".*"
    And TGR current response with attribute "$.body.decrypted.header.[~'location'].code_challenge" matches ".*"
    And TGR current response with attribute "$.body.decrypted.header.[~'location'].code_challenge_method.value" matches "S256"
    And TGR current response with attribute "$.body.decrypted.header.[~'location'].scope.value" matches "gem-auth openid"
    And TGR current response with attribute "$.body.decrypted.header.[~'location'].response_type.value" matches "code"

     ###  send_authcode_sc
    And TGR find last request to path ".*" with "$.body.decrypted.path.basicPath" matching "/epa/authz/v1/send_authcode_sc"
    # outer request
    And TGR current request with attribute "$.method" matches "POST"
    And TGR current request with attribute "$.header.[~'accept']" matches "application/octet-stream"
    And TGR current request with attribute "$.header.[~'content-type']" matches "application/octet-stream"
    And TGR current request with attribute "$.header.['VAU-nonPU-Tracing']" matches ".* .*"
    # inner request
    And TGR current request with attribute "$.body.decrypted.method" matches "POST"
    And TGR current request with attribute "$.body.decrypted.header.[~'content-type']" matches "application/json"
    And TGR current request with attribute "$.body.decrypted.header.['x-useragent']" matches ".*"

    And TGR current request at "$.body.decrypted.body" matches as JSON:
    """
      {
        "authorizationCode" : "${json-unit.ignore}",
        "clientAttest" : "${json-unit.ignore}"
      }
    """
    And TGR current request with attribute "$.body.decrypted.body.authorizationCode.content.header.enc" matches "A256GCM"
    And TGR current request with attribute "$.body.decrypted.body.authorizationCode.content.header.cty" matches "NJWT"
    And TGR current request with attribute "$.body.decrypted.body.authorizationCode.content.header.exp" matches "[\d]*"
    And TGR current request with attribute "$.body.decrypted.body.authorizationCode.content.header.alg" matches "dir"
    And TGR current request with attribute "$.body.decrypted.body.authorizationCode.content.header.kid" matches "0001"
    And TGR current request at "$.body.decrypted.body.authorizationCode.content.header" matches as JSON:
    """
    {
      "enc" : "A256GCM",
      "cty" : "NJWT",
      "exp" : "[\\d]*",
      "alg" : "dir",
      "kid" : "0001"
    }
    """
    And TGR current request with attribute "$.body.decrypted.body.clientAttest.content.header.typ" matches "JWT"
    And TGR current request with attribute "$.body.decrypted.body.clientAttest.content.header.x5c" matches ".*"
    And TGR current request with attribute "$.body.decrypted.body.clientAttest.content.header.alg" matches "(ES256|PS256)"
    And TGR current request at "$.body.decrypted.body.clientAttest.content.header" matches as JSON:
    """
      {
      "typ" : "JWT",
      "x5c" : "${json-unit.ignore}",
      "alg" : "${json-unit.ignore}"
      }
    """
    And TGR current request contains node "$.body.decrypted.body.clientAttest.content.body"
    And TGR current request at "$.body.decrypted.body.clientAttest.content.body" matches as JSON:
    """
      {
      "nonce" : "${json-unit.ignore}",
      "iat" : "[\\d]*"
      }
    """
    And TGR current request contains node "$.body.decrypted.body.clientAttest.content.signature"
    # Cannot be validate any longer due to ES256 standard representing an algorithm with NIST curves
    # instead of brainpool curves witch Gematik defines for ePA
    #And TGR current request with attribute "$.body.decrypted.body.clientAttest.content.signature.isValid" matches "true"
    #And TGR current request with attribute "$.body.decrypted.body.clientAttest.content.signature.verifiedUsing" matches "x5c-header certificate"

    # outer response
    And TGR current response with attribute "$.header.[~'content-type']" matches "application/octet-stream"
    And TGR current response with attribute "$.responseCode" matches "200"
    # inner response
    And TGR current response with attribute "$.body.decrypted.responseCode" matches "200"
    And TGR current response with attribute "$.body.decrypted.reasonPhrase" matches "OK"
    And TGR current response with attribute "$.body.decrypted.header.[~'content-type']" matches "application/json"
    And TGR current response with attribute "$.body.decrypted.body" matches ".*"
