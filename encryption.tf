# Encrypt OpenTofu state (and plan) at rest with age, so the state can be
# committed to git. Uses the external method from
# https://github.com/josh/tofu-age-encryption (installed at ~/go/bin).
#
# Requires: OpenTofu (tofu), tofu-age-encryption, and the age identity in
# ~/.config/sops/age/keys.txt.
#
# Recovery (no OpenTofu needed):
#   jq -r '.encrypted_data' terraform.tfstate | base64 -d \
#     | age -d -i ~/.config/sops/age/keys.txt | jq .
terraform {
  encryption {
    method "external" "age" {
      encrypt_command = concat(
        [pathexpand("~/go/bin/tofu-age-encryption"), "--encrypt"],
        flatten([for r in local.age_recipients : ["--recipient", r]])
      )
      decrypt_command = [
        pathexpand("~/go/bin/tofu-age-encryption"), "--decrypt",
        "--identity-file", pathexpand("~/.config/sops/age/keys.txt"),
      ]
    }

    state {
      method   = method.external.age
      enforced = true
    }

    plan {
      method   = method.external.age
      enforced = true
    }
  }
}

locals {
  age_recipients = [
    "age19zycawkart4t4l7a238w0n2w0rmw6anjadwv9yr3ce3js4dz3dcqqgkvsw", # angelnu
    "age16krrdc5j8t9pf5qyldhgq59ayjktrkzs6kq730dpu4lpy6gkt9qqd8keur", # mireille
  ]
}
