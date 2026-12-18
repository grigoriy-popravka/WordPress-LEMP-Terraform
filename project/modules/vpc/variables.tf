variable "env" {
  type        = string
  description = "Target environment (dev or prod)"
}

variable "cidr_block_vm" {
  type        = list(any)
  description = "CIDR block for Application Subnet"
}

variable "cidr_block_db" {
  type        = list(any)
  description = "CIDR block for Database Subnet"
}