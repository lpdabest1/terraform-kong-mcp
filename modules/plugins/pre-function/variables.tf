variable "control_plane_id" { type = string }
variable "route_id" { type = string }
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
