variable "prefix" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "hub_address_space" { type = list(string) }
variable "hub_subnets" { type = map(list(string)) }
variable "spokes" {
  type = map(object({
    address_space = list(string)
    subnets       = map(list(string))
  }))
}
variable "tags" { type = map(string) }

