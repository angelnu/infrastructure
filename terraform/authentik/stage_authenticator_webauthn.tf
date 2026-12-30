# WebAuthn / FIDO2 / Passkeys authenticator setup stage.
#
# Users enrol a passkey (User settings -> MFA Devices). The login flow then
# offers passkey autofill on the identification form and, on a passkey login,
# skips the MFA validation stage (see policy_skip_mfa_passkey.tf).
resource "authentik_stage_authenticator_webauthn" "passkey" {
  name = "authenticator-webauthn"
  # A discoverable credential (resident key) is what passkey autofill needs to
  # offer the credential on the login form.
  resident_key_requirement = "preferred"
  # Let the authenticator verify the user (PIN / biometric).
  user_verification = "preferred"
  max_attempts      = 0
  configure_flow    = authentik_flow.webauthn_setup.uuid
}

# Flow that enrols the passkey. Referenced by the stage's `configure_flow`, so
# users can add a passkey from User settings -> MFA Devices.
resource "authentik_flow" "webauthn_setup" {
  name           = "authenticator-webauthn-setup"
  slug           = "authenticator-webauthn-setup"
  title          = "Register a passkey"
  designation    = "stage_configuration"
  authentication = "require_authenticated"
}

resource "authentik_flow_stage_binding" "webauthn_setup" {
  target = authentik_flow.webauthn_setup.uuid
  stage  = authentik_stage_authenticator_webauthn.passkey.id
  order  = 10
}
