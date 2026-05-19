variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "project_name" {
  type = string
}

variable "app_port" {
  type    = number
  default = 80
}

variable "health_probe_path" {
  type    = string
  default = "/"
}