variable "env" {
  type    = string
  
}

variable "net_id" {
  type    = string
  description = "VPC Network ID"
}

variable "port_list" {
  type    = list
  default = ["80", "443"]
}