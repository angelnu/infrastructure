resource "authentik_provider_proxy" "esphome_pub" {
  name                   = "esphome-pub"
  mode                   = "forward_single"
  authorization_flow     = authentik_flow.authorization_implicit_consent.uuid
  invalidation_flow      = authentik_flow.invalidation.uuid
  external_host          = "https://esphome.pub.${var.cluster_domain}"
  cookie_domain          = var.cluster_short_domain
  access_token_validity  = var.authentik_config.sessions.access_token_duration
  refresh_token_validity = var.authentik_config.sessions.refresh_token_duration
}

resource "authentik_application" "esphome_pub" {
  name               = "esphome-pub"
  slug               = "esphome-pub"
  protocol_provider  = authentik_provider_proxy.esphome_pub.id
  meta_launch_url    = "https://esphome.pub.${var.cluster_domain}"
  policy_engine_mode = "all"
}

# Access restricted to the casa_editors group (as configured on the controller)
resource "authentik_policy_binding" "esphome_pub_access" {
  target  = authentik_application.esphome_pub.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}

resource "authentik_provider_proxy" "esphome_home" {
  name                   = "esphome-home"
  mode                   = "forward_single"
  authorization_flow     = authentik_flow.authorization_implicit_consent.uuid
  invalidation_flow      = authentik_flow.invalidation.uuid
  external_host          = "https://esphome.home.${var.cluster_domain}"
  cookie_domain          = var.cluster_short_domain
  access_token_validity  = var.authentik_config.sessions.access_token_duration
  refresh_token_validity = var.authentik_config.sessions.refresh_token_duration
}

resource "authentik_application" "esphome_home" {
  name               = "esphome-home"
  slug               = "esphome-home"
  protocol_provider  = authentik_provider_proxy.esphome_home.id
  meta_launch_url    = "https://esphome.home.${var.cluster_domain}"
  policy_engine_mode = "all"
}

# Access restricted to the casa_editors group (as configured on the controller)
resource "authentik_policy_binding" "esphome_home_access" {
  target  = authentik_application.esphome_home.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}

resource "authentik_provider_proxy" "esphome_editor_pub" {
  name                   = "esphome-editor-pub"
  mode                   = "forward_single"
  authorization_flow     = authentik_flow.authorization_implicit_consent.uuid
  invalidation_flow      = authentik_flow.invalidation.uuid
  external_host          = "https://esphome-editor.pub.${var.cluster_domain}"
  cookie_domain          = var.cluster_short_domain
  access_token_validity  = var.authentik_config.sessions.access_token_duration
  refresh_token_validity = var.authentik_config.sessions.refresh_token_duration
}

resource "authentik_application" "esphome_editor_pub" {
  name               = "esphome-editor-pub"
  slug               = "esphome-editor-pub"
  protocol_provider  = authentik_provider_proxy.esphome_editor_pub.id
  meta_launch_url    = "https://esphome-editor.pub.${var.cluster_domain}"
  policy_engine_mode = "all"
}

# Access restricted to the casa_editors group (as configured on the controller)
resource "authentik_policy_binding" "esphome_editor_pub_access" {
  target  = authentik_application.esphome_editor_pub.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}

resource "authentik_provider_proxy" "esphome_editor_home" {
  name                   = "esphome-editor-home"
  mode                   = "forward_single"
  authorization_flow     = authentik_flow.authorization_implicit_consent.uuid
  invalidation_flow      = authentik_flow.invalidation.uuid
  external_host          = "https://esphome-editor.home.${var.cluster_domain}"
  cookie_domain          = var.cluster_short_domain
  access_token_validity  = var.authentik_config.sessions.access_token_duration
  refresh_token_validity = var.authentik_config.sessions.refresh_token_duration
}

resource "authentik_application" "esphome_editor_home" {
  name               = "esphome-editor-home"
  slug               = "esphome-editor-home"
  protocol_provider  = authentik_provider_proxy.esphome_editor_home.id
  meta_launch_url    = "https://esphome-editor.home.${var.cluster_domain}"
  policy_engine_mode = "all"
}

# Access restricted to the casa_editors group (as configured on the controller)
resource "authentik_policy_binding" "esphome_editor_home_access" {
  target  = authentik_application.esphome_editor_home.uuid
  group   = authentik_group.groups["casa_editors"].id
  order   = 0
  timeout = 30
}
