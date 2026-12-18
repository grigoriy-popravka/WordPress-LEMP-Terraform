variable "env" {
  type    = string
}

variable "zone" {
  type = string
  default = "ru-central1-d"
}

variable "subnet_id" {
  type    = string
}

variable "net_id" {
  type    = string
}

variable "sg_id" {
  type    = string
}

variable "resource_preset" {
  type    = string
  default = "s2.small"
}

variable "disk_size" {
  type    = number
  default = 20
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



