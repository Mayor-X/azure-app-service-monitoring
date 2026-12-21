variable "resource_group_name" {
  type = string
}

variable "name" {
  type = string
}

variable "short_name" {
  type = string
}

variable "email_addresses" {
  type = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
