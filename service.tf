resource "konnect_gateway_service" "this" {
  control_plane_id = local.control_plane_id
  name             = "${local.domain}-mcp-${var.ai_name}"
  host             = var.service.host
  path             = var.service.path
  port             = var.service.port
  protocol         = var.service.protocol
  tags             = local.tags
}

# Service-level enforced plugins: none today (enforced_service_plugin_names = []).
# When one is added, attach it to konnect_gateway_service.this.id with
# local.service_plugin_config[<name>]. It will apply to every route on this service.
