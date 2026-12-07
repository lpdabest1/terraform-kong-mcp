resource "konnect_gateway_service" "this" {
  control_plane_id = local.control_plane_id
  name             = "${local.domain}-mcp-${var.ai_name}"
  host             = var.service.host
  path             = var.service.path
  port             = var.service.port
  protocol         = var.service.protocol
  tags             = local.tags

  lifecycle {
    precondition {
      condition = alltrue(flatten([
        for _, p in local.mcp_profiles : [
          for n in concat(p.enforced_service_plugin_names, p.enforced_route_plugin_names) : contains(local.supported_plugins, n)
        ]
      ]))
      error_message = "A profile enforces a plugin that is not in supported_plugins."
    }
  }
}

# Service-level enforced plugins (local.profile.enforced_service_plugin_names) are created in plugins.tf
# with service_id = konnect_gateway_service.this.id, so they apply to every route on this service.
