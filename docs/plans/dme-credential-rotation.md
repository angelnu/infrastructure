# DNS Made Easy credential rotation (Nov/Dec 2026 incident)

Last updated: 2026-12-19.

## Background

- DNS Made Easy maintenance of **2026-11-28** (the "earlier update" the
  follow-up e-mail refers to): **every account password must be reset** and
  **all currently issued API keys must be regenerated** (announcement
  2026-11-29). Rotating a key invalidates the old one.
- Follow-up e-mail: finish three items by **2026-12-05 21:00 UTC** —
  secondary (AXFR/IXFR) TSIG keys, dynamic-record update secrets, and
  e-mail-integration (SMTP) passwords. DME said it will *invalidate the
  dynamic record secrets* at that time.

## What applies to this repository

| Provider feature | Used here? | Where |
| --- | --- | --- |
| AXFR/IXFR (secondary TSIG) | No | — |
| Dynamic record updates (DDNS) | **Yes** | `settings/domains.yaml`, `settings/vyos.yaml` |
| E-mail integration (SMTP account) | No | — |
| Account password + API keys (2026-11-28) | **Yes (API keys)** | `settings/secrets.yaml` |

## Findings (verified 2026-12-19)

- The DME account has **five** dynamic `A` records in `angelnu.com`:
  `casa96-dyndns` (168068127), `casa96-ha` (206684977), `reinsburg128`
  (166849512), `madrid` (166849513), `pueblo` (166849514).
- Terraform manages **four** of them; **`casa96-ha` is not in Terraform** — it
  is the record the VyOS router updates (`common.dynamic_dns.host-name` =
  `206684977`).
- DME **already invalidated** the old dynamic-record secrets. Verified with the
  DDNS servlet (rate-checks the password, passes the record's current IP so no
  change is made): the previously stored 8-digit password returns
  `error-auth`, while the current per-record password returned by the API
  returns `success`.
- The current, valid per-record passwords are exposed by the DME API
  (`password` field of a dynamic record).

## State after 2026-12-19

Done (committed to `settings/*.yaml`, SOPS-encrypted):

1. `settings/secrets.yaml` — new API key/secret applied (provider authenticates,
   API returns HTTP 200).
2. `settings/domains.yaml` — the four managed records' `password` synced to the
   current DME values (`scripts/dme-sync-ddns.py`).
3. `settings/vyos.yaml` — `common.dynamic_dns.password` synced to the current
   `casa96-ha` password; the router credentials now return `success`.

Pending (must run where the DME provider is built — see caveat):

    terraform init && terraform plan && terraform apply

## Change points

| # | File | SOPS path | Value |
| - | ---- | --------- | ----- |
| 1 | `settings/secrets.yaml` | `["dnsmadeeasy"]["credentials"]["api_key"]` | regenerated API key |
| 2 | `settings/secrets.yaml` | `["dnsmadeeasy"]["credentials"]["secret_key"]` | regenerated API secret |
| 3 | `settings/vyos.yaml` | `["common"]["dynamic_dns"]["password"]` | `casa96-ha` DDNS password |
| 4 | `settings/domains.yaml` | `["domains"][4]["records"][4..7]["password"]` | per-record DDNS passwords |

`["domains"][4]` is `angelnu.com`. Note the records no longer share one
password — DME generated a distinct value per record.

## Scripts

- `scripts/dme-api-check.py` — signed, read-only API ping (HTTP status only).
- `scripts/dme-sync-ddns.py` — re-sync the current per-record DDNS passwords
  from DME into the SOPS files (idempotent; `--dry-run` supported).
- `scripts/rotate-dme-secrets.sh` — alternative: set *your own* new DDNS
  password + API keys instead of adopting DME's generated ones.

## Caveat: the DME provider is a local build

`~/.terraformrc` has a `dev_overrides` entry mapping `DNSMadeEasy/dme` to a
local binary (`/home/angel/go/bin`). The published provider (registry, 1.0.8)
does **not** support the `init_value` argument used in
`terraform/dnsmadeeasy/records.tf`, so `terraform plan/apply` only works with
that local build present. Build/install it (or point `dev_overrides` at the
correct path) before applying.

## Verify

```bash
python3 scripts/dme-api-check.py          # expect: API OK (200)
ssh casa 'show service dns dynamic'       # router updating the record
terraform plan -target=module.dnsmadeeasy # no unexpected drift on passwords
```

## Update — provider installed, plan green (2026-12-19)

- Local DME provider built from `~/code/terraform-provider-dme` (fork
  `angelnu/terraform-provider-dme`, branch `master` @ `dafea87`, the one that
  supports `init_value`) and installed to `~/go/bin/terraform-provider-dme`,
  satisfying the `dev_overrides` entry.
- `terraform plan -target=module.dnsmadeeasy` → **No changes** — the SOPS config
  already matches DME.
- `terraform plan -target=module.vyos` → the actual DDNS fix is only
  `dynamic_dns.password` on `common_primary` + `common_secondary` (the stored
  old value → the record's current DDNS password). The same plan also carries
  **unrelated, pre-existing drift** to be applied at the user's discretion:
  `cloudflare_container`, `failover_routes`, `http_api`,
  `system_dns_static_host_mapping`.

Surgical apply of just the DDNS password on both routers:

```bash
terraform apply \
  -target=module.vyos.module.common_primary.vyos_config_block_tree.dynamic_dns \
  -target=module.vyos.module.common_secondary.vyos_config_block_tree.dynamic_dns
```

Note: the `vyos_config_block_tree.configs` map is not marked sensitive, so
`terraform plan/apply` prints the DDNS password in clear text — avoid logging it.

## Update — SOPS moved from PGP to age (2026-12-19)

`.sops.yaml` now encrypts with a single **age** recipient
(`age19zycawkart4t4l7a238w0n2w0rmw6anjadwv9yr3ce3js4dz3dcqqgkvsw`, present on
this workstation and on `casa`). The five `settings/*.yaml` files were
re-wrapped with `sops updatekeys -y` — data unchanged, only the key wrapping;
the PGP recipient was removed. `sops` and the `carlpett/sops` Terraform
provider read the age key from `~/.config/sops/age/keys.txt` (the default
path, no env var needed). Only this repository changed; other repos (e.g.
`k8s-gitops`) keep their own `.sops.yaml`.
