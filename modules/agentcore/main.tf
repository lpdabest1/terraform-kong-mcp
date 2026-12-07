# AgentCore MCP profile. Config only: no resources, no data sources.
# The root module reads `profile` and applies it when mcp_type = "agentcore".
#
#   service level (every route on the service): pre-function, openid-connect
#   main route only:                            mcp-proxy, rate-limiting, rate-limiting-advanced
#
# openid-connect is enforced on the service, so it is not allowed on the route.
# AgentCore only has the main route, so well_known and additional_routes are not allowed:
# service-level plugins would otherwise apply to those routes too.

locals {
  profile = {
    enforced_service_plugin_names = tolist(["pre-function", "openid-connect"])
    enforced_route_plugin_names   = tolist(["mcp-proxy", "rate-limiting", "rate-limiting-advanced"])
    allow_well_known              = false
    allow_additional_routes       = false
    required_service_plugins      = tolist([])

    # Use-case overrides of the plugin-module defaults (modules/plugins/<name>/locals.tf),
    # keyed by plugin name. Empty for now.
    plugin_defaults = tomap({})
  }
}
