# Use-case profiles. Config only (outputs, no resources); both are always evaluated,
# local.profile selects one by var.mcp_type.
module "agentcore" {
  source = "./modules/agentcore"
}

module "user_mcp" {
  source = "./modules/user-mcp"
}
