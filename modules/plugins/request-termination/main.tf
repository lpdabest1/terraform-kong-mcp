resource "konnect_gateway_plugin_request_termination" "this" {
  control_plane_id = var.control_plane_id
  route            = { id = var.route_id }
  tags             = var.tags

  config = {
    status_code  = local.status_code
    content_type = local.content_type
    body         = local.body
  }
}
