module "agentcore_mcp" {
  # Consumers use:
  #   source = "git::https://github.com/your-org/terraform-kong-mcp.git//modules/agentcore?ref=v1.0.0"
  source = "../../modules/agentcore"

  ai_name     = "claims-agent"
  oidc_issuer = "https://login.example.com/oauth2/default"

  service = {
    host = "claims-agent.insurance.svc"
    path = "/mcp"

    plugins = {
      # Required: at least one phase. No safe default Lua exists.
      pre-function = {
        access = [file("${path.module}/lua/access.lua")]
      }
      # Optional: tune the service-level openid-connect plugin.
      openid-connect = { scopes_required = ["mcp:invoke"] }
    }
  }

  # Optional: tune the main-route plugins (mcp-proxy, rate-limiting, rate-limiting-advanced).
  mcp_route = {
    plugins = {
      rate-limiting          = { minute = 120 }
      rate-limiting-advanced = { limit = [100, 2000], window_size = [60, 3600] }
    }
  }
}

output "route_paths" { value = module.agentcore_mcp.route_paths }
