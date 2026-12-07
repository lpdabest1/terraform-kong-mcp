resource "konnect_gateway_plugin_rate_limiting" "this" {
  control_plane_id = var.control_plane_id
  route            = var.route_id == null ? null : { id = var.route_id }
  service          = var.service_id == null ? null : { id = var.service_id }
  tags             = var.tags

  config = {
    second              = var.config.second
    minute              = local.minute
    hour                = var.config.hour
    day                 = var.config.day
    month               = var.config.month
    year                = var.config.year
    limit_by            = coalesce(var.config.limit_by, "consumer")
    policy              = coalesce(var.config.policy, "local")
    fault_tolerant      = var.config.fault_tolerant
    hide_client_headers = var.config.hide_client_headers
  }
}
