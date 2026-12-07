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
    limit and window_size are parallel lists (one limit per window, window in seconds).
    Default when unset: limit = [60], window_size = [60] (60 requests per minute).
  EOT
  type = object({
    limit               = optional(list(number))
    window_size         = optional(list(number))
    window_type         = optional(string)
    identifier          = optional(string)
    strategy            = optional(string)
    sync_rate           = optional(number)
    hide_client_headers = optional(bool)
    error_code          = optional(number)
    error_message       = optional(string)
  })
  default  = {}
  nullable = false

  validation {
    condition     = length(coalesce(var.config.limit, [60])) == length(coalesce(var.config.window_size, [60]))
    error_message = "rate-limiting-advanced limit and window_size must have the same number of entries."
  }

  validation {
    condition     = contains(["local", "cluster", "redis"], coalesce(var.config.strategy, "local"))
    error_message = "rate-limiting-advanced strategy must be one of: local, cluster, redis."
  }

  validation {
    condition     = contains(["sliding", "fixed"], coalesce(var.config.window_type, "sliding"))
    error_message = "rate-limiting-advanced window_type must be sliding or fixed."
  }

  validation {
    condition     = coalesce(var.config.strategy, "local") == "local" || var.config.sync_rate != null
    error_message = "rate-limiting-advanced needs sync_rate when strategy is cluster or redis."
  }
}

locals {
  # TODO: confirm defaults with the platform team.
  limit       = coalesce(var.config.limit, [60])
  window_size = coalesce(var.config.window_size, [60])
  window_type = coalesce(var.config.window_type, "sliding")
  identifier  = coalesce(var.config.identifier, "consumer")
  strategy    = coalesce(var.config.strategy, "local")
}
