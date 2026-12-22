terraform {
  required_providers {
    local = {
      source = "hashicorp/local"
    }
  }
}

variable "owner" {
  type    = string
  default = "you"
}

variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

resource "local_file" "info" {
  filename = "${path.module}/info-${var.environment}.txt"
  content  = "owner=${var.owner} env=${var.environment}"
}

output "file_path" {
  value = local_file.info.filename
}
