resource "unifi_device" "switch_e_livingroom" {
  mac  = "70:a7:41:7e:33:da"
  name = "Switch E Livingroom"
  site = "default"
  port_override {
    name   = "TBD"
    number = 1
  }
  port_override {
    name   = "Lorawan GW"
    number = 2
  }
  port_override {
    name   = "Homematic GW"
    number = 3
  }
  port_override {
    name   = "pve4"
    number = 4
  }
  port_override {
    name   = "Alicia"
    number = 5
  }
  port_override {
    name   = "Switch-TV"
    number = 6
  }
  port_override {
    name                = "Mikroktik-bond"
    number              = 7
    op_mode             = "aggregate"
    aggregate_num_ports = 2
  }
  port_override {
    name                = "SFP+ 1"
    number              = 9
    op_mode             = "aggregate"
    aggregate_num_ports = 2
  }
}



resource "unifi_device" "switch_living_room" {
  mac  = "9c:05:d6:5e:cd:c6"
  name = "Switch Livingroom TV up"
  site = "default"
  port_override {
    name   = "Switch Livingroom TV down"
    number = 1
  }
  port_override {
    name   = "pikvm"
    number = 2
  }
  port_override {
    name   = "Livingroom Google TV up"
    number = 3
  }
  port_override {
    name   = "Switch E LivingRoom"
    number = 8
  }
}



resource "unifi_device" "switch_livingroom_tv" {
  mac  = "74:fa:29:3a:93:b8"
  name = "Switch Livingroom TV down"
  site = "default"
}
