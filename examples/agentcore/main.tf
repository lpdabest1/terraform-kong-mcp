module "agentcore_mcp" {
  # Consumers use:
  #   source = "git::https://github.com/your-org/terraform-kong-mcp.git?ref=v1.0.0"
  source = "../.."

  ai_name     = "claims-agent"
  oidc_issuer = "https://login.example.com/oauth2/default"

  service = {
    host = "claims-agent.insurance.svc"
    path = "/mcp"
  }
}
