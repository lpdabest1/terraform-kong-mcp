variable "control_plane_id" { type = string }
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
variable "tags" { type = list(string) }

variable "config" {
  type = object({
    certificate   = optional(list(string), [])
    rewrite       = optional(list(string), [])
    access        = optional(list(string), [])
    header_filter = optional(list(string), [])
    body_filter   = optional(list(string), [])
    log           = optional(list(string), [])
  })
  default  = {}
  nullable = false

  validation {
    condition     = length(flatten(values(var.config))) > 0
    error_message = "pre-function needs at least one phase, otherwise the route proxies upstream unauthenticated."
  }
}
