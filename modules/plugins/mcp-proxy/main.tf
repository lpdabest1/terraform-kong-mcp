# Kong "AI MCP Proxy" plugin (konnect_gateway_plugin_ai_mcp_proxy, provider 3.31).
resource "konnect_gateway_plugin_ai_mcp_proxy" "this" {
  control_plane_id = var.control_plane_id
  route            = { id = var.route_id }
  tags             = var.tags

  config = {
    mode                  = local.mode
    max_request_body_size = var.config.max_request_body_size
  }
}
