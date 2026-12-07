# AgentCore MCP use case.
#
# Wraps the root module and fixes what AgentCore enforces:
#   service level (every route on the service): pre-function, openid-connect
#   main route only:                            mcp-proxy, rate-limiting, rate-limiting-advanced
#
# openid-connect is enforced on the service, so it is NOT enforced on the route.
# AgentCore only has the main route: well_known and additional_routes are not exposed (forced empty),
# so the service-level plugins never reach a route they weren't meant for.

locals {
  enforced_service_plugin_names = ["pre-function", "openid-connect"]
  enforced_route_plugin_names   = ["mcp-proxy", "rate-limiting", "rate-limiting-advanced"]

  # AgentCore-specific overrides of the plugin-module defaults (modules/plugins/<name>).
  # Plugin defaults live in the plugin modules; add an entry here only when AgentCore needs a different default.
  service_plugin_defaults = {}
  route_plugin_defaults   = {}

  service_plugins = {
    for p in local.enforced_service_plugin_names :
    p => merge(try(local.service_plugin_defaults[p], {}), try(var.service.plugins[p], {}))
  }

  mcp_route_plugins = {
    for p in local.enforced_route_plugin_names :
    p => merge(try(local.route_plugin_defaults[p], {}), try(var.mcp_route.plugins[p], {}))
  }
}

module "mcp" {
  source = "../.."

  ai_name         = var.ai_name
  oidc_issuer     = var.oidc_issuer
  domain_mappings = var.domain_mappings

  enforced_service_plugin_names = local.enforced_service_plugin_names
  enforced_route_plugin_names   = local.enforced_route_plugin_names

  service = {
    host     = var.service.host
    path     = var.service.path
    port     = var.service.port
    protocol = var.service.protocol
    plugins  = local.service_plugins
  }

  mcp_route = {
    methods = var.mcp_route.methods
    plugins = local.mcp_route_plugins
  }

  well_known        = {}
  additional_routes = {}
}
