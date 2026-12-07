module "user_mcp" {
  # Consumers use:
  #   source = "git::https://github.com/your-org/terraform-kong-mcp.git//modules/user-mcp?ref=v1.0.0"
  source = "../../modules/user-mcp"

  ai_name     = "notes"
  oidc_issuer = "https://login.example.com/oauth2/default"

  service = {
    host = "notes-mcp.apps.svc"
    path = "/mcp"
  }

  # Main-route plugins (mcp-proxy, openid-connect, rate-limiting) use defaults.
  # OAuth discovery for user MCPs:
  well_known = {
    protected-resource   = {}
    authorization-server = {}
  }
}

output "route_paths" { value = module.user_mcp.route_paths }
