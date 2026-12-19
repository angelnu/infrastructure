locals {
  # Manage only entries with a valid MAC; placeholders (e.g. "tbd") are skipped
  # so the provider does not reject them (it validates the MAC).
  users = {
    for user in var.network_clients.hosts :
    user.mac => user
    if user.mac != null && can(regex("^([0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}$", user.mac))
  }
}

resource "unifi_user" "user" {
  for_each = local.users

  mac  = lower(each.key)
  name = each.value.name

  #Disabled -> requires an Unifi gateway
  #fixed_ip = each.value.ip != "" ? each.value.ip : null

  # append an optional additional note
  note = trimspace("${each.value.note != null ? each.value.note : ""}\n\nmanaged by TF")

  allow_existing         = true
  skip_forget_on_destroy = false
}
