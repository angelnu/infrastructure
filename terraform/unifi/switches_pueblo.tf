resource "unifi_device" "switch_pueblo_buardilla" {
  mac  = "74:fa:29:5f:40:9a"
  name = "Pueblo Switch Buardilla"
  site = "default"
}


# --- additional Pueblo devices (imported from the controller) ---
# NOTE: updating an AP with this provider fails (api.err.Invalid) because it always
# sends an empty "port_overrides" (see filipowm/terraform-provider-unifi#189).
# The resource is imported and in sync; make AP changes in the UniFi UI until fixed.
resource "unifi_device" "pueblo_ap_bar" {
  mac  = "60:22:32:8f:bb:be"
  name = "Pueblo AP Bar"
  site = "default"
}

# NOTE: updating an AP with this provider fails (api.err.Invalid) because it always
# sends an empty "port_overrides" (see filipowm/terraform-provider-unifi#189).
# The resource is imported and in sync; make AP changes in the UniFi UI until fixed.
resource "unifi_device" "pueblo_ap_garage" {
  mac  = "ac:8b:a9:2e:f6:51"
  name = "Pueblo AP Garage"
  site = "default"
}

resource "unifi_device" "pueblo_switch_edu" {
  mac  = "d8:b3:70:ff:fa:f1"
  name = "Pueblo Switch Edu"
  site = "default"
}

resource "unifi_device" "pueblo_switch_javi" {
  mac  = "d8:b3:70:ff:fa:b7"
  name = "Pueblo Switch Javi"
  site = "default"
}
