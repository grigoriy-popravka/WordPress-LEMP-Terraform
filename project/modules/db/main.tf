resource "yandex_mdb_mysql_cluster" "wp_cluster" {
  name        = "wp-db-popravka-${var.env}"
  environment = "PRESTABLE"
  network_id  = var.net_id
  version     = "8.0"
  security_group_ids  = [var.sg_id]

  resources {
    resource_preset_id = var.resource_preset
    disk_type_id       = "network-ssd"
    disk_size          = var.disk_size # size in GB 
  }
  
  # The cluster cosnists of 1 host only. No fault tolerance and read scaling(heavy SELECT to the replica host)
  
  host {
    subnet_id = var.subnet_id
	assign_public_ip = false
	zone = var.zone
  }
  
}


resource "yandex_mdb_mysql_database" "wp_database" {
  cluster_id = yandex_mdb_mysql_cluster.wp_cluster.id
  name       = var.db_name
}

resource "yandex_mdb_mysql_user" "wp_database_user" {
  cluster_id = yandex_mdb_mysql_cluster.wp_cluster.id
  name       = var.db_user
  password   = var.db_password

  permission {
    database_name = yandex_mdb_mysql_database.wp_database.name
    roles         = ["ALL"]
  }
}