# User MCP use case.
#
# Wraps the root module and fixes what a user MCP enforces:
#   service level: nothing
#   main route only: mcp-proxy, openid-connect, rate-limiting
#
# User MCPs use the OAuth well-known routes and may add extra routes, so well_known and
# additional_routes are exposed exactly as the root exposes them. Enforced plugins never reach those routes.

locals {
  enforced_service_plugin_names = []
  enforced_route_plugin_names   = ["mcp-proxy", "openid-connect", "rate-limiting"]

  # User-MCP-specific overrides of the plugin-module defaults (modules/plugins/<name>).
  # Plugin defaults live in the plugin modules; add an entry here only when user MCPs need a different default.
  route_plugin_defaults = {}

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
    plugins  = {}
  }

  mcp_route = {
    methods = var.mcp_route.methods
    plugins = local.mcp_route_plugins
  }

  well_known        = var.well_known
  additional_routes = var.additional_routes
}
