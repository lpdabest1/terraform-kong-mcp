module "claims_mcp" {
  # Consumers use:
  #   source = "git::https://github.com/your-org/terraform-kong-mcp.git//modules/user-mcp?ref=v1.0.0"
  source = "../../modules/user-mcp"

  ai_name     = "claims"
  oidc_issuer = "https://login.example.com/oauth2/default"

  domain_mappings = {
    default = "insurance"
  }

  service = {
    host     = "claims-mcp.insurance.svc"
    path     = "/mcp"
    port     = 8443
    protocol = "https"
  }

  mcp_route = {
    methods = ["GET", "POST", "OPTIONS", "DELETE"]
    plugins = {
      mcp-proxy      = { mode = "passthrough-listener" }
      openid-connect = { scopes_required = ["mcp:read"] }
      rate-limiting  = { minute = 120, hour = 3000 }
    }
  }

  well_known = {
    protected-resource = {}

    authorization-server = {
      methods = ["GET", "HEAD"]
      plugin = {
        name = "request-termination"
        config = {
          inherit_defaults = true
          status_code      = 200
          content_type     = "application/json"
          body = {
            token_endpoint                   = "https://login.example.com/oauth2/default/v1/token"
            code_challenge_methods_supported = ["S256"]
          }
        }
      }
    }

    jwks = {
      enabled = false
    }

    dcr = {
      path_suffix = "/.well-known/register"
      methods     = ["POST"]
      plugin = {
        name = "pre-function"
        config = {
          access        = [file("${path.module}/lua/dcr_access.lua")]
          header_filter = [file("${path.module}/lua/dcr_headers.lua")]
        }
      }
    }
  }

  additional_routes = {
    health = {
      path_suffix = "/status/health"
      methods     = ["GET"]
      plugins = {
        request-termination = { status_code = 200, body = { status = "ok" } }
      }
    }

    admin = {
      methods = ["GET", "POST"]
      plugins = {
        openid-connect = { scopes_required = ["mcp:admin"] }
        rate-limiting  = { minute = 10 }
      }
    }
  }
}

output "route_paths" { value = module.claims_mcp.route_paths }
