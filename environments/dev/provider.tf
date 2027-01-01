terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }

  # backend "azurerm" {
  #   resource_group_name  = "monazite-rg"
  #   storage_account_name = "monaziteblob367"
  #   container_name       = "tfstate"
  #   key                  = "terraform.tfstate"
  #   use_azuread_auth     = true
  # }
}

provider "azurerm" {
  # Configuration options
  features {}
}