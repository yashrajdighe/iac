variable "auth0_client_id" {
  description = "Client ID of the Auth0 application used for AWS SAML SSO. The action only acts on logins for this client."
  type        = string
}

variable "aws_role_arn" {
  description = "ARN of the IAM role users assume via Auth0 SAML SSO (output of the aws_iam_saml_auth0 module)."
  type        = string
}

variable "saml_provider_arn" {
  description = "ARN of the IAM SAML provider created for Auth0 (output of the aws_iam_saml_auth0 module)."
  type        = string
}

variable "allowed_emails" {
  description = "List of user email addresses allowed to log in to the AWS console via Auth0 SAML SSO."
  type        = list(string)

  validation {
    condition     = length(var.allowed_emails) > 0
    error_message = "allowed_emails must contain at least one email address."
  }
}
