resource "azurerm_network_interface" "nic" {
  for_each = var.virtual_machine

  name                = each.value.nic_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_ids[each.value.subnet_key]
    public_ip_address_id          = each.value.public_ip_key == null ? null : var.public_ip_ids[each.value.public_ip_key]
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_security_group" "nsg" {
  for_each = var.virtual_machine

  name                = each.value.nsg_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  security_rule {
    name                       = "HTTP-rule"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
  tags = { environment = "development" }
}

resource "azurerm_network_interface_security_group_association" "nic_nsg_association" {
    depends_on = [ azurerm_network_interface.nic, azurerm_network_security_group.nsg ]
  for_each = var.virtual_machine

  network_interface_id      = azurerm_network_interface.nic[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}

resource "azurerm_linux_virtual_machine" "frontend_vm" {
  for_each = var.virtual_machine

  name                            = each.value.vm_name
  computer_name                   = replace(each.value.vm_name, "_", "-")
  resource_group_name             = each.value.resource_group_name
  location                        = each.value.location
  size                            = each.value.vm_size
  network_interface_ids           = [azurerm_network_interface.nic[each.key].id]
  admin_username                  = each.value.admin_username
  admin_password                  = each.value.admin_password
  disable_password_authentication = false

  identity {
    type = "SystemAssigned"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
  custom_data = base64encode(<<-EOF
    #!/bin/bash
    # Update packages
    apt-get update -y
    
    # Install and enable Docker
    apt-get install -y docker.io
    systemctl enable --now docker
    
    # Add the default user (e.g., 'ubuntu' or 'azureuser') to the docker group
    # Replace 'ubuntu' with the actual username of your VM image
    usermod -aG docker azureuser
    
    # Verify status
    systemctl status docker
    EOF
  )
}
