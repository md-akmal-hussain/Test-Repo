terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.14.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "nextops-dev-tfstate-rg"
    storage_account_name = "nextopsdevtfstate"
    container_name       = "tfstate"
    key                  = "group/prod/terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}

provider "azapi" {}
