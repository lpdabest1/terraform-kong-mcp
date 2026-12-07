variable "ai_name" {
  description = "MCP name. Used in every path: /<domain>/mcp/<ai_name>."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.ai_name))
    error_message = "ai_name must be lowercase letters, numbers, and hyphens."
  }
}

variable "oidc_issuer" {
  description = "OIDC issuer URL used by openid-connect and well-known defaults."
  type        = string
}

variable "domain_mappings" {
  description = "Override existing domain mappings. New keys are not allowed."
  type        = map(string)
  default     = {}
}

variable "service" {
  description = "Upstream service. User MCPs enforce no service-level plugins."
  type = object({
    host     = string
    path     = optional(string, "/")
    port     = optional(number, 443)
    protocol = optional(string, "https")
  })
}

variable "mcp_route" {
  description = <<-EOT
    Main MCP route at /<domain>/mcp/<ai_name>.
    plugins = config overrides for mcp-proxy, openid-connect, rate-limiting (all optional, defaults come from modules/plugins).
  EOT
  type = object({
    methods = optional(list(string), ["GET", "POST", "OPTIONS"])
    plugins = optional(any, {})
  })
  default = {}

  validation {
    condition     = alltrue([for p in keys(var.mcp_route.plugins) : contains(local.enforced_route_plugin_names, p)])
    error_message = "mcp_route.plugins only accepts: mcp-proxy, openid-connect, rate-limiting."
  }
}

variable "well_known" {
  description = <<-EOT
    OAuth well-known routes. Only listed types are created.
    Path: <well-known path>/<domain>/mcp/<ai_name>. path_suffix replaces the well-known portion.

    well_known = {
      protected-resource = {}                       # defaults: request-termination, catalog body
      dcr = {
        enabled     = true                          # optional, default true
        path_suffix = "/.well-known/register"       # optional
        methods     = ["POST"]                      # optional, OPTIONS always added
        plugin = {
          name   = "pre-function"                   # optional, default request-termination
          config = { access = ["..."] }             # optional
        }
      }
    }
  EOT
  type        = any
  default     = {}
}

variable "additional_routes" {
  description = <<-EOT
    Extra routes under the MCP prefix. Each map key is the route name.
    Path: /<domain>/mcp/<ai_name>/<key>, or /<domain>/mcp/<ai_name><path_suffix> if set.
    The prefix is always applied; there is no full-path override.

    additional_routes = {
      health = {
        enabled     = true                                    # optional, default true
        path_suffix = "/status/health"                        # optional, default "/<key>"
        methods     = ["GET"]                                 # optional, default GET, POST, OPTIONS
        plugins     = { request-termination = { body = {} } } # optional, plugin name => config
      }
    }
  EOT
  type        = any
  default     = {}
}
