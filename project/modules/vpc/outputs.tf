output "network_wp_id" {
  value = yandex_vpc_network.network_wp.id
}

output "subnet_wp_db_id" {
  value = yandex_vpc_subnet.subnet_wp_db.id
}

output "subnet_wp_vm_id" {
  value = yandex_vpc_subnet.subnet_wp_vm.id
}