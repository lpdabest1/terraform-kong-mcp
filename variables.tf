variable "mcp_type" {
  description = <<-EOT
    Use case. Selects the profile (enforced plugins and allowed route kinds):
      agentcore - service always gets pre-function and openid-connect. Main route always gets mcp-proxy, rate-limiting, rate-limiting-advanced.
                  No well_known or additional_routes. Callers may add other supported plugins on the service or the main route
                  (except plugins already enforced on the service).
      user      - no service plugins enforced. Main route always gets mcp-proxy, openid-connect, rate-limiting.
                  Callers may add any supported plugin on the service, the main route, or additional routes.
                  well_known and additional_routes allowed.
  EOT
  type        = string

  validation {
    condition     = contains(["agentcore", "user"], var.mcp_type)
    error_message = "mcp_type must be one of: agentcore, user."
  }
}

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

  validation {
    condition     = alltrue([for k in keys(var.domain_mappings) : contains(keys(local.default_domain_mappings), k)])
    error_message = "domain_mappings can only update existing keys."
  }
}

variable "service" {
  description = "Upstream service. plugins = config for service-level plugins (enforced by mcp_type, plus any other supported plugin)."
  type = object({
    host     = string
    path     = optional(string, "/")
    port     = optional(number, 443)
    protocol = optional(string, "https")
    plugins  = optional(any, {})
  })

  validation {
    condition     = alltrue([for p in keys(var.service.plugins) : contains(local.supported_plugins, p)])
    error_message = "service.plugins keys must be in supported_plugins: ${join(", ", local.supported_plugins)}."
  }

}

variable "mcp_route" {
  description = <<-EOT
    Main MCP route at /<domain>/mcp/<ai_name>.
    plugins = config for the route plugins enforced by mcp_type, plus any other supported plugin
    (except a plugin this mcp_type already enforces on the service).
  EOT
  type = object({
    methods = optional(list(string), ["GET", "POST", "OPTIONS"])
    plugins = optional(any, {})
  })
  default = {}

  validation {
    condition     = alltrue([for m in var.mcp_route.methods : contains(local.http_methods, m)])
    error_message = "mcp_route methods must be valid HTTP methods."
  }

  validation {
    condition     = length(setintersection(keys(var.mcp_route.plugins), local.enforced_service_plugin_names)) == 0
    error_message = "mcp_route.plugins cannot configure a plugin that mcp_type enforces at service level (${join(", ", local.enforced_service_plugin_names)}). Configure it in service.plugins."
  }

  validation {
    condition     = alltrue([for p in keys(var.mcp_route.plugins) : contains(local.supported_plugins, p)])
    error_message = "mcp_route.plugins keys must be in supported_plugins: ${join(", ", local.supported_plugins)}."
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

  validation {
    condition     = length(var.well_known) == 0 || local.profile.allow_well_known
    error_message = "well_known is not allowed for this mcp_type."
  }

  validation {
    condition     = alltrue([for k, _ in var.well_known : contains(keys(local.well_known_catalog), k)])
    error_message = "Unknown well-known type. Allowed: protected-resource, authorization-server, jwks, dcr."
  }

  validation {
    condition = alltrue([
      for type, v in var.well_known :
      try(v.plugin.name, null) == null ||
      contains(try(local.well_known_catalog[type].allowed_plugins, []), try(v.plugin.name, ""))
    ])
    error_message = "well_known plugin.name isn't allowed for that type. Check allowed_plugins in the well-known catalog."
  }

  validation {
    condition     = alltrue([for _, v in var.well_known : try(v.path_suffix, null) == null || startswith(try(v.path_suffix, "/"), "/")])
    error_message = "well_known path_suffix must start with '/'."
  }

  validation {
    condition = alltrue(flatten([
      for _, v in var.well_known : [for m in try(v.methods, []) : contains(local.http_methods, m)]
    ]))
    error_message = "well_known methods must be valid HTTP methods."
  }
}

variable "additional_routes" {
  description = <<-EOT
    Extra routes under the MCP prefix. Each map key is the route name.
    Path: /<domain>/mcp/<ai_name>/<key>, or /<domain>/mcp/<ai_name><path_suffix> if set.
    The prefix is always applied; there is no full-path override.
    plugins may name any supported plugin; nothing is enforced on these routes.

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

  validation {
    condition     = length(var.additional_routes) == 0 || local.profile.allow_additional_routes
    error_message = "additional_routes is not allowed for this mcp_type."
  }

  validation {
    condition     = alltrue([for name, _ in var.additional_routes : can(regex("^[a-z0-9-]+$", name))])
    error_message = "additional_routes keys must be lowercase letters, numbers, and hyphens."
  }

  validation {
    condition     = alltrue([for _, r in var.additional_routes : try(r.path_suffix, null) == null || startswith(try(r.path_suffix, "/"), "/")])
    error_message = "additional_routes path_suffix must start with '/'."
  }

  validation {
    condition = length(distinct([
      for name, r in var.additional_routes : coalesce(try(r.path_suffix, null), "/${name}")
    ])) == length(var.additional_routes)
    error_message = "Two additional routes resolve to the same path."
  }

  validation {
    condition = alltrue(flatten([
      for _, r in var.additional_routes : [for p in keys(try(r.plugins, {})) : contains(local.supported_plugins, p)]
    ]))
    error_message = "additional_routes plugins must be one of: ${join(", ", local.supported_plugins)}."
  }

  validation {
    condition = alltrue(flatten([
      for _, r in var.additional_routes : [for m in try(r.methods, []) : contains(local.http_methods, m)]
    ]))
    error_message = "additional_routes methods must be valid HTTP methods."
  }
}
