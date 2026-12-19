resource "authentik_provider_proxy" "mealie_pub" {
  name                   = "mealie-pub"
  mode                   = "forward_single"
  authorization_flow     = authentik_flow.authorization_implicit_consent.uuid
  invalidation_flow      = authentik_flow.invalidation.uuid
  external_host          = "https://mealie.pub.${var.cluster_domain}"
  cookie_domain          = var.cluster_short_domain
  access_token_validity  = var.authentik_config.sessions.access_token_duration
  refresh_token_validity = var.authentik_config.sessions.refresh_token_duration
}

resource "authentik_application" "mealie_pub" {
  name               = "mealie-pub"
  slug               = "mealie-pub"
  protocol_provider  = authentik_provider_proxy.mealie_pub.id
  meta_launch_url    = "https://mealie.pub.${var.cluster_domain}"
  policy_engine_mode = "all"
}

# Access restricted to the casa_editors group (as configured on the controller)
resource "authentik_policy_binding" "mealie_pub_access" {
  target  = authentik_application.mealie_pub.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}

resource "authentik_provider_proxy" "mealie_home" {
  name                   = "mealie-home"
  mode                   = "forward_single"
  authorization_flow     = authentik_flow.authorization_implicit_consent.uuid
  invalidation_flow      = authentik_flow.invalidation.uuid
  external_host          = "https://mealie.home.${var.cluster_domain}"
  cookie_domain          = var.cluster_short_domain
  access_token_validity  = var.authentik_config.sessions.access_token_duration
  refresh_token_validity = var.authentik_config.sessions.refresh_token_duration
}

resource "authentik_application" "mealie_home" {
  name               = "mealie-home"
  slug               = "mealie-home"
  protocol_provider  = authentik_provider_proxy.mealie_home.id
  meta_launch_url    = "https://mealie.home.${var.cluster_domain}"
  policy_engine_mode = "all"
}

# Access restricted to the casa_editors group (as configured on the controller)
resource "authentik_policy_binding" "mealie_home_access" {
  target  = authentik_application.mealie_home.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}
