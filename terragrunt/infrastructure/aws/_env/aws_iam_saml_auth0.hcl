terraform {
  source = "${find_in_parent_folders("modules")}/aws/aws_iam_saml_auth0"
}
