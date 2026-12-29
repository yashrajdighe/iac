output "aws_iam_role_arn" {
  description = "ARN of the IAM role assumed via Auth0 SAML SSO."
  value       = aws_iam_role.auth0_saml_sso.arn
}

output "aws_iam_saml_provider_arn" {
  description = "ARN of the IAM SAML provider created for Auth0."
  value       = aws_iam_saml_provider.auth0.arn
}
