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
  # compact([]) is list(string). keys({}) and tolist([]) are empty tuples or list(dynamic) and would not
  # type-unify cleanly with the non-empty lists in the other profile.
  empty_string_list = compact([])

  mcp_profiles = {
    agentcore = {
      enforced_service_plugin_names = tolist(["pre-function", "openid-connect"])
      enforced_route_plugin_names   = tolist(["mcp-proxy", "rate-limiting", "rate-limiting-advanced"])
      allow_well_known              = false
      allow_additional_routes       = false
      required_service_plugins      = local.empty_string_list
      plugin_defaults               = tomap({})
    }
    user = {
      enforced_service_plugin_names = local.empty_string_list
      enforced_route_plugin_names   = tolist(["mcp-proxy", "openid-connect", "rate-limiting"])
      allow_well_known              = true
      allow_additional_routes       = true
      required_service_plugins      = local.empty_string_list
      plugin_defaults               = tomap({})
    }
  }

  # Selected profile. Name kept as `profile` so validations and plugin wiring stay unchanged.
  profile = local.mcp_profiles[var.mcp_type]
}
