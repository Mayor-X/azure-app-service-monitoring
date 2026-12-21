variable "resource_group_name" {
  type = string
}

variable "app_service_name" {
  type = string
}

variable "app_service_id" {
  type = string
}

variable "action_group_id" {
  type = string
}

variable "health_check_threshold" {
  type = number
}

variable "http5xx_threshold" {
  type = number
}

variable "average_response_time_threshold_seconds" {
  type = number
}

variable "excessive_requests_threshold" {
  type = number
}

variable "tags" {
  type    = map(string)
  default = {}
}
