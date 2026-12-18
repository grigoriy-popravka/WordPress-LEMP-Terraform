resource "yandex_vpc_security_group" "wp_sg_vm" {
  name        = "wp-vm-sec-group-popravka-${var.env}"
  network_id  = var.net_id

  dynamic "ingress" {
    for_each = var.port_list
	content {
	  protocol       = "TCP"
      port           = ingress.value
      v4_cidr_blocks = ["0.0.0.0/0"] # Open to the entire internet
	}
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound traffic"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}


resource "yandex_vpc_security_group" "wp_sg_db" {
  name        = "wp-db-sec-group-popravka-${var.env}"
  network_id  = var.net_id

  ingress {
    protocol          = "TCP"
    description       = "Allow MySQL port 3306 ONLY from VM SG"
    security_group_id = yandex_vpc_security_group.wp_sg_vm.id
    port              = 3306
  }

  # no egress block needed. Yandex Cloud Security Groups are stateful. Yandex manages backups, monitoring and updates, security patches
  
  
}

