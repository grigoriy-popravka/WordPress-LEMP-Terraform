variable "service_account_key_file" {
  type        = string
  description = "Path to Yandex service account JSON key"
  default     = "../../authorized_key.json"
}


# the configuration block that defines the required provider (Yandex Cloud) and its source
terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
      }
  }
}

# creates a Yandex Cloud provider and sets the parameters for connecting to Yandex Cloud (the hosting zone)
provider "yandex" {
  zone = "ru-central1-d"
  folder_id = "b1gj343hivu6vvn5dtug"
  service_account_key_file       = var.service_account_key_file
}
