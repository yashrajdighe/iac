resource "auth0_client" "aws_saml_sso" {
  name           = var.client_name
  description    = "SAML 2.0 SSO into the AWS Organizations management account (direct IAM SAML, no IAM Identity Center)."
  app_type       = "regular_web"
  is_first_party = true

  callbacks = ["https://signin.aws.amazon.com/saml"]

  addons {
    samlp {
      audience    = "https://signin.aws.amazon.com/saml"
      recipient   = "https://signin.aws.amazon.com/saml"
      destination = "https://signin.aws.amazon.com/saml"

      signature_algorithm = "rsa-sha256"
      digest_algorithm    = "sha256"
      sign_response       = true

      name_identifier_format = "urn:oasis:names:tc:SAML:2.0:nameid-format:persistent"

      mappings = {
        email = "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/emailaddress"
        name  = "http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name"
      }

      create_upn_claim                   = false
      passthrough_claims_with_no_mapping = false
      map_unknown_claims_as_is           = false
      map_identities                     = false
    }
  }
}
