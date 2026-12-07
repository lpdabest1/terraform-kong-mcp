# terraform-kong-mcp

Consumer Terraform module for Kong Konnect MCP gateway routes. One module call creates a gateway service plus the routes and plugins for one MCP server:

- the **main** MCP route
- optional **well-known** OAuth discovery routes
- optional **additional** routes

Requires Terraform >= 1.9 and the `kong/konnect` provider `~> 3.31.0`.

## Inputs

| Name | Type | Description |
| --- | --- | --- |
| `ai_name` | string | MCP name used in every path. Lowercase letters, numbers, hyphens. |
| `oidc_issuer` | string | OIDC issuer for openid-connect and well-known defaults. |
| `domain_mappings` | map(string) | Override existing domain mappings (new keys rejected). Optional. |
| `service` | object | Upstream: `host`, `path` ("/"), `port` (443), `protocol` ("https"), `plugins` ({}). |
| `mcp_route` | object | Main route: `methods` (GET, POST, OPTIONS), `plugins` overrides for mcp-proxy, openid-connect, rate-limiting. |
| `well_known` | map(any) | Only listed types are created: `protected-resource`, `authorization-server`, `jwks`, `dcr`. Each: `enabled` (true), `path_suffix`, `methods`, `plugin = { name, config }`. |
| `additional_routes` | map(any) | Extra routes keyed by name: `enabled` (true), `path_suffix`, `methods`, `plugins`. |

Plugins supported everywhere: `mcp-proxy`, `openid-connect`, `rate-limiting`, `request-termination`, `pre-function`.
Well-known routes are limited to the plugins in each catalog entry's `allowed_plugins` (`request-termination`, `pre-function`), since only those answer the request themselves.

## Path conventions

Prefix: `/<domain>/mcp/<ai_name>`. The prefix is always applied.

| Route | Path |
| --- | --- |
| main | `<prefix>` |
| well-known | `<well-known path><prefix>`, e.g. `/.well-known/oauth-protected-resource/<domain>/mcp/<ai_name>`. `path_suffix` replaces the well-known portion. |
| additional | `<prefix>/<key>`, or `<prefix><path_suffix>`. No full-path override. |

## Examples

- [`examples/agentcore`](examples/agentcore): main route only.
- [`examples/complete`](examples/complete): every option set.

Consumers source the module from git: `git::https://github.com/your-org/terraform-kong-mcp.git?ref=v1.0.0`. The examples use `../..` so they validate in-repo.

## Plugin modules

`modules/plugins/*` wrap the Konnect plugin resources (`konnect_gateway_plugin_ai_mcp_proxy`, `_openid_connect`, `_rate_limiting`, `_request_termination`, `_pre_function`). They are stand-ins for the platform's real plugin modules; keep the interface (`control_plane_id`, `route_id`, `config`, `tags`; openid-connect also `issuer`, `resource_url`).

## Open items (TODO)

- `locals.tf`: real control plane lookup (`control_plane_id`), `default_domain_mappings`, `domain_key`, `gateway_public_host` are placeholders.
- `locals.tf`: `locked_fields` list from the platform team.
- Confirm well-known paths for `dcr` and `jwks`.
- Confirm plugin defaults (openid-connect auth methods and audience, rate-limiting 60/min, mcp-proxy mode) against the platform's real plugin modules.
- Decide whether additional routes must carry an auth or terminating plugin.
