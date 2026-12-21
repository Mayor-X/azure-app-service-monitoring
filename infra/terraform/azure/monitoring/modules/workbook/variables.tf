variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "display_name" {
  type = string
}

variable "app_service_id" {
  type = string
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
