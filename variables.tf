# ══════════════════════════════════════════════════════════════
# GENERAL
# ══════════════════════════════════════════════════════════════
variable "project_name" {
  description = "Project name prefix for all resources"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

# ══════════════════════════════════════════════════════════════
# NETWORK
# ══════════════════════════════════════════════════════════════
variable "vnet_address_space" {
  description = "VNET address space"
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "Map of subnet name to address prefixes"
  type        = map(list(string))
}

# ══════════════════════════════════════════════════════════════
# VMSS
# ══════════════════════════════════════════════════════════════
variable "vmss_sku" {
  description = "VM size for VMSS"
  type        = string
}

variable "vmss_instance_count" {
  description = "Initial number of VMSS instances"
  type        = number
}

variable "admin_username" {
  description = "Admin username for VMs"
  type        = string
}

variable "admin_password" {                              # ← CHANGED FROM SSH KEY
  description = "Admin password for VMs"
  type        = string
  sensitive   = true
}

# ══════════════════════════════════════════════════════════════
# APPLICATION
# ══════════════════════════════════════════════════════════════
variable "app_port" {
  description = "Application port (Nginx listens on 80)"
  type        = number
  default     = 80
}
variable "node_port" {
  description = "Port Node.js app runs on"
  type        = number
  default     = 5656
}
variable "github_repo" {
  description = "GitHub repository URL for the application"
  type        = string
}

variable "mongo_db_name" {
  description = "MongoDB database name"
  type        = string
}

variable "health_probe_path" {
  description = "Health probe path for Load Balancer"
  type        = string
  default     = "/"
}

# ══════════════════════════════════════════════════════════════
# MONITORING
# ══════════════════════════════════════════════════════════════
variable "alert_email" {
  description = "Email for alert notifications"
  type        = string
}

variable "cpu_threshold" {
  description = "CPU percentage threshold for alerts"
  type        = number
  default     = 80
}

# ══════════════════════════════════════════════════════════════
# SERVICE BUS
# ══════════════════════════════════════════════════════════════
variable "servicebus_sku" {
  description = "Service Bus SKU"
  type        = string
  default     = "Standard"
}

# ══════════════════════════════════════════════════════════════
# AUTOSCALING
# ══════════════════════════════════════════════════════════════
variable "autoscale_min" {
  description = "Minimum number of instances"
  type        = number
  default     = 2
}

variable "autoscale_max" {
  description = "Maximum number of instances"
  type        = number
  default     = 10
}

variable "autoscale_default" {
  description = "Default number of instances"
  type        = number
  default     = 3
}

variable "scale_out_cpu_threshold" {
  description = "CPU percentage to trigger scale-out"
  type        = number
  default     = 75
}

variable "scale_in_cpu_threshold" {
  description = "CPU percentage to trigger scale-in"
  type        = number
  default     = 25
}