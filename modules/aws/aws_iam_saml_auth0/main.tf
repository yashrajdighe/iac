# Live SAML metadata document for the Auth0 client, fetched from Auth0 so the
# IAM SAML provider always matches the tenant signing certificate.
data "http" "samlp_metadata" {
  url = "https://${var.auth0_domain}/samlp/metadata/${var.auth0_client_id}"
}

resource "aws_iam_saml_provider" "auth0" {
  name                   = var.saml_provider_name
  saml_metadata_document = data.http.samlp_metadata.response_body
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
