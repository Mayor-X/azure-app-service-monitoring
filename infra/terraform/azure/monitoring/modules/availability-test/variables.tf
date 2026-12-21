variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "name" {
  type = string
}

variable "request_url" {
  type = string
}

variable "application_insights_id" {
  type = string
}

variable "action_group_id" {
  type = string
}

variable "frequency" {
  type    = number
  default = 300
}

variable "timeout" {
  type    = number
  default = 120
}

variable "failed_location_count" {
  type    = number
  default = 3
}

variable "geo_locations" {
  type = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
