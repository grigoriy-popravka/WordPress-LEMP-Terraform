resource "yandex_vpc_network" "network_wp" {
  name = "network-popravka-${var.env}-wp"
  description = "VPC for WordPress deployment"
}

resource "yandex_vpc_subnet" "subnet_wp_vm" {
  name           = "subnet-popravka-${var.env}-wp-vm"
  network_id     = yandex_vpc_network.network_wp.id
  v4_cidr_blocks = var.cidr_block_vm
}

resource "yandex_vpc_subnet" "subnet_wp_db" {
  name           = "subnet-popravka-${var.env}-wp-db"
  network_id     = yandex_vpc_network.network_wp.id
  v4_cidr_blocks = var.cidr_block_db
}

