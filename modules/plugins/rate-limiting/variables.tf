variable "control_plane_id" { type = string }
variable "route_id" { type = string }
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
