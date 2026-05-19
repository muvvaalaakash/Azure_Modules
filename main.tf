# ══════════════════════════════════════════════════════════════
# TERRAFORM + PROVIDER
# ══════════════════════════════════════════════════════════════
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80.0"
    }
  }
}

provider "azurerm" {
  features {}
  skip_provider_registration = true
}

# ══════════════════════════════════════════════════════════════
# MODULE 1: RESOURCE GROUP
# ══════════════════════════════════════════════════════════════
module "resource_group" {
  source = "./modules/resource-group"

  name     = "${var.project_name}-rg"
  location = var.location
}

# ══════════════════════════════════════════════════════════════
# MODULE 2: NETWORK
# ══════════════════════════════════════════════════════════════
module "network" {
  source = "./modules/network"

  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  project_name        = var.project_name
  vnet_address_space  = var.vnet_address_space
  subnet_prefixes     = var.subnet_prefixes
  app_port            = var.app_port
}

# ══════════════════════════════════════════════════════════════
# MODULE 3: LOAD BALANCER
# ══════════════════════════════════════════════════════════════
module "load_balancer" {
  source = "./modules/load-balancer"

  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  project_name        = var.project_name
  app_port            = var.app_port
  health_probe_path   = var.health_probe_path
}

# ══════════════════════════════════════════════════════════════
# MODULE 4: VMSS
# ══════════════════════════════════════════════════════════════
module "vmss" {
  source = "./modules/vmss"

  resource_group_name        = module.resource_group.name
  location                   = module.resource_group.location
  project_name               = var.project_name
  subnet_id                  = module.network.subnet_ids["vmss"]
  vmss_sku                   = var.vmss_sku
  vmss_instance_count        = var.vmss_instance_count
  admin_username             = var.admin_username
  admin_password             = var.admin_password           # ← CHANGED
  lb_backend_address_pool_id = module.load_balancer.backend_pool_id
  node_port                  = var.node_port
  github_repo                = var.github_repo
  mongo_db_name              = var.mongo_db_name

  depends_on = [module.load_balancer]
}
# ══════════════════════════════════════════════════════════════
# MODULE 5: SERVICE BUS
# ══════════════════════════════════════════════════════════════
module "servicebus" {
  source = "./modules/servicebus"

  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  project_name        = var.project_name
  servicebus_sku      = var.servicebus_sku
}

# ══════════════════════════════════════════════════════════════
# MODULE 6: MONITORING
# ══════════════════════════════════════════════════════════════
module "monitoring" {
  source = "./modules/monitoring"

  resource_group_name     = module.resource_group.name
  location                = module.resource_group.location
  project_name            = var.project_name
  vmss_id                 = module.vmss.vmss_id
  alert_email             = var.alert_email
  cpu_threshold           = var.cpu_threshold
  servicebus_namespace_id = module.servicebus.namespace_id
  lb_id                   = module.load_balancer.lb_id
}

# ══════════════════════════════════════════════════════════════
# MODULE 7: AUTOSCALING
# ══════════════════════════════════════════════════════════════
module "autoscaling" {
  source = "./modules/autoscaling"

  resource_group_name     = module.resource_group.name
  location                = module.resource_group.location
  project_name            = var.project_name
  vmss_id                 = module.vmss.vmss_id
  autoscale_min           = var.autoscale_min
  autoscale_max           = var.autoscale_max
  autoscale_default       = var.autoscale_default
  scale_out_cpu_threshold = var.scale_out_cpu_threshold
  scale_in_cpu_threshold  = var.scale_in_cpu_threshold
  alert_email             = var.alert_email
}