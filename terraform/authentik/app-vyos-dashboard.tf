resource "authentik_provider_proxy" "vyos_dashboard_home" {
  name                   = "vyos-dashboard-home"
  mode                   = "forward_single"
  authorization_flow     = authentik_flow.authorization_implicit_consent.uuid
  invalidation_flow      = authentik_flow.invalidation.uuid
  external_host          = "https://vyos-dashboard.home.${var.cluster_domain}"
  cookie_domain          = var.cluster_short_domain
  access_token_validity  = var.authentik_config.sessions.access_token_duration
  refresh_token_validity = var.authentik_config.sessions.refresh_token_duration
}

resource "authentik_application" "vyos_dashboard_home" {
  name               = "vyos-dashboard-home"
  slug               = "vyos-dashboard-home"
  protocol_provider  = authentik_provider_proxy.vyos_dashboard_home.id
  meta_launch_url    = "https://vyos-dashboard.home.${var.cluster_domain}"
  policy_engine_mode = "all"
}

# Access restricted to the casa_editors group (as configured on the controller)
resource "authentik_policy_binding" "vyos_dashboard_home_access" {
  target  = authentik_application.vyos_dashboard_home.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}
