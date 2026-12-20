# VyOS dashboard (read-only). One forward-auth proxy provider per hostname,
# access restricted to the casa_editors group.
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
resource "authentik_policy_binding" "vyos_dashboard_home_access" {
  target  = authentik_application.vyos_dashboard_home.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}

resource "authentik_provider_proxy" "vyos_dashboard_pub" {
  name                   = "vyos-dashboard-pub"
  mode                   = "forward_single"
  authorization_flow     = authentik_flow.authorization_implicit_consent.uuid
  invalidation_flow      = authentik_flow.invalidation.uuid
  external_host          = "https://vyos-dashboard.pub.${var.cluster_domain}"
  cookie_domain          = var.cluster_short_domain
  access_token_validity  = var.authentik_config.sessions.access_token_duration
  refresh_token_validity = var.authentik_config.sessions.refresh_token_duration
}
resource "authentik_application" "vyos_dashboard_pub" {
  name               = "vyos-dashboard-pub"
  slug               = "vyos-dashboard-pub"
  protocol_provider  = authentik_provider_proxy.vyos_dashboard_pub.id
  meta_launch_url    = "https://vyos-dashboard.pub.${var.cluster_domain}"
  policy_engine_mode = "all"
}
resource "authentik_policy_binding" "vyos_dashboard_pub_access" {
  target  = authentik_application.vyos_dashboard_pub.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}

# Vanity hostname (production short domain), e.g. router.<short-domain>.
resource "authentik_provider_proxy" "vyos_dashboard_router" {
  name                   = "vyos-dashboard-router"
  mode                   = "forward_single"
  authorization_flow     = authentik_flow.authorization_implicit_consent.uuid
  invalidation_flow      = authentik_flow.invalidation.uuid
  external_host          = "https://router.${var.cluster_short_domain}"
  cookie_domain          = var.cluster_short_domain
  access_token_validity  = var.authentik_config.sessions.access_token_duration
  refresh_token_validity = var.authentik_config.sessions.refresh_token_duration
}
resource "authentik_application" "vyos_dashboard_router" {
  name               = "vyos-dashboard-router"
  slug               = "vyos-dashboard-router"
  protocol_provider  = authentik_provider_proxy.vyos_dashboard_router.id
  meta_launch_url    = "https://router.${var.cluster_short_domain}"
  policy_engine_mode = "all"
}
resource "authentik_policy_binding" "vyos_dashboard_router_access" {
  target  = authentik_application.vyos_dashboard_router.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}
