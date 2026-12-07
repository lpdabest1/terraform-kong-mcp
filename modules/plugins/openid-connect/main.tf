resource "konnect_gateway_plugin_openid_connect" "this" {
  control_plane_id = var.control_plane_id
  route            = var.route_id == null ? null : { id = var.route_id }
  service          = var.service_id == null ? null : { id = var.service_id }
  tags             = var.tags

  config = {
    issuer            = var.issuer
    auth_methods      = local.config.auth_methods
    audience_required = local.config.audience_required
    scopes_required   = local.config.scopes_required
  }
}
