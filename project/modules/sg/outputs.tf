output "wp_vm_security_group_id" {
  value = yandex_vpc_security_group.wp_sg_vm.id
}

output "wp_db_security_group_id" {
  value = yandex_vpc_security_group.wp_sg_db.id
}