output "client_id" {
  description = "Client ID of the Auth0 application used for AWS SAML SSO."
  value       = auth0_client.aws_saml_sso.client_id
}

output "auth0_domain" {
  description = "Auth0 tenant domain (echoed so downstream Terragrunt units can build metadata URLs from a single source)."
  value       = var.auth0_domain
}

output "auth0_idp_login_url" {
  description = "Auth0 IdP-initiated login URL for the AWS Management Console."
  value       = "https://${var.auth0_domain}/samlp/${auth0_client.aws_saml_sso.client_id}"
}
