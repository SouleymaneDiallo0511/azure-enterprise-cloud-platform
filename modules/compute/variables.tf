variable "project_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "subnet_id" {
  type = string
}

variable "user_assigned_identity_id" {
  type = string
}

variable "container_image" {
  type        = string
  description = "Full GHCR image reference with immutable digest or commit tag"
}

variable "target_port" {
  type        = number
  default     = 8080
  description = "Container ingress port"
}

variable "min_replicas" {
  type    = number
  default = 0
}

variable "max_replicas" {
  type    = number
  default = 2
}