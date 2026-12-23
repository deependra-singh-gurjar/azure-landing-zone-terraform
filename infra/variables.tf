variable "environment_name" {
  description = "Short environment identifier used in names and tags."
  type        = string
  default     = "portfolio"

  validation {
    condition     = can(regex("^[a-z0-9-]{2,15}$", var.environment_name))
    error_message = "environment_name must contain 2-15 lowercase letters, numbers, or hyphens."
  }
}

variable "location" {
  description = "Azure region for the reference deployment."
  type        = string
  default     = "westeurope"
}

variable "hub_address_space" {
  description = "CIDR ranges assigned to the hub VNet."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "hub_subnets" {
  description = "Hub subnet names and CIDR ranges."
  type        = map(list(string))
  default = {
    shared-services = ["10.0.1.0/24"]
  }
}

variable "spokes" {
  description = "Spoke networks keyed by environment name."
  type = map(object({
    address_space = list(string)
    subnets       = map(list(string))
  }))
  default = {
    dev = {
      address_space = ["10.10.0.0/16"]
      subnets = {
        application = ["10.10.1.0/24"]
        data        = ["10.10.2.0/24"]
      }
    }
    prod = {
      address_space = ["10.20.0.0/16"]
      subnets = {
        application = ["10.20.1.0/24"]
        data        = ["10.20.2.0/24"]
      }
    }
  }
}

variable "log_retention_days" {
  description = "Log Analytics retention period."
  type        = number
  default     = 30

  validation {
    condition     = var.log_retention_days >= 30 && var.log_retention_days <= 730
    error_message = "log_retention_days must be between 30 and 730."
  }
}

variable "key_vault_public_network_access_enabled" {
  description = "Whether Key Vault permits public network access. Disable after configuring private connectivity."
  type        = bool
  default     = false
}

variable "enable_allowed_locations_policy" {
  description = "Assign the built-in Allowed locations policy at subscription scope."
  type        = bool
  default     = false
}

variable "allowed_locations" {
  description = "Regions accepted by the optional Allowed locations policy."
  type        = list(string)
  default     = ["westeurope", "northeurope"]
}

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default = {
    environment = "portfolio"
    managed-by  = "terraform"
    owner       = "platform-engineering"
    workload    = "landing-zone-reference"
  }
}

