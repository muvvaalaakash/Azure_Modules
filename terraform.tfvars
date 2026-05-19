# ══════════════════════════════════════════════════════════════
# General
# ══════════════════════════════════════════════════════════════
project_name = "organic-ghee"
location     = "Central India"
# resource_group_name = "organic-ghee-rg"

# ══════════════════════════════════════════════════════════════
# Network
# ══════════════════════════════════════════════════════════════
vnet_address_space = ["10.0.0.0/16"]

subnet_prefixes = {
  vmss       = ["10.0.1.0/24"]
  management = ["10.0.2.0/24"]
}

# ══════════════════════════════════════════════════════════════
# VMSS
# ══════════════════════════════════════════════════════════════
vmss_sku             = "Standard_D2ls_v5"
vmss_instance_count  = 2
admin_username       = "Akash"
admin_password       = "Akash@21042004"    # Min 12 chars required by Azure

# ══════════════════════════════════════════════════════════════
# Application
# ══════════════════════════════════════════════════════════════
app_port          = 80
node_port         = 5656
github_repo       = "https://github.com/Msocial123/organic-ghee.git"
mongo_db_name     = "restorent"
health_probe_path = "/"

# ══════════════════════════════════════════════════════════════
# Monitoring
# ══════════════════════════════════════════════════════════════
alert_email   = "devops-team@company.com"
cpu_threshold = 80

# ══════════════════════════════════════════════════════════════
# Service Bus
# ══════════════════════════════════════════════════════════════
servicebus_sku = "Standard"

# ══════════════════════════════════════════════════════════════
# Autoscaling
# ══════════════════════════════════════════════════════════════
autoscale_min             = 1
autoscale_max             = 4
autoscale_default         = 1
scale_out_cpu_threshold   = 75
scale_in_cpu_threshold    = 25