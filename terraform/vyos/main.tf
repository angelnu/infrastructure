terraform {
  required_providers {
    vyos = {
      #source = "angelnu/vyos"
      source  = "angelnu/vyos"
      version = "0.4.0"
    }
    http = {
      source  = "hashicorp/http"
      version = ">= 3.0"
    }
  }
}

# GitHub publishes its packages/CDN prefix list; fetched once per plan/apply so
# the ghcr route set self-refreshes whenever terraform runs.
data "http" "github_meta" {
  url             = "https://api.github.com/meta"
  request_headers = { Accept = "application/vnd.github+json" }
}

locals {
  github_registry_prefixes = distinct(jsondecode(data.http.github_meta.response_body).packages)
}

// primary
provider "vyos" {
  url   = var.config.primary.api.url
  key   = var.config.primary.api.key
  alias = "primary"
}

module "deepmerge_primary" {
  source = "Invicton-Labs/deepmerge/null"
  maps = [
    var.config.common,
    # ghcr route prefixes (data.http.github_meta) merged into the shared block
    {
      registry_via_madrid = merge(
        try(var.config.common.registry_via_madrid, {}),
        { prefixes = local.github_registry_prefixes }
      )
    },
    var.config.primary
  ]
}
module "common_primary" {
  source = "./common"

  config          = module.deepmerge_primary.merged
  config_raw      = var.config
  network_clients = var.network_clients
  domains         = var.domains
  domains_common  = var.domains_common

  providers = {
    vyos = vyos.primary
  }
}

// Secondary
provider "vyos" {
  url   = var.config.secondary.api.url
  key   = var.config.secondary.api.key
  alias = "secondary"
}

module "deepmerge_secondary" {
  source = "Invicton-Labs/deepmerge/null"
  maps = [
    var.config.common,
    # ghcr route prefixes (data.http.github_meta) merged into the shared block
    {
      registry_via_madrid = merge(
        try(var.config.common.registry_via_madrid, {}),
        { prefixes = local.github_registry_prefixes }
      )
    },
    var.config.secondary
  ]
}
module "common_secondary" {
  source = "./common"

  config          = module.deepmerge_secondary.merged
  config_raw      = var.config
  network_clients = var.network_clients
  domains         = var.domains
  domains_common  = var.domains_common
  providers = {
    vyos = vyos.secondary
  }
}

