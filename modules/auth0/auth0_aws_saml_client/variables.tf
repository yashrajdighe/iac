variable "auth0_domain" {
  description = "Auth0 tenant domain (e.g. \"my-tenant.us.auth0.com\"). Used to build the SAML metadata and IdP-initiated login URLs."
  type        = string
}

variable "client_name" {
  description = "Display name of the Auth0 client (application) used for AWS SAML SSO."
  type        = string
  default     = "AWS Management Console SSO"
}
