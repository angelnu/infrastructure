# Optional: send the living-room LG TV's INTERNET traffic through the Madrid
# WireGuard peer for a few weeks a year. Toggle `tv_via_madrid.enabled` in
# settings/vyos.yaml and apply.
#
#   * the `madrid` peer additionally permits 0.0.0.0/0 (see wireguard.tf)
#   * the TV's traffic (except private destinations) is sent to a dedicated
#     routing table whose default route points at the WireGuard interface
#   * everything else (home LAN, the other peers) keeps using the main table

locals {
  tv_via_madrid         = try(var.config.tv_via_madrid, {})
  tv_via_madrid_enabled = try(local.tv_via_madrid.enabled, false)
  tv_via_madrid_peer    = try(local.tv_via_madrid.peer, "")
  tv_via_madrid_table   = try(local.tv_via_madrid.table, 100)
  tv_via_madrid_exclude = try(local.tv_via_madrid.exclude, "192.168.0.0/16")
  tv_via_madrid_ips     = try(local.tv_via_madrid.ips, [])
}

resource "vyos_config_block_tree" "tv_via_madrid" {
  count = local.tv_via_madrid_enabled ? 1 : 0
  path  = "policy route tv_via_madrid"

  configs = merge(
    # One rule per TV address (VyOS treats `source address` as a single value
    # per rule). Keys follow the provider's canonical shape: the key ends at
    # the leaf, its value is the leaf value.
    merge([for idx, ip in local.tv_via_madrid_ips : {
      "rule ${10 + idx} source address" = ip
      "rule ${10 + idx} description"    = "LG TV living room (${ip}) -> Madrid WireGuard"
      # keep private destinations on the main table
      "rule ${10 + idx} destination address" = "!${local.tv_via_madrid_exclude}"
      "rule ${10 + idx} set table"           = tostring(local.tv_via_madrid_table)
    }]...),
    # VyOS only emits the nftables jump into the policy-route chain for the
    # interfaces listed at the ROUTE level (`conf.interface`); without it the
    # chain exists but is never reached. LAN interface + its VRRP interface.
    # Multi-valued node -> one key with a JSON list (matches the provider read form).
    {
      "interface" = jsonencode([
        var.config.networks.lan.device,
        "${var.config.networks.lan.device}${var.config.networks.lan.vrrp.nic_suffix}",
      ])
    },
  )

  depends_on = [
    vyos_config_block_tree.vpn_wireguard
  ]
  timeouts {
    create  = "60m"
    update  = "60m"
    delete  = "60m"
    default = "60m"
  }
}

resource "vyos_config_block_tree" "tv_via_madrid_route" {
  count = local.tv_via_madrid_enabled ? 1 : 0
  path  = "protocols static table ${local.tv_via_madrid_table} route"

  configs = {
    # `interface <dev>` is a presence node -> key carries the device, value is ""
    "0.0.0.0/0 interface ${var.config.wireguard.device}" = ""
  }

  depends_on = [
    vyos_config_block_tree.vpn_wireguard
  ]
  timeouts {
    create  = "60m"
    update  = "60m"
    delete  = "60m"
    default = "60m"
  }
}
