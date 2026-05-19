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

variable "autoscale_min" {
  type    = number
  default = 2
}

variable "autoscale_max" {
  type    = number
  default = 10
}

variable "autoscale_default" {
  type    = number
  default = 3
}

variable "scale_out_cpu_threshold" {
  type    = number
  default = 75
}

variable "scale_in_cpu_threshold" {
  type    = number
  default = 25
}

variable "alert_email" {
  description = "Email for autoscale notifications"
  type        = string
  default     = ""
}