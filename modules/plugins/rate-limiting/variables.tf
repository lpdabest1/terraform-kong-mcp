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
    second              = optional(number)
    minute              = optional(number)
    hour                = optional(number)
    day                 = optional(number)
    month               = optional(number)
    year                = optional(number)
    limit_by            = optional(string)
    policy              = optional(string)
    fault_tolerant      = optional(bool)
    hide_client_headers = optional(bool)
  })
  default  = {}
  nullable = false
}
