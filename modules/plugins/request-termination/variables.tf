variable "control_plane_id" { type = string }
variable "tags" { type = list(string) }

variable "route_id" {
  description = "Attach the plugin to this route. Set exactly one of route_id or service_id."
  type        = string
  default     = null
}

variable "service_id" {
  description = "Attach the plugin to this service (applies to every route on it). Set exactly one of route_id or service_id."
  type        = string
  default     = null

  validation {
    condition     = (var.route_id == null) != (var.service_id == null)
    error_message = "Set exactly one of route_id or service_id."
  }
}

variable "config" {
  description = "Overrides for default_config in locals.tf. Unset (null) attributes keep the default."
  type = object({
    status_code  = optional(number)
    content_type = optional(string)
    body         = optional(string)
  })
  default  = {}
  nullable = false
}
