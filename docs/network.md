# Network

## Overview

The core of the network is a set of [Vyos routers] configured in HA mode and able to leverage 2 WAN connections. The Vyos currently
active is also listing for incoming wireguard connections.

![Network overview](pictures/home-network.drawio.svg)

The home network is divided in non overlapping segments so, beyond the WANs, all IPs are routable. This allows:

- remote devices connected via wireguard to casa96 connect to devices in casa128
- Madrid devices to connect to WAN devices

## Physical network with Unifi

The casa97 phisicall network is implemented with Unifi switches. This allows to:
- assign switch ports to a subnetwork/VLAN
- discover where devices are connected to

## List of network devices

Known devices are assigned static IP addresses.

### Known devices

There are different types:

- `192.168.0.0/24` for those known devices using hardcoded IPs
- `192.168.1.0/24` for production K8S services using hardcoded IPs
- `192.168.2.0/24` for those known devices using DHCP
- `192.168.4.0/24` for Proxmox nodes using hardcoded IPs
- `192.168.11.0/24` for staging K8S services using hardcoded IPs

Known devices are listed under the [network_clients.yaml file](../settings/network_clients.yaml) with their MAC and IP addresses. This file
is used for Unifi and the Vyos DHCP/DNS server. This allows pinging them with under `<device name>` or `<device name>.lan`

K8S services are assigned their IPs within their [Gitops Flux configuration](https://github.com/fluxcd/flux2):

- [production](https://github.com/angelnu/k8s-gitops/blob/main/settings/production/settings.yaml)
- [staging](https://github.com/angelnu/k8s-gitops/blob/main/settings/staging/settings.yaml)

### Unknown devices

They get IPs assigned via DCHP from the `192.168.10.0/24` range
## GitHub image traffic via the Madrid WireGuard tunnel

Solo GitHub images (ghcr.io / `packages` prefixes) are routed through the
Madrid WireGuard peer, with automatic fallback to the WAN defaults when the
tunnel or the Madrid router stops answering.

- **Toggle**: `registry_via_madrid` in [settings/vyos.yaml](../settings/vyos.yaml)
  (`enabled`, `peer`, `nexthop`, `check_target`)
- **Code**: `terraform/vyos/common/registry_via_madrid.tf` (locals) + the
  conditional merge inside the `failover_routes` block of
  `terraform/vyos/common/routes.tf`. The allowed-ips gate in
  `terraform/vyos/common/wireguard.tf` opens `0.0.0.0/0` on the peer when
  `tv_via_madrid` **or** `registry_via_madrid` is enabled.
- **Prefixes**: fetched at plan time from `https://api.github.com/meta`
  (`data "http" "github_meta"` in `terraform/vyos/main.tf`, field
  `packages`, currently 32 prefixes) and injected into both routers'
  configs via deepmerge, so each `apply` refreshes the set.
- **Mechanism**: one `protocols failover route <prefix>/32 next-hop
  192.168.101.1 interface wg01 onlink check target 192.168.101.1` per
  prefix in the **main** table. The `vyos-failover` daemon pings the
  target every ~10 s (routes are visited round-robin, full cycle ≈ 7 min
  after a config change): check passes → route installed (`proto
  failover`); check fails → route withdrawn within one check interval and
  the traffic longest-prefix-matches back to the WAN defaults.
- **`onlink` is mandatory**: wg01 is a P2P/NOARP interface and the kernel
  rejects the insert with `Nexthop has invalid gateway` without it (the
  failure is silent, only visible with the daemon's debug flag).
- **Verified 2026-12-28**: all 32 routes in the FIB via `wg01`, traceroute
  to ghcr prefixes leaves through Madrid (control traffic unchanged), 64
  MB GHCR blob download ≈ 29 MB/s over the tunnel, and the fallback was
  observed live while an earlier wrong next-hop made the checks fail.
- **Madrid side** masquerades all home LAN subnets and answers ICMP on
  `192.168.101.1` (≈39 ms); `192.168.100.1` does *not* respond.
