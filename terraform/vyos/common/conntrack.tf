resource "vyos_config_block_tree" "service_conntrack_sync" {

  path = "service conntrack-sync"

  configs = {
    // group for interface
    "accept-protocol"                             = jsonencode(["udp", "icmp", "tcp"])
    "failover-mechanism vrrp sync-group"          = "MAIN"
    "interface ${var.config.networks.lan.device}" = ""
    "mcast-group"                                 = "224.0.0.50"
  }
  depends_on = [
    vyos_config_block_tree.high_availability_vrrp
  ]
  timeouts {
    create  = "60m"
    update  = "60m"
    delete  = "60m"
    default = "60m"
  }
}

# Enable per-flow byte accounting (net.netfilter.nf_conntrack_acct=1) so the
# routers report per-client traffic via `show conntrack table ipv4`. Consumed
# by the read-only vyos-dashboard UI.
resource "vyos_config_block_tree" "conntrack_flow_accounting" {
  path = "system conntrack"

  configs = {
    "flow-accounting" = ""
  }
}
