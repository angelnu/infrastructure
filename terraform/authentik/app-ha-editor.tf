resource "authentik_provider_proxy" "ha_editor_pub" {
  name                   = "ha-editor-pub"
  mode                   = "forward_single"
  authorization_flow     = authentik_flow.authorization_implicit_consent.uuid
  invalidation_flow      = authentik_flow.invalidation.uuid
  external_host          = "https://ha-editor.pub.${var.cluster_domain}"
  cookie_domain          = var.cluster_short_domain
  access_token_validity  = var.authentik_config.sessions.access_token_duration
  refresh_token_validity = var.authentik_config.sessions.refresh_token_duration
}

resource "authentik_application" "ha_editor_pub" {
  name               = "ha-editor-pub"
  slug               = "ha-editor-pub"
  protocol_provider  = authentik_provider_proxy.ha_editor_pub.id
  meta_launch_url    = "https://ha-editor.pub.${var.cluster_domain}"
  policy_engine_mode = "all"
}

# Access restricted to the casa_editors group (as configured on the controller)
resource "authentik_policy_binding" "ha_editor_pub_access" {
  target  = authentik_application.ha_editor_pub.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}
