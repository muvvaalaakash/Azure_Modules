variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "project_name" {
  type = string
}

variable "servicebus_sku" {
  type    = string
  default = "Standard"
}