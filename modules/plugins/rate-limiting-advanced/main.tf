# Kong "Rate Limiting Advanced" plugin (konnect_gateway_plugin_rate_limiting_advanced, provider 3.31).
# Enterprise plugin: requires a Konnect plan that includes it.
resource "konnect_gateway_plugin_rate_limiting_advanced" "this" {
  control_plane_id = var.control_plane_id
  route            = var.route_id == null ? null : { id = var.route_id }
  service          = var.service_id == null ? null : { id = var.service_id }
  tags             = var.tags

  config = {
    limit               = local.config.limit
    window_size         = local.config.window_size
    window_type         = local.config.window_type
    identifier          = local.config.identifier
    strategy            = local.config.strategy
    sync_rate           = local.config.sync_rate
    hide_client_headers = local.config.hide_client_headers
    error_code          = local.config.error_code
    error_message       = local.config.error_message
  }
}
