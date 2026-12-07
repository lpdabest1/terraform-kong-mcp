resource "konnect_gateway_route" "this" {
  for_each = local.routes

  control_plane_id = local.control_plane_id
  name             = "${local.domain}-mcp-${var.ai_name}-${each.key}"
  paths            = each.value.paths
  methods          = each.value.methods
  protocols        = ["https"]
  strip_path       = false
  service          = { id = konnect_gateway_service.this.id }
  tags             = concat(local.tags, [each.value.kind])
}
