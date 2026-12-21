variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "app_service_name" {
  type = string
}

variable "app_service_id" {
  type = string
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "action_group_id" {
  type = string
}

variable "http5xx_threshold" {
  type = number
}

variable "tags" {
  type    = map(string)
  default = {}
}
