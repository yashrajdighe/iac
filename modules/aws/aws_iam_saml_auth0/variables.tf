variable "auth0_domain" {
  description = "Auth0 tenant domain (e.g. \"my-tenant.us.auth0.com\"). Used to fetch the tenant signing certificate (/pem) and to build the IdP entity ID / SSO endpoints."
  type        = string
}

variable "auth0_client_id" {
  description = "Client ID of the Auth0 application used for AWS SAML SSO (output of the auth0_aws_saml_client module). Only used to build the SingleSignOnService/SingleLogoutService URLs in the metadata; the signing certificate is tenant-wide, so a mock value is safe at plan time."
  type        = string
}

variable "aws_region" {
  description = "AWS region of the management account (informational; the AWS provider region is configured by Terragrunt)."
  type        = string
  default     = "us-east-1"
}

variable "aws_role_name" {
  description = "Name of the IAM role users assume when logging in via Auth0 SAML SSO."
  type        = string
  default     = "Auth0SAMLSSORole"
}

variable "saml_provider_name" {
  description = "Name of the IAM SAML provider created for Auth0."
  type        = string
  default     = "Auth0"
}

variable "managed_policy_arn" {
  description = "ARN of the (least-privilege) managed policy attached to the SAML SSO role."
  type        = string
  default     = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
