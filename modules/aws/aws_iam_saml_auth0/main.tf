# Tenant signing certificate, fetched from Auth0's app-independent endpoint.
#
# The SAML metadata AWS needs is an IdP EntityDescriptor whose only real
# content is the tenant's signing certificate — which is the SAME for every
# application in the tenant. Fetching it from /pem (rather than the per-app
# /samlp/metadata/<client_id>) means the plan does not depend on the Auth0
# application already existing, removing the first-plan chicken-and-egg.
data "http" "auth0_signing_cert" {
  url = "https://${var.auth0_domain}/pem"
}

locals {
  # /pem returns an armored PEM block. The metadata document needs the bare
  # base64 DER, so strip the -----BEGIN/END CERTIFICATE----- lines and all
  # whitespace.
  auth0_signing_cert_der = replace(
    replace(data.http.auth0_signing_cert.response_body, "/-----[A-Z ]+-----/", ""),
    "/\\s+/",
    "",
  )

  # Auth0's IdP entity ID and SSO/SLO endpoints are deterministic per tenant.
  auth0_entity_id        = "urn:auth0:${var.auth0_domain}"
  auth0_sso_redirect_url = "https://${var.auth0_domain}/samlp/${var.auth0_client_id}"
  auth0_slo_url          = "https://${var.auth0_domain}/samlp/${var.auth0_client_id}/logout"

  # Minimal SAML 2.0 IdP metadata document for AWS IAM. entityID, the signing
  # cert, and the SingleSignOnService Location are the parts AWS consumes.
  saml_metadata_document = <<-EOT
<EntityDescriptor entityID="${local.auth0_entity_id}" xmlns="urn:oasis:names:tc:SAML:2.0:metadata">
  <IDPSSODescriptor protocolSupportEnumeration="urn:oasis:names:tc:SAML:2.0:protocol">
    <KeyDescriptor use="signing">
      <ds:KeyInfo xmlns:ds="http://www.w3.org/2000/09/xmldsig#">
        <ds:X509Data>
          <ds:X509Certificate>${local.auth0_signing_cert_der}</ds:X509Certificate>
        </ds:X509Data>
      </ds:KeyInfo>
    </KeyDescriptor>
    <SingleLogoutService Binding="urn:oasis:names:tc:SAML:2.0:bindings:HTTP-Redirect" Location="${local.auth0_slo_url}"/>
    <SingleLogoutService Binding="urn:oasis:names:tc:SAML:2.0:bindings:HTTP-POST" Location="${local.auth0_slo_url}"/>
    <NameIDFormat>urn:oasis:names:tc:SAML:1.1:nameid-format:emailAddress</NameIDFormat>
    <NameIDFormat>urn:oasis:names:tc:SAML:2.0:nameid-format:persistent</NameIDFormat>
    <SingleSignOnService Binding="urn:oasis:names:tc:SAML:2.0:bindings:HTTP-Redirect" Location="${local.auth0_sso_redirect_url}"/>
    <SingleSignOnService Binding="urn:oasis:names:tc:SAML:2.0:bindings:HTTP-POST" Location="${local.auth0_sso_redirect_url}"/>
  </IDPSSODescriptor>
</EntityDescriptor>
EOT
}

resource "aws_iam_saml_provider" "auth0" {
  name                   = var.saml_provider_name
  saml_metadata_document = local.saml_metadata_document
}

data "aws_iam_policy_document" "saml_assume_role" {
  statement {
    sid     = "AllowSAMLAssumeRole"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithSAML"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_saml_provider.auth0.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "SAML:aud"
      values   = ["https://signin.aws.amazon.com/saml"]
    }
  }
}

resource "aws_iam_role" "auth0_saml_sso" {
  name               = var.aws_role_name
  description        = "Role assumed via Auth0 SAML 2.0 SSO into the management account."
  assume_role_policy = data.aws_iam_policy_document.saml_assume_role.json
}

resource "aws_iam_role_policy_attachment" "auth0_saml_sso" {
  role       = aws_iam_role.auth0_saml_sso.name
  policy_arn = var.managed_policy_arn
}
