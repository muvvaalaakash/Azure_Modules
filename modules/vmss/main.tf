resource "azurerm_linux_virtual_machine_scale_set" "this" {
  name                = "${var.project_name}-vmss"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.vmss_sku
  instances           = var.vmss_instance_count
  admin_username      = var.admin_username

  admin_password                  = var.admin_password
  disable_password_authentication = false

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Premium_LRS"
    caching              = "ReadWrite"
    disk_size_gb         = 64
  }

  network_interface {
    name    = "${var.project_name}-vmss-nic"
    primary = true

    ip_configuration {
      name                                   = "internal"
      primary                                = true
      subnet_id                              = var.subnet_id
      load_balancer_backend_address_pool_ids = [var.lb_backend_address_pool_id]
    }
  }

  custom_data = base64encode(
    templatefile("${path.module}/scripts/bootstrap.sh", {
      admin_username = var.admin_username
      github_repo    = var.github_repo
      app_port       = var.node_port
      mongo_db_name  = var.mongo_db_name
    })
  )

  upgrade_mode = "Manual"

  identity {
    type = "SystemAssigned"
  }

  boot_diagnostics {}

  lifecycle {
    ignore_changes = [instances]
  }
}