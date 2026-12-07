resource "konnect_gateway_plugin_request_termination" "this" {
  control_plane_id = var.control_plane_id
  route            = var.route_id == null ? null : { id = var.route_id }
  service          = var.service_id == null ? null : { id = var.service_id }
  tags             = var.tags

  config = {
    status_code  = local.config.status_code
    content_type = local.config.content_type
    body         = local.config.body
  }
}
