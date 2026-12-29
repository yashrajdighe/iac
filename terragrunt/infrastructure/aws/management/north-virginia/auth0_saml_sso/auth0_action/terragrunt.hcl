include "root" {
  path = find_in_parent_folders()
}

include "common_inputs" {
  path = find_in_parent_folders("_env/auth0_aws_saml_action.hcl")
}

dependency "auth0_client" {
  config_path = "../auth0_client"

  # auth0_client is applied in the same run, so its outputs don't exist during
  # the first plan. Mock them so plan succeeds; apply uses the real values.
  mock_outputs = {
    client_id = "mock-client-id"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

dependency "aws_iam_saml" {
  config_path = "../aws_iam_saml"

  # Same first-plan chicken-and-egg as auth0_client above.
  mock_outputs = {
    aws_iam_role_arn          = "arn:aws:iam::000000000000:role/Auth0SAMLSSORole"
    aws_iam_saml_provider_arn = "arn:aws:iam::000000000000:saml-provider/Auth0"
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

inputs = {
  auth0_client_id   = dependency.auth0_client.outputs.client_id
  aws_role_arn      = dependency.aws_iam_saml.outputs.aws_iam_role_arn
  saml_provider_arn = dependency.aws_iam_saml.outputs.aws_iam_saml_provider_arn

  # Emails allowed to log in to the AWS console via Auth0 SAML SSO.
  # Exact-match against Auth0's user.email, so plus-addressed Gmail aliases
  # (e.g. +main) must be listed separately even though they share an inbox.
  allowed_emails = [
    "yashraj.dighe077@gmail.com",
    "yashraj.dighe077+main@gmail.com",
  ]
}
