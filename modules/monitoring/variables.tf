variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "project_name" {
  type = string
}

variable "vmss_id" {
  type = string
}

variable "alert_email" {
  type = string
}

variable "cpu_threshold" {
  type    = number
  default = 80
}

variable "servicebus_namespace_id" {
  type = string
}

variable "lb_id" {
  type = string
}