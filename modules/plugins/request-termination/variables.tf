variable "control_plane_id" { type = string }
variable "route_id" { type = string }
variable "tags" { type = list(string) }

variable "config" {
  type = object({
    status_code  = optional(number)
    content_type = optional(string)
    body         = optional(string)
  })
  default  = {}
  nullable = false
}

locals {
  status_code  = coalesce(var.config.status_code, 200)
  content_type = coalesce(var.config.content_type, "application/json")
  body         = coalesce(var.config.body, "{}")
}
