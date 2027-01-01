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
    sudo apt-get update -y
    sudo apt-get install nginx -y

    echo "
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Keep Going...</title>

        <style>
            * {
                margin: 0;
                padding: 0;
                box-sizing: border-box;
            }

            body {
                height: 100vh;
                display: flex;
                align-items: center;
                justify-content: center;
                overflow: hidden;
                font-family: 'Segoe UI', sans-serif;
                background: #080d1b;
                color: white;
            }

            .glow {
                position: absolute;
                width: 500px;
                height: 500px;
                background: radial-gradient(
                    circle,
                    rgba(76, 110, 245, 0.22),
                    transparent 70%
                );
                filter: blur(30px);
                animation: breathe 5s ease-in-out infinite alternate;
            }

            .content {
                position: relative;
                text-align: center;
                padding: 30px;
                animation: appear 1.5s ease-out;
            }

            h1 {
                font-size: clamp(3rem, 9vw, 7rem);
                font-weight: 700;
                letter-spacing: -3px;
                background: linear-gradient(
                    120deg,
                    #ffffff,
                    #a5b4fc,
                    #67e8f9
                );
                -webkit-background-clip: text;
                background-clip: text;
                -webkit-text-fill-color: transparent;
                text-shadow: 0 0 60px rgba(103, 232, 249, 0.08);
            }

            .line {
                width: 65px;
                height: 3px;
                margin: 30px auto 0;
                border-radius: 10px;
                background: linear-gradient(90deg, #818cf8, #67e8f9);
                box-shadow: 0 0 20px #818cf8;
            }

            @keyframes breathe {
                from {
                    transform: scale(0.85);
                    opacity: 0.5;
                }
                to {
                    transform: scale(1.2);
                    opacity: 1;
                }
            }

            @keyframes appear {
                from {
                    opacity: 0;
                    transform: translateY(25px);
                }
                to {
                    opacity: 1;
                    transform: translateY(0);
                }
            }

            @media (max-width: 600px) {
                h1 {
                    letter-spacing: -1px;
                }
            }
        </style>
    </head>

    <body>
        <div class="glow"></div>

        <main class="content">
            <h1>Keep Going...</h1>
            <div class="line"></div>
        </main>
    </body>
    </html>
    " > /var/www/html/index.html

    sudo nginx -t
    sudo systemctl reload nginx

    EOF
  )
}