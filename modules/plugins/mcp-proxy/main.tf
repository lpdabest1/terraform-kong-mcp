# Kong "AI MCP Proxy" plugin (konnect_gateway_plugin_ai_mcp_proxy, provider 3.31).
resource "konnect_gateway_plugin_ai_mcp_proxy" "this" {
  control_plane_id = var.control_plane_id
  route            = var.route_id == null ? null : { id = var.route_id }
  service          = var.service_id == null ? null : { id = var.service_id }
  tags             = var.tags

  config = {
    mode                  = local.config.mode
    max_request_body_size = local.config.max_request_body_size
  }
}
