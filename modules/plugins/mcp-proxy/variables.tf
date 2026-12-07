variable "control_plane_id" { type = string }
variable "route_id" { type = string }
variable "tags" { type = list(string) }

variable "config" {
  type = object({
    mode                  = optional(string)
    max_request_body_size = optional(number)
  })
  default  = {}
  nullable = false

  validation {
    condition     = var.config.mode == null || contains(["passthrough-listener", "conversion-listener", "conversion-only", "listener"], coalesce(var.config.mode, ""))
    error_message = "mcp-proxy mode must be one of: passthrough-listener, conversion-listener, conversion-only, listener."
  }
}

locals {
  mode = coalesce(var.config.mode, "passthrough-listener")
}
