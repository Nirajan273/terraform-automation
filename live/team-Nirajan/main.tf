# This tells Terraform who the provider is
terraform {
  required_providers {
    proxmox = {
      source = "telmate/proxmox"
      version = "3.0.2-rc07"
      
    }
  }
}

variable "proxmox_api_url" { type = string }
variable "proxmox_api_token_id" { type = string }
variable "proxmox_api_token_secret" { 
  type      = string 
  sensitive = true 
}

# The Provider now uses these variables
provider "proxmox" {
  pm_api_url          = var.proxmox_api_url
  pm_api_token_id     = var.proxmox_api_token_id
  pm_api_token_secret = var.proxmox_api_token_secret
  pm_tls_insecure     = true
  pm_parallel     = 3
}

# The Module Call
module "nirajan_infra" {
  source = "../../modules/nj_module"

  team_name      = "devops"
  vms = {
    "crm-kopu" = {
      vmid  = 801,
      memory    = 8129,
      disk_size = "20G"
    },

    "ai-kopu" = {
      vmid  = 802,
      memory    = 6192,
      disk_size = "30G"
    }

    #"boysunited" = {
    #  vmid  = 803,
    #  memory    = 4024,
    #  disk_size = "30G"
    #}
    "nepsight-tech" = {
      vmid  = 904,
      memory    = 8124,
      disk_size = "30G"
    }

    "kinmel-hub" = {
      vmid  = 905,
      memory    = 6024,
      disk_size = "30G"
    }
    
  }
  
  # These refer to variables we'll set in the .tfvars file
  docker_image = "postgres.latest"
  admin_user     = var.proxmox_user 
  admin_password = var.proxmox_password
}

# These variables pass the sensitive info from your env/tfvars to the module
variable "proxmox_user" {}
variable "proxmox_password" {}
