variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "project_name" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "vmss_sku" {
  type = string
}

variable "vmss_instance_count" {
  type = number
}

variable "admin_username" {
  type = string
}

variable "admin_password" {                    # ← CHANGED FROM SSH KEY
  description = "Admin password for VMs"
  type        = string
  sensitive   = true
}

variable "lb_backend_address_pool_id" {
  type = string
}

variable "node_port" {
  type    = number
  default = 5656
}

variable "github_repo" {
  type = string
}

variable "mongo_db_name" {
  type = string
}