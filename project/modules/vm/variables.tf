variable "env" {
  type    = string
  default = "dev"
}
 

variable "subnet_id" {
  type    = string
}

variable "sg_id" {
  type    = string
}

variable "cores" {
  type    = number
  default = 2
}

variable "memory" {
  type    = number
  default = 2
}

variable "ssh_public_key_path" {
  type    = string
  default = "/opt/project/.ssh/wp_vm_key.pub"
}

variable "db_host" { 
  type = string
}

variable "db_user" {
  type = string
  default = "wp_db_user_dev"
}

variable "db_password" {
  type = string
  default = "qwerty123!"
}

variable "db_name" { 
  type = string
  default = "wordpress"
}