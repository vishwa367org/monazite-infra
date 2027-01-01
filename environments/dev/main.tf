module "rg" {
    source = "../../modules/azure_resource_group"
    rg = var.rgs
}

module "vnet" {
    depends_on = [ module.rg ]
  source = "../../modules/azure_virtual_network"
  vnet = var.virtual_network
}

module "subnet" {
  depends_on = [ module.vnet ]
  source = "../../modules/azure_subnet"
  subnets = var.subnets
}

module "pip" {
  source     = "../../modules/azure_public_ip"
  depends_on = [module.rg]
  pip        = var.pub_ip
}

module "vm" {
  source          = "../../modules/azure_virtual_machine"
  depends_on      = [module.rg]
  subnet_ids      = module.subnet.subnet_ids
  public_ip_ids   = module.pip.public_ip_ids
  virtual_machine = var.virtual_machine
}