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

locals {
  # Default: 60 requests/minute when the team sets no limit at all.
  no_limit_set = alltrue([for k in ["second", "minute", "hour", "day", "month", "year"] : var.config[k] == null])
  minute       = local.no_limit_set ? 60 : var.config.minute
}
