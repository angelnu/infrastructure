# Route GITHUB IMAGE (ghcr / packages) downloads through the Madrid WireGuard
# peer, with automatic fallback to the default WAN routes.
#
#   * the `madrid` peer additionally permits 0.0.0.0/0 (see wireguard.tf)
#   * ONE failover route per GitHub `packages` prefix is added to the MAIN
#     table: healthy -> via wg01; the health-check failing -> VyOS removes the
#     route -> longest-prefix match falls through to the WAN failover defaults
#     (fallback window = check timeout, default 10s)
#   * prefixes are fetched from https://api.github.com/meta at plan time
#     (terraform/vyos/main.tf, injected into this config block by deepmerge)
#
# Values in settings/vyos.yaml:
#   registry_via_madrid: {enabled, peer, nexthop, check_target}

locals {
  registry_via_madrid         = try(var.config.registry_via_madrid, {})
  registry_via_madrid_enabled = try(local.registry_via_madrid.enabled, false)
  registry_via_madrid_peer    = try(local.registry_via_madrid.peer, "madrid")
  registry_next_hop           = try(local.registry_via_madrid.nexthop, "")
  registry_check_target       = try(local.registry_via_madrid.check_target, "")
  registry_prefixes           = try(local.registry_via_madrid.prefixes, [])
}
