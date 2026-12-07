resource "konnect_gateway_plugin_pre_function" "this" {
  control_plane_id = var.control_plane_id
  route            = var.route_id == null ? null : { id = var.route_id }
  service          = var.service_id == null ? null : { id = var.service_id }
  tags             = var.tags

  config = {
    access            = local.config.access
    certificate       = local.config.certificate
    rewrite           = local.config.rewrite
    header_filter     = local.config.header_filter
    body_filter       = local.config.body_filter
    log               = local.config.log
    ws_handshake      = local.config.ws_handshake
    ws_client_frame   = local.config.ws_client_frame
    ws_upstream_frame = local.config.ws_upstream_frame
    ws_close          = local.config.ws_close
  }
}
