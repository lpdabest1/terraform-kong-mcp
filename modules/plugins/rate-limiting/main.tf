resource "konnect_gateway_plugin_rate_limiting" "this" {
  control_plane_id = var.control_plane_id
  route            = var.route_id == null ? null : { id = var.route_id }
  service          = var.service_id == null ? null : { id = var.service_id }
  tags             = var.tags

  config = {
    second              = local.config.second
    minute              = local.config.minute
    hour                = local.config.hour
    day                 = local.config.day
    month               = local.config.month
    year                = local.config.year
    limit_by            = local.config.limit_by
    policy              = local.config.policy
    fault_tolerant      = local.config.fault_tolerant
    hide_client_headers = local.config.hide_client_headers
  }
}
