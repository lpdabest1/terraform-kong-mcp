# Use-case profiles, selected by var.mcp_type (agentcore | user).
#
# agentcore
#   Service level (always created): pre-function, openid-connect.
#   Callers may also add any other supported plugin on the service or the main route,
#   except plugins already enforced on the service (pre-function, openid-connect).
#   Main route (always created): mcp-proxy, rate-limiting, rate-limiting-advanced.
#   Only the main route is created: well_known and additional_routes are not allowed,
#   because service-level plugins would otherwise apply to those routes too.
#
# user
#   Service level: nothing enforced. Callers may add any supported plugin on the service.
#   Main route (always created): mcp-proxy, openid-connect, rate-limiting.
#   Callers may also add any other supported plugin on the main route.
#   well_known and additional_routes are allowed. Additional routes take any supported plugin; nothing is enforced on them.
#
# Caller plugin config is merged over the defaults in modules/plugins/<name>/locals.tf.

locals {
  mcp_profiles = {
    agentcore = {
      enforced_service_plugin_names = ["pre-function", "openid-connect"]
      enforced_route_plugin_names   = ["mcp-proxy", "rate-limiting", "rate-limiting-advanced"]
      allow_well_known              = false
      allow_additional_routes       = false
    }
    user = {
      enforced_service_plugin_names = []
      enforced_route_plugin_names   = ["mcp-proxy", "openid-connect", "rate-limiting"]
      allow_well_known              = true
      allow_additional_routes       = true
    }
  }

  # Selected profile. Name kept as `profile` so validations and plugin wiring stay unchanged.
  profile = local.mcp_profiles[var.mcp_type]
}
