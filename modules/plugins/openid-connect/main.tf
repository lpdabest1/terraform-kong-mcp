resource "konnect_gateway_plugin_openid_connect" "this" {
  control_plane_id = var.control_plane_id
  route            = { id = var.route_id }
  tags             = var.tags

  config = {
    issuer            = var.issuer
    auth_methods      = local.auth_methods
    audience_required = local.audience_required
    scopes_required   = var.config.scopes_required
  }
}
