# Encrypted OpenTofu state (age)

Adopted: 2026-12-19.

## Why

The state file (previously plain `terraform.tfstate`, git-ignored) contains
secrets **in clear**: the decrypted values of the `sops_file` data sources
(DNS Made Easy API key/secret, the dynamic-DNS passwords, UniFi / Proxmox /
Authentik credentials). It is now encrypted at rest and **tracked in git**.

## How

- **OpenTofu** (`tofu`) replaces `terraform` for this repo. `terraform` can no
  longer read the state (it is age-encrypted).
- `encryption.tf` enables OpenTofu state/plan encryption using the `external`
  method from [josh/tofu-age-encryption](https://github.com/josh/tofu-age-encryption)
  with the **age** key(s) in `~/.config/sops/age/keys.txt`.
- Recipients: `angelnu`, `mireille`.
- `terraform.tfstate` (encrypted) is tracked; the plaintext backups
  (`*.tfstate.*`) stay ignored (`.gitignore`).

## Requirements (every machine that runs tofu: workstation, casa)

1. OpenTofu (`tofu`), v1.10+.
2. `go install github.com/josh/tofu-age-encryption@latest`
   → `~/go/bin/tofu-age-encryption` (the path used in `encryption.tf` via
   `pathexpand`).
3. The age identity in `~/.config/sops/age/keys.txt`.
4. The `dev_overrides` entry for the custom `dme` provider in `~/.terraformrc`
   (OpenTofu reads the Terraform CLI config file too).

## Daily workflow

```sh
git pull                                  # bring the encrypted state
tofu init                                 # once per machine
tofu plan
tofu apply
git add terraform.tfstate && git commit   # publish the new state
```

Do **not** run `tofu apply` from two machines concurrently — git provides no
locking and the state would be overwritten.

## Recovery without OpenTofu

```sh
jq -r '.encrypted_data' terraform.tfstate | base64 -d \
  | age -d -i ~/.config/sops/age/keys.txt | jq .
```

## Rolling back to an unencrypted state

Add `method "unencrypted" "migrate" {}` and a `fallback` block in
`encryption.tf`, run `tofu apply`, then remove the encryption block. See
<https://opentofu.org/docs/language/state/encryption/>.
