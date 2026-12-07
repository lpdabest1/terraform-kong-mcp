# User MCP profile. Config only: no resources, no data sources.
# The root module reads `profile` and applies it when mcp_type = "user".
#
#   service level: nothing enforced
#   main route only: mcp-proxy, openid-connect, rate-limiting
#
# User MCPs use the OAuth well-known routes and may add extra routes.

locals {
  profile = {
    enforced_service_plugin_names = tolist([])
    enforced_route_plugin_names   = tolist(["mcp-proxy", "openid-connect", "rate-limiting"])
    allow_well_known              = true
    allow_additional_routes       = true
    required_service_plugins      = tolist([])

    # Use-case overrides of the plugin-module defaults (modules/plugins/<name>/locals.tf),
    # keyed by plugin name. Empty for now.
    plugin_defaults = tomap({})
  }
}
