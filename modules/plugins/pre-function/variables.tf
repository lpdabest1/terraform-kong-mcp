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
  description = <<-EOT
    Overrides for default_config in locals.tf. Each phase is a list of Lua strings.
    Every phase defaults to an empty list. There is no Terraform check that a phase is set:
    a pre-function with no code is rejected by Kong when the plugin is applied.
  EOT
  type = object({
    access            = optional(list(string))
    certificate       = optional(list(string))
    rewrite           = optional(list(string))
    header_filter     = optional(list(string))
    body_filter       = optional(list(string))
    log               = optional(list(string))
    ws_handshake      = optional(list(string))
    ws_client_frame   = optional(list(string))
    ws_upstream_frame = optional(list(string))
    ws_close          = optional(list(string))
  })
  default  = {}
  nullable = false
}
