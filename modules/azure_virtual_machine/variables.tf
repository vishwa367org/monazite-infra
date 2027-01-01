variable "subnet_ids" {
  type = map(string)
}

variable "public_ip_ids" {
  type    = map(string)
  default = {}
}

variable "virtual_machine" {
  type = map(object({
    nic_name            = string
    location            = string
    resource_group_name = string
    subnet_key          = string
    public_ip_key       = optional(string)
    nsg_name            = string
    vm_name             = string
    vm_size             = string
    admin_username      = string
    admin_password      = string
  }))
}