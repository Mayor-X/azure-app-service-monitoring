variable "resource_group_name" {
  type = string
}

variable "name" {
  type = string
}

variable "description" {
  type = string
}

variable "severity" {
  type = number
}

variable "target_resource_id" {
  type = string
}

variable "metric_namespace" {
  type = string
}

variable "metric_name" {
  type = string
}

variable "aggregation" {
  type = string
}

variable "operator" {
  type = string
}

variable "threshold" {
  type = number
}

variable "frequency" {
  type = string
}

variable "window_size" {
  type = string
}

variable "action_group_id" {
  type = string
}

variable "skip_metric_validation" {
  description = "Allow alert creation before Azure has emitted the metric for this resource."
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
