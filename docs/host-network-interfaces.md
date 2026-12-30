# Host network interfaces — naming convention and port map

Standard roles for the physical Ethernet ports of the hypervisor fleet (`pve1`..`pve6`),
so a given NIC can be recognised by name without opening the chassis.

## Naming convention

| Name | Role | Typical hardware |
|------|------|------------------|
| `ether0` | Primary / **onboard** motherboard port | Onboard 2.5GbE (igc / I22x) |
| `ether1` | Secondary port | NIC on a daughterboard / M.2 add-in card, **or a USB ethernet adapter** |
| `ether2`+ | Further add-in ports, in slot order | Additional adapters |

Rules of thumb for this rack:

- Dual-homed hosts run one leg per MLAG switch: **`ether0` → `servers-switch-down`, `ether1` → `servers-switch-up`**
  (both switches are MikroTik CRS310-8G+2S+, MLAG pair: `servers-switch-up` = `192.168.10.153`,
  `servers-switch-down` = `192.168.10.155`; the MLAG port pairs use the **same** `etherN` on both boxes).
  Identities were renamed 2026-12-25 (`servers-1` → `servers-switch-up`, `servers-2` → `servers-switch-down`); short forms `up` / `down` are used in the tables below.
- "Onboard" is inferred from the original cabling: the leg that was factory/original-cabled to
  `servers-switch-down` is the onboard port. Marked `[VERIFY]` where the chassis was never opened to confirm.
- A **future USB ethernet adapter** (replacing the dead secondary NIC of `pve2`) takes the
  `ether1` role.

### Kernel-level naming (planned implementation)

Current kernel interface names are still opaque (`enp87s0`, `nic0`, ...). The intended
implementation, to be applied per host in a maintenance window:

- Use a systemd `.link` file per MAC to force `Name=ether0` / `Name=ether1` (match on
  `MACAddress=`, so names survive re-slots and driver reloads).
- For USB adapters prefer the kernel's MAC-based name policy (`enx<mac>`), which is stable
  across replugs, and alias it to the `ether1` role the same way.
- Keep bond membership expressed with the new names in `/etc/network/interfaces`
  (`bond-slaves ether0 ether1`) — update the file **before** rebooting after a rename.
- Disable USB autosuspend (`usbcore.autosuspend=-1`) for USB NICs used as bond members.

## Per-host port map

Wiring as of 2026-12-25. "MLAG slot" is the port number on both CRS310 switches.

| Host | Kernel if | Controller | Role | Physical role | MLAG slot → switches | Notes |
|------|-----------|------------|------|---------------|----------------------|-------|
| pve1 | `ether0` (ex-`enp87s0`) | Intel igc 2.5G | `ether0` | onboard `[VERIFY]` | `ether1` → down-ether1 + up-ether1 | primary leg; **old cable flaps, replacement pending** |
| pve1 | `ether1` (ex-`enp88s0`) | Intel igc 2.5G | `ether1` | add-in `[VERIFY]` | `ether1` → up-ether1 | replaced cable 2026-12-25, stable |
| pve2 | `ether0` (ex-`nic0`) | Intel I226-V | `ether0` | onboard `[VERIFY]` | `ether2` → down-ether2 + up-ether2 | currently cross-cabled to **up-ether2** (new cable); intended home is down-ether2 |
| pve2 | `ether1` (ex-`nic1`) | Intel I225-LM | `ether1` | add-in/M.2 `[VERIFY]` | `ether2` → up-ether2 | PHY **revived 2026-12-26** after PSU power-cycle + fresh cables (autotest 5/5 PASS incl. Link) — on probation, USB-adapter fallback only if it lapses |
| pve3 | `ether0` (ex-`enp2s0`) | Intel I226-V | `ether0` | onboard `[VERIFY]` | `ether3` → down-ether3 + up-ether3 | both legs healthy |
| pve3 | `ether1` (ex-`enp3s0`) | Intel I226-V | `ether1` | secondary `[VERIFY]` | `ether3` → up-ether3 | both legs healthy |
| pve4 | `ether0` (ex-`enp89s0`) | Intel I225-LM | `ether0` | onboard | `ether4` → down-ether4 (leg 1) | originally a direct UniFi uplink; re-cabled to servers-switch-down slot 4 (burst-traffic-verified 2026-12-30); reached the house LAN via the ether8 trunk while single-legged; rename 2026-12-25; **MLAG conversion 2026-12-26 → DONE 2026-12-30** (armed on both switches with `mlag-id=1004`, reverted during the mixed-speed churn, completed when the USB leg joined) |
| pve4 | `ether1` (ex-`enx00e04c68624a`) | Realtek RTL8156 USB 2.5G | `ether1` | USB add-in | `ether4` → up-ether4 (leg 2) | plugged 2026-12-30; MAC `00:e0:4c:68:62:4a` matched in `11-ether1.link` (udev **add** event renames — `change` does not), `usbcore.autosuspend=-1` persisted via grub; **Speed 2500 verified BEFORE flipping to `802.3ad`**: single aggregator with the shared MLAG partner on both CRS310, 90 s watch = 0 error deltas, 0 % ping loss, no switch topology changes |
| pve5 | `ether0` (ex-`enp3s0`) | Intel I225-V | `ether0` | onboard | house LAN switch (UniFi) | **no bond**; 6-port board, only this one up |
| pve5 | `ether1` (ex-`enp5s0`) | Intel I225-V | — | onboard | router LAN port | second active port (policy/guest path) |
| pve6 | `ether0` (ex-`nic0`) | Intel I226-V | `ether0` | onboard `[VERIFY]` | `ether6` → down-ether6 + up-ether6 | both legs healthy |
| pve6 | `ether1` (ex-`nic1`) | Intel I226-V | `ether1` | secondary `[VERIFY]` | `ether6` → up-ether6 | both legs healthy |

Switch port usage (MLAG pairs, same number on both CRS310 boxes):

| Slot | servers-switch-up | servers-switch-down | Use |
|------|-----------|-----------|-----|
| 1 | pve1 leg 2 | pve1 leg 1 | pve1 |
| 2 | pve2 leg 2 | pve2 leg 1 | pve2 |
| 3 | pve3 leg 2 | pve3 leg 1 | pve3 |
| 4 | pve4 leg 2 (USB) | pve4 leg 1 (onboard) | pve4 MLAG pair (bond completed 2026-12-30) |
| 5 | empty | empty | spare |
| 6 | pve6 leg 2 | pve6 leg 1 | pve6 |
| 7 | NAS leg | NAS leg | storage NAS |
| 8 | house LAN trunk | house LAN trunk | LAN uplink |
| SFP+ 1/2 | MLAG peer-link | MLAG peer-link | 2×10G DAC |

## How to identify a physical port without opening the chassis

1. `ethtool -P <iface>` — permanent MAC (not overridden by bonding).
2. `ethtool -p <iface>` — flash the port LED (not supported by the `igc` driver today).
3. Switch side: LLDP/MNDP neighbour path or the FDB entry for the host MAC tells you the
   `servers-N etherM` port the cable lands on.
4. Last resort: match the permanent MAC against the sticker on the chassis label to
   confirm which port is the onboard one (closes the `[VERIFY]` entries).

## Open items

- Confirm the `[VERIFY]` rows when a chassis is next opened (sticker MAC test).
- ~~Apply the `etherN` renames~~ — **done 2026-12-25 on ALL 6 hosts** (runtime rename + `systemd` `.link` by MAC + `/etc/network/interfaces` updated in place; per-host backups `*.bak-naming-20261225`).
- `pve5`: the `enp3s0.3` / `vmbr0v3` pair exists **only at runtime** (no stanza anywhere) — it will vanish at the next `pve5` reboot; formalise it into `/etc/network/interfaces` (vlan-raw-device `ether0`, vlan-id 3) or confirm it is obsolete.
- `pve1`: replace the flapping primary cable (`servers-switch-down ether1`).
- ~~Day-2 (2.5G USB adapter for pve4)~~ — **done 2026-12-30**: RTL8156 enrolled as `ether1` (`.link` by MAC + `usbcore.autosuspend=-1` in grub), Speed 2500 confirmed, bond flipped `active-backup` → `802.3ad`; both slaves in one aggregator with the shared MLAG partner; 90 s watch clean (0 error deltas, 0 % loss, switch `bond4` no topology changes). **Leftover**: physical failover test (unplug each leg once while pinging).