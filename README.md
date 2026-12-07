# terraform-kong-mcp

Consumer Terraform module for Kong Konnect MCP gateway routes. One module call creates a gateway service plus the routes and plugins for one MCP server:

- the **main** MCP route
- optional **well-known** OAuth discovery routes
- optional **additional** routes

Requires Terraform >= 1.9 and the `kong/konnect` provider `~> 3.31.0`.

## Use-case modules

Most consumers should call one of the two use-case modules. Each wraps the root module and fixes which plugins are enforced.

| Module | Service-level (every route on the service) | Main route only | Exposes |
| --- | --- | --- | --- |
| [`modules/agentcore`](modules/agentcore) | `pre-function`, `openid-connect` | `mcp-proxy`, `rate-limiting`, `rate-limiting-advanced` | `ai_name`, `oidc_issuer`, `domain_mappings`, `service` (with `plugins`), `mcp_route` |
| [`modules/user-mcp`](modules/user-mcp) | none | `mcp-proxy`, `openid-connect`, `rate-limiting` | everything above except service plugins, plus `well_known` and `additional_routes` |

AgentCore:

- Only the main route exists. `well_known` and `additional_routes` are not exposed (forced empty), because service-level `pre-function` and `openid-connect` would otherwise apply to those routes too.
- `openid-connect` is enforced on the service, so it is not added on the route.
- `service.plugins.pre-function` is required, with at least one phase. There is no safe default Lua.
- `service.plugins.openid-connect` and `mcp_route.plugins.*` are optional config overrides; defaults come from `modules/plugins/<name>`.

Both wrappers set the root's `enforced_service_plugin_names` and `enforced_route_plugin_names`. The root defaults (no service plugins; `mcp-proxy`, `openid-connect`, `rate-limiting` on the main route) are the user-MCP behavior, so calling the root directly behaves as before. Use-case-specific overrides of plugin defaults go in the wrapper's `service_plugin_defaults` / `route_plugin_defaults` locals (empty today).

## Root inputs

| Name | Type | Description |
| --- | --- | --- |
| `ai_name` | string | MCP name used in every path. Lowercase letters, numbers, hyphens. |
| `oidc_issuer` | string | OIDC issuer for openid-connect and well-known defaults. |
| `domain_mappings` | map(string) | Override existing domain mappings (new keys rejected). Optional. |
| `service` | object | Upstream: `host`, `path` ("/"), `port` (443), `protocol` ("https"), `plugins` ({}). |
| `mcp_route` | object | Main route: `methods` (GET, POST, OPTIONS), `plugins` overrides for the enforced route plugins. |
| `enforced_service_plugin_names` | list(string) | Plugins enforced on the service. Default `[]`. Set by the wrappers; must be in `supported_plugins`. |
| `enforced_route_plugin_names` | list(string) | Plugins enforced on the main route only. Default `["mcp-proxy","openid-connect","rate-limiting"]`. Set by the wrappers. |
| `well_known` | map(any) | Only listed types are created: `protected-resource`, `authorization-server`, `jwks`, `dcr`. Each: `enabled` (true), `path_suffix`, `methods`, `plugin = { name, config }`. |
| `additional_routes` | map(any) | Extra routes keyed by name: `enabled` (true), `path_suffix`, `methods`, `plugins`. |

Plugins supported everywhere: `mcp-proxy`, `openid-connect`, `rate-limiting`, `rate-limiting-advanced`, `request-termination`, `pre-function`.
Well-known routes are limited to the plugins in each catalog entry's `allowed_plugins` (`request-termination`, `pre-function`), since only those answer the request themselves.

## Path conventions

Prefix: `/<domain>/mcp/<ai_name>`. The prefix is always applied.

| Route | Path |
| --- | --- |
| main | `<prefix>` |
| well-known | `<well-known path><prefix>`, e.g. `/.well-known/oauth-protected-resource/<domain>/mcp/<ai_name>`. `path_suffix` replaces the well-known portion. |
| additional | `<prefix>/<key>`, or `<prefix><path_suffix>`. No full-path override. |

## Examples

- [`examples/agentcore`](examples/agentcore): `modules/agentcore` with the required pre-function and tuned route plugins.
- [`examples/user-mcp`](examples/user-mcp): `modules/user-mcp`, minimal, two well-known routes.
- [`examples/complete`](examples/complete): `modules/user-mcp` with every option set.

Consumers source a module from git, e.g. `git::https://github.com/your-org/terraform-kong-mcp.git//modules/agentcore?ref=v1.0.0`. The examples use relative paths so they validate in-repo.

## Plugin modules

`modules/plugins/*` wrap the Konnect plugin resources (`konnect_gateway_plugin_ai_mcp_proxy`, `_openid_connect`, `_rate_limiting`, `_rate_limiting_advanced`, `_request_termination`, `_pre_function`). They are stand-ins for the platform's real plugin modules; keep the interface (`control_plane_id`, `route_id` or `service_id` (exactly one), `config`, `tags`; openid-connect also `issuer`, `resource_url`).

`rate-limiting-advanced` defaults: 60 requests per 60 seconds (`limit = [60]`, `window_size = [60]`), `window_type = sliding`, `identifier = consumer`, `strategy = local`. `limit` and `window_size` are parallel lists; `cluster`/`redis` strategies require `sync_rate` (and Redis settings are not exposed yet). It is an Enterprise plugin.

## Open items (TODO)

- `locals.tf`: real control plane lookup (`control_plane_id`), `default_domain_mappings`, `domain_key`, `gateway_public_host` are placeholders.
- `locals.tf`: `locked_fields` list from the platform team.
- Confirm well-known paths for `dcr` and `jwks`.
- AgentCore: the real `pre-function` Lua (`examples/agentcore/lua/access.lua` is a placeholder).
- Confirm plugin defaults (openid-connect auth methods and audience, rate-limiting 60/min, rate-limiting-advanced 60/60s, mcp-proxy mode) against the platform's real plugin modules.
- Decide whether additional routes must carry an auth or terminating plugin.
