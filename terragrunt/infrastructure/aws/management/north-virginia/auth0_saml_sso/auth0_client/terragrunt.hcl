include "root" {
  path = find_in_parent_folders()
}

include "common_inputs" {
  path = find_in_parent_folders("_env/auth0_aws_saml_client.hcl")
}

inputs = {
  # TODO: set your Auth0 tenant domain (e.g. "my-tenant.us.auth0.com").
  auth0_domain = "yashrajdighe077.us.auth0.com"
}
