# ──────────────────────────────────────
# Public IP
# ──────────────────────────────────────
resource "azurerm_public_ip" "lb" {
  name                = "${var.project_name}-lb-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  domain_name_label   = var.project_name
}

# ──────────────────────────────────────
# Load Balancer
# ──────────────────────────────────────
resource "azurerm_lb" "this" {
  name                = "${var.project_name}-lb"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "frontend-ip"
    public_ip_address_id = azurerm_public_ip.lb.id
  }
}

# ──────────────────────────────────────
# Backend Pool
# ──────────────────────────────────────
resource "azurerm_lb_backend_address_pool" "this" {
  loadbalancer_id = azurerm_lb.this.id
  name            = "${var.project_name}-backend-pool"
}

# ──────────────────────────────────────
# Health Probe
# ──────────────────────────────────────
resource "azurerm_lb_probe" "http" {
  loadbalancer_id     = azurerm_lb.this.id
  name                = "http-health-probe"
  protocol            = "Http"
  port                = var.app_port
  request_path        = var.health_probe_path
  interval_in_seconds = 15
  number_of_probes    = 2
}

# ──────────────────────────────────────
# LB Rule
# ──────────────────────────────────────
resource "azurerm_lb_rule" "http" {
  loadbalancer_id                = azurerm_lb.this.id
  name                           = "http-rule"
  protocol                       = "Tcp"
  frontend_port                  = var.app_port
  backend_port                   = var.app_port
  frontend_ip_configuration_name = "frontend-ip"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this.id]
  probe_id                       = azurerm_lb_probe.http.id
  idle_timeout_in_minutes        = 15
#   enable_tcp_reset               = true
  disable_outbound_snat          = true
}

# ──────────────────────────────────────
# Outbound Rule
# ──────────────────────────────────────
resource "azurerm_lb_outbound_rule" "this" {
  name                     = "outbound-rule"
  loadbalancer_id          = azurerm_lb.this.id
  protocol                 = "All"
  allocated_outbound_ports = 1024
  backend_address_pool_id  = azurerm_lb_backend_address_pool.this.id

  frontend_ip_configuration {
    name = "frontend-ip"
  }
}