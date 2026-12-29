output "action_id" {
  description = "ID of the deployed post-login action that assigns the AWS SAML role."
  value       = auth0_action.aws_saml_sso.id
}
