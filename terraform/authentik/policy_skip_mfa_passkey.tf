# Skip the MFA validation stage when the user signed in with a passkey
# (passwordless WebAuthn) - the passkey already provides the factor.
# Mirrors authentik's built-in default-authentication-flow-authenticator-validate-stage.
resource "authentik_policy_expression" "skip_mfa_after_passkey" {
  name       = "terraform-login-skip-mfa-after-passkey"
  expression = <<-EOT
    flow_plan = request.context.get("flow_plan")
    if not flow_plan:
        return True
    # a passkey login records auth_method=auth_webauthn_pwl -> skip the stage
    return not (flow_plan.context.get("auth_method") == "auth_webauthn_pwl")
  EOT
}

resource "authentik_policy_binding" "login_validate_skip_passkey" {
  target = authentik_flow_stage_binding.login_validate.id
  policy = authentik_policy_expression.skip_mfa_after_passkey.id
  order  = 0
  negate = false
  # On policy failure the MFA stage still runs (never silently skip MFA).
  failure_result = true
}
