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

variable "issuer" { type = string }

variable "resource_url" {
  description = "Public URL of the MCP resource. Used as the default required audience."
  type        = string
}

variable "config" {
  type = object({
    scopes_required   = optional(list(string))
    audience_required = optional(list(string))
    auth_methods      = optional(list(string))
  })
  default  = {}
  nullable = false
}

locals {
  # TODO: confirm defaults with the platform team (auth methods, audience binding).
  auth_methods      = coalesce(var.config.auth_methods, ["bearer"])
  audience_required = coalesce(var.config.audience_required, [var.resource_url])
}
