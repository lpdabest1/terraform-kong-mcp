variable "ai_name" {
  description = "MCP name. Used in every path: /<domain>/mcp/<ai_name>."
  type        = string
}

variable "oidc_issuer" {
  description = "OIDC issuer URL used by the service-level openid-connect plugin."
  type        = string
}

variable "domain_mappings" {
  description = "Override existing domain mappings. New keys are not allowed."
  type        = map(string)
  default     = {}
}

variable "service" {
  description = <<-EOT
    Upstream service plus the config of the two service-level plugins AgentCore enforces.
    plugins.pre-function is required: there is no safe default Lua. Give at least one phase
    (certificate, rewrite, access, header_filter, body_filter, log), each a list of Lua strings.
    plugins.openid-connect is optional (defaults from modules/plugins/openid-connect).

    service = {
      host = "agent.svc"
      plugins = {
        pre-function   = { access = [file("lua/access.lua")] }
        openid-connect = { scopes_required = ["mcp:read"] }  # optional
      }
    }
  EOT
  type = object({
    host     = string
    path     = optional(string, "/")
    port     = optional(number, 443)
    protocol = optional(string, "https")
    plugins  = any
  })

  validation {
    condition     = alltrue([for p in keys(var.service.plugins) : contains(local.enforced_service_plugin_names, p)])
    error_message = "service.plugins only accepts: pre-function, openid-connect."
  }

  validation {
    condition = length(flatten([
      for phase in ["certificate", "rewrite", "access", "header_filter", "body_filter", "log"] :
      try(var.service.plugins["pre-function"][phase], [])
    ])) > 0
    error_message = "service.plugins.pre-function needs at least one phase (certificate, rewrite, access, header_filter, body_filter, log) with a Lua string."
  }
}

variable "mcp_route" {
  description = <<-EOT
    Main MCP route at /<domain>/mcp/<ai_name>.
    plugins = config overrides for mcp-proxy, rate-limiting, rate-limiting-advanced (all optional, defaults come from modules/plugins).
  EOT
  type = object({
    methods = optional(list(string), ["GET", "POST", "OPTIONS"])
    plugins = optional(any, {})
  })
  default = {}

  validation {
    condition     = alltrue([for p in keys(var.mcp_route.plugins) : contains(local.enforced_route_plugin_names, p)])
    error_message = "mcp_route.plugins only accepts: mcp-proxy, rate-limiting, rate-limiting-advanced."
  }
}
