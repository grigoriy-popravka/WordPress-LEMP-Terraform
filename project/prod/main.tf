module "vpc" {
  source         = "../modules/vpc"
  env            = "prod"
  cidr_block_vm  = ["10.0.1.0/24"]
  cidr_block_db  = ["10.0.2.0/24"]
}

module "sg" {
  source      = "../modules/sg"
  env         = "prod"
  net_id      = module.vpc.network_wp_id
  port_list   = ["80", "443"]
}

module "db" {
  source            = "../modules/db"
  env               = "prod"
  zone              = var.zone
  net_id            = module.vpc.network_wp_id
  subnet_id         = module.vpc.subnet_wp_db_id
  sg_id             = module.sg.wp_db_security_group_id
  db_name           = "wordpress_prod"
  db_user           = "wpuser_prod"
  db_password       = "ProdSecretPassword123!"
  disk_size  	    = 10
}

module "vm" {
  source                 = "../modules/vm"
  env                    = "prod"
  ssh_public_key_path    = "../modules/.ssh/wp_vm_key.pub"
  subnet_id              = module.vpc.subnet_wp_vm_id
  sg_id                  = module.sg.wp_vm_security_group_id
  cores                  = 2
  memory                 = 4
  db_host                = module.db.wp_db_internal_host
  db_name                = "wordpress_prod"
  db_user                = "wpuser_prod"
  db_password            = "ProdSecretPassword123!"
}