# AppDaemon / HA known-warning catalogue (cosmetic — DO NOT chase)

Reference list so recurring log noise is recognised as benign instead of re-investigated.
Compiled 2026-12-28 after the double maintenance marathon of Dec 25-27.

| Warning / error | Where | Meaning | Action |
|---|---|---|---|
| `Invalid callback handle ... in cancel_timer() from app dimmer_*` | AppDaemon | Timer cancelled twice / raced between motion callbacks; handle already gone | none (cosmetic race) |
| `Ignoring valve climate.*_valve_*` | AppDaemon (`boiler_*_apartment`) | Thermostat valves filtered by app logic (rooms intentionally skipped) | none |
| `Excessive time spent in callback ... (limit=10.0s)` | AppDaemon | Callback exceeded 10 s (slow `set_temp_by_callback` to ccu) | watch only; frequent → check CCU congestion |
| `Timed out [0:00:10] waiting for request call_service ...` | AppDaemon HASS plugin | Occasional HA API stall (seen once during heavy maintenance) | repeated bursts → check HA pod health |
| `Failed to read ... registers / No response received` + `bad register ... disabled` | `solis_modbus` (HA) | Solar inverter Modbus register map drift/timeouts; integration auto-disables bad registers | periodic; update integration/register map when annoyed |
| `custom integration XXX has not been tested by HA` / deprecated-constant warnings | HA loader (`homematicip_local`, `var`, `ef_ble`, ...) | HACS integrations on newer HA core | ignore until 2027+ removals listed |
| `database is locked` / WAL churn | (none currently) | — | — |
| `probably a loop` broadcast warnings on MikroTik ether* after link-up | switches | STP topo-change storms on re-plug; self-clear | ignore during rack work; persistent → look for loop |

Not in this list (real incidents, already resolved): Ceph OSD-loss (Aug 21 / Dec 25), Gateway DNS timeouts (`ghcr.io lookup 192.168.2.1:53`), CSI `globalmount: permission denied` on worker0 (open item), `watering.py` old `homematic` domain error (open backlog).
