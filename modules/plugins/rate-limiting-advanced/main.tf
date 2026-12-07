# Kong "Rate Limiting Advanced" plugin (konnect_gateway_plugin_rate_limiting_advanced, provider 3.31).
# Enterprise plugin: requires a Konnect plan that includes it.
resource "konnect_gateway_plugin_rate_limiting_advanced" "this" {
  control_plane_id = var.control_plane_id
  route            = var.route_id == null ? null : { id = var.route_id }
  service          = var.service_id == null ? null : { id = var.service_id }
  tags             = var.tags

  config = {
    limit               = local.limit
    window_size         = local.window_size
    window_type         = local.window_type
    identifier          = local.identifier
    strategy            = local.strategy
    sync_rate           = var.config.sync_rate
    hide_client_headers = var.config.hide_client_headers
    error_code          = var.config.error_code
    error_message       = var.config.error_message
  }
}
