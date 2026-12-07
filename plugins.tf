module "mcp_proxy" {
  source   = "./modules/plugins/mcp-proxy"
  for_each = try(local.plugins_by_name["mcp-proxy"], {})

  control_plane_id = local.control_plane_id
  route_id         = each.value.scope == "route" ? konnect_gateway_route.this[each.value.route].id : null
  service_id       = each.value.scope == "service" ? konnect_gateway_service.this.id : null
  config           = each.value.config
  tags             = local.tags
}

module "openid_connect" {
  source   = "./modules/plugins/openid-connect"
  for_each = try(local.plugins_by_name["openid-connect"], {})

  control_plane_id = local.control_plane_id
  route_id         = each.value.scope == "route" ? konnect_gateway_route.this[each.value.route].id : null
  service_id       = each.value.scope == "service" ? konnect_gateway_service.this.id : null
  issuer           = var.oidc_issuer    # platform wiring
  resource_url     = local.resource_url # platform wiring
  config           = each.value.config
  tags             = local.tags
}

module "rate_limiting" {
  source   = "./modules/plugins/rate-limiting"
  for_each = try(local.plugins_by_name["rate-limiting"], {})

  control_plane_id = local.control_plane_id
  route_id         = each.value.scope == "route" ? konnect_gateway_route.this[each.value.route].id : null
  service_id       = each.value.scope == "service" ? konnect_gateway_service.this.id : null
  config           = each.value.config
  tags             = local.tags
}

module "request_termination" {
  source   = "./modules/plugins/request-termination"
  for_each = try(local.plugins_by_name["request-termination"], {})

  control_plane_id = local.control_plane_id
  route_id         = each.value.scope == "route" ? konnect_gateway_route.this[each.value.route].id : null
  service_id       = each.value.scope == "service" ? konnect_gateway_service.this.id : null
  config           = each.value.config
  tags             = local.tags
}

module "pre_function" {
  source   = "./modules/plugins/pre-function"
  for_each = try(local.plugins_by_name["pre-function"], {})

  control_plane_id = local.control_plane_id
  route_id         = each.value.scope == "route" ? konnect_gateway_route.this[each.value.route].id : null
  service_id       = each.value.scope == "service" ? konnect_gateway_service.this.id : null
  config           = each.value.config
  tags             = local.tags
}

module "rate_limiting_advanced" {
  source   = "./modules/plugins/rate-limiting-advanced"
  for_each = try(local.plugins_by_name["rate-limiting-advanced"], {})

  control_plane_id = local.control_plane_id
  route_id         = each.value.scope == "route" ? konnect_gateway_route.this[each.value.route].id : null
  service_id       = each.value.scope == "service" ? konnect_gateway_service.this.id : null
  config           = each.value.config
  tags             = local.tags
}
