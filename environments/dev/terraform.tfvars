rgs = {
    rg1= {
        name= "monazite_rg"
        location= "eastus2"
    }
}

virtual_network = {
    vnet1= {
        vnet_name= "monazite_vnet"
        resource_group_name= "monazite_rg"
        location= "eastus2"
        address_space= ["10.0.0.0/16"]
    }
}

subnets = {
    subnet1= {
        subnet_name= "frontend_sub"
        virtual_network_name= "monazite_vnet"
        resource_group_name= "monazite_rg"
        address_prefixes= ["10.0.1.0/24"]
    }
}

pub_ip = {
    pip1= {
        pip_name= "frontend_ip"
        resource_group_name= "monazite_rg"
        location= "eastus2"
        allocation_method= "Static"
    }
}

virtual_machine = {
    vm1= {
        nic_name= "vm_nic"
        location= "eastus2"
        resource_group_name= "monazite_rg"
        subnet_key= "subnet1"
        public_ip_key= "pip1"
        vm_name= "frontend_vm"
        vm_size= "Standard_D2alds_v6"
        nsg_name= "frontend_nsg"
        admin_username= "azureuser"
        admin_password= "azureuser@123"
    }
}