include "root" {
  path = find_in_parent_folders()
}

include "common_inputs" {
  path = find_in_parent_folders("_env/aws_iam_saml_auth0.hcl")
}

dependency "auth0_client" {
  config_path = "../auth0_client"

  # auth0_client is applied in the same run, so its outputs don't exist during
  # the first plan. Mock them so plan succeeds; apply uses the real values.
  # The mock client_id is the real one from the job env (AUTH0_CLIENT_ID) so
  # the SAML metadata URL (…/samlp/metadata/<client_id>) resolves at plan time
  # instead of 404ing. If the env var is ever absent, a valid-format placeholder
  # keeps plan working (the metadata fetch will 404 then, which plan tolerates
  # because aws_iam_saml_provider only validates length >= 1000 — a real value
  # is required for a usable plan).
  mock_outputs = {
    auth0_domain = "yashrajdighe077.us.auth0.com"
    client_id    = get_env("AUTH0_CLIENT_ID", "mock-client-id")
  }
  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
}

inputs = {
  auth0_domain    = dependency.auth0_client.outputs.auth0_domain
  auth0_client_id = dependency.auth0_client.outputs.client_id

  # Defaults (see modules/aws/aws_iam_saml_auth0/variables.tf):
  #   aws_role_name      = "Auth0SAMLSSORole"
  #   saml_provider_name = "Auth0"
  #   managed_policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}
