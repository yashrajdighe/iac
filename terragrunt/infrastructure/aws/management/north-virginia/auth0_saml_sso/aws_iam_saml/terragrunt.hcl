include "root" {
  path = find_in_parent_folders()
}

include "common_inputs" {
  path = find_in_parent_folders("_env/aws_iam_saml_auth0.hcl")
}

dependency "auth0_client" {
  config_path = "../auth0_client"
}

inputs = {
  auth0_domain    = dependency.auth0_client.outputs.auth0_domain
  auth0_client_id = dependency.auth0_client.outputs.client_id

  # Defaults (see modules/aws/aws_iam_saml_auth0/variables.tf):
  #   aws_role_name      = "Auth0SAMLSSORole"
  #   saml_provider_name = "Auth0"
  #   managed_policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
