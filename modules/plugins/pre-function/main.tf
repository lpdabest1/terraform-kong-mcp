resource "konnect_gateway_plugin_pre_function" "this" {
  control_plane_id = var.control_plane_id
  route            = { id = var.route_id }
  tags             = var.tags

  config = {
    certificate   = var.config.certificate
    rewrite       = var.config.rewrite
    access        = var.config.access
    header_filter = var.config.header_filter
    body_filter   = var.config.body_filter
    log           = var.config.log
  }
}
