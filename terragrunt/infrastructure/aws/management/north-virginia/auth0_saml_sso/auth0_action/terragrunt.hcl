include "root" {
  path = find_in_parent_folders()
}

include "common_inputs" {
  path = find_in_parent_folders("_env/auth0_aws_saml_action.hcl")
}

dependency "auth0_client" {
  config_path = "../auth0_client"
}

dependency "aws_iam_saml" {
  config_path = "../aws_iam_saml"
}

inputs = {
  auth0_client_id   = dependency.auth0_client.outputs.client_id
  aws_role_arn      = dependency.aws_iam_saml.outputs.aws_iam_role_arn
  saml_provider_arn = dependency.aws_iam_saml.outputs.aws_iam_saml_provider_arn

  # Emails allowed to log in to the AWS console via Auth0 SAML SSO.
  allowed_emails = ["yashraj.dighe077@gmail.com"]
}
