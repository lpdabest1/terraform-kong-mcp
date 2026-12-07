# Use-case profiles, selected by var.mcp_type (agentcore | user).
#
# agentcore
#   Service level (every route on the service): pre-function, openid-connect.
#   Main route only: mcp-proxy, rate-limiting, rate-limiting-advanced.
#   openid-connect is enforced on the service, so it is not allowed on the route.
#   Only the main route is created: well_known and additional_routes are not allowed,
#   because service-level plugins would otherwise apply to those routes too.
#
# user
#   Service level: nothing enforced.
#   Main route only: mcp-proxy, openid-connect, rate-limiting.
#   well_known and additional_routes are allowed.
#
# plugin_defaults are use-case overrides of the plugin-module defaults
# (modules/plugins/<name>/locals.tf), keyed by plugin name. Empty for now.
# Caller's service.plugins / mcp_route.plugins are merged on top.

locals {
  mcp_profiles = {
    agentcore = {
      enforced_service_plugin_names = ["pre-function", "openid-connect"]
      enforced_route_plugin_names   = ["mcp-proxy", "rate-limiting", "rate-limiting-advanced"]
      allow_well_known              = false
      allow_additional_routes       = false
      plugin_defaults               = {}
    }
    user = {
      enforced_service_plugin_names = []
      enforced_route_plugin_names   = ["mcp-proxy", "openid-connect", "rate-limiting"]
      allow_well_known              = true
      allow_additional_routes       = true
      plugin_defaults               = {}
    }
  }

  # Selected profile. Name kept as `profile` so validations and plugin wiring stay unchanged.
  profile = local.mcp_profiles[var.mcp_type]
}
