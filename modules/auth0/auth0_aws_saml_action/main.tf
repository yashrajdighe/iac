# Post-login Action that only acts on logins for the AWS SAML SSO client:
# it allow-lists emails from var.allowed_emails and stamps the AWS Role and
# RoleSessionName SAML attributes (Role value order: <roleArn>,<idpArn>).
#
# HCL escaping: `$${...}` renders a literal `${...}` (JS template literal)
# in the deployed action code; plain `${...}` is HCL interpolation.
resource "auth0_action" "aws_saml_sso" {
  name    = "aws-saml-sso-role-assignment"
  runtime = "node22"
  deploy  = true

  supported_triggers {
    id      = "post-login"
    version = "v3"
  }

  code = <<-EOT
    exports.onExecutePostLogin = async (event, api) => {
      // Only handle logins for the AWS SAML SSO client; leave all other
      // clients untouched so existing login behaviour is preserved.
      if (event.client.client_id !== "${var.auth0_client_id}") {
        return;
      }

      const allowedEmails = ${jsonencode(var.allowed_emails)};
      if (!allowedEmails.includes(event.user.email)) {
        api.access.deny("Access denied: your account is not allowed to log in to AWS.");
        return;
      }

      const roleArn = "${var.aws_role_arn}";
      const idpArn  = "${var.saml_provider_arn}";

      api.samlResponse.setAttribute(
        "https://aws.amazon.com/SAML/Attributes/Role",
        `$${roleArn},$${idpArn}`
      );
      api.samlResponse.setAttribute(
        "https://aws.amazon.com/SAML/Attributes/RoleSessionName",
        event.user.email
      );
    };
  EOT
}

# Binds this action onto the existing post-login trigger. This only adds the
# single binding, so any existing login actions are preserved.
resource "auth0_trigger_action" "aws_saml_sso" {
  trigger      = "post-login"
  action_id    = auth0_action.aws_saml_sso.id
  display_name = "aws-saml-sso-role-assignment"
}
