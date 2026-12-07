# terraform-kong-mcp

Consumer Terraform module for Kong Konnect MCP gateway routes. One module call creates a gateway service plus the routes and plugins for one MCP server:

- the **main** MCP route
- optional **well-known** OAuth discovery routes
- optional **additional** routes

Requires Terraform >= 1.9 and the `kong/konnect` provider `~> 3.31.0`.

## Use cases (`mcp_type`)

`mcp_type` is required and selects a profile. Call the root module directly; there is no separate module per use case to call.

| `mcp_type` | Service-level (every route on the service) | Main route only | `well_known` / `additional_routes` |
| --- | --- | --- | --- |
| `agentcore` | `pre-function`, `openid-connect` | `mcp-proxy`, `rate-limiting`, `rate-limiting-advanced` | not allowed |
| `user` | none | `mcp-proxy`, `openid-connect`, `rate-limiting` | allowed |

The profiles live in [`modules/agentcore`](modules/agentcore) and [`modules/user-mcp`](modules/user-mcp). They are config only: no resources, no data sources. Each has one output, `profile`, with the same shape in both:

| Field | Meaning |
| --- | --- |
| `allow_well_known` | Whether `well_known` may be set. |
| `allow_additional_routes` | Whether `additional_routes` may be set. |
| `required_service_plugins` | Plugins that must appear in `service.plugins` (empty for both today). |
| `plugin_defaults` | Use-case overrides of plugin defaults, keyed by plugin name (empty today). Applied under the caller's config. |

`profiles.tf` calls both modules; `local.profile = local.profiles[var.mcp_type]` picks one.

Plan-time errors:

- `well_known` or `additional_routes` set when the profile doesn't allow it (AgentCore).
- `mcp_route.plugins` configuring a service-enforced plugin (AgentCore: `openid-connect`).
- `service.plugins` or `mcp_route.plugins` keys outside the profile's enforced lists. Nothing is dropped silently.
- A name in `required_service_plugins` missing from `service.plugins`.
- An invalid `mcp_type`.

AgentCore and `pre-function`: there is no default Lua and no Terraform check. If an AgentCore caller gives no `service.plugins.pre-function` code, plan succeeds and Kong rejects the plugin at apply with its own error.

## Root inputs

| Name | Type | Description |
| --- | --- | --- |
| `mcp_type` | string | `agentcore` or `user`. Required. See above. |
| `ai_name` | string | MCP name used in every path. Lowercase letters, numbers, hyphens. |
| `oidc_issuer` | string | OIDC issuer for openid-connect and well-known defaults. |
| `domain_mappings` | map(string) | Override existing domain mappings (new keys rejected). Optional. |
| `service` | object | Upstream: `host`, `path` ("/"), `port` (443), `protocol` ("https"), `plugins` ({}: config for the profile's service-level plugins). |
| `mcp_route` | object | Main route: `methods` (GET, POST, OPTIONS), `plugins` overrides for the enforced route plugins. |
| `enforced_service_plugin_names` | list(string) | Plugins enforced on the service. Default `[]`. Set by the wrappers; must be in `supported_plugins`. |
| `enforced_route_plugin_names` | list(string) | Plugins enforced on the main route only. Default `["mcp-proxy","openid-connect","rate-limiting"]`. Set by the wrappers. |
| `well_known` | map(any) | `user` only. Only listed types are created: `protected-resource`, `authorization-server`, `jwks`, `dcr`. Each: `enabled` (true), `path_suffix`, `methods`, `plugin = { name, config }`. |
| `additional_routes` | map(any) | `user` only. Extra routes keyed by name: `enabled` (true), `path_suffix`, `methods`, `plugins`. |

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

- [`examples/agentcore`](examples/agentcore): `mcp_type = "agentcore"` with pre-function Lua and tuned route plugins.
- [`examples/user-mcp`](examples/user-mcp): `mcp_type = "user"`, minimal, two well-known routes.
- [`examples/complete`](examples/complete): `mcp_type = "user"` with every option set.

All call the root. Consumers source it from git: `git::https://github.com/your-org/terraform-kong-mcp.git?ref=v1.0.0`. The examples use `../..` so they validate in-repo.

## Plugin modules

`modules/plugins/*` wrap the Konnect plugin resources (`konnect_gateway_plugin_ai_mcp_proxy`, `_openid_connect`, `_rate_limiting`, `_rate_limiting_advanced`, `_request_termination`, `_pre_function`). They are stand-ins for the platform's real plugin modules.

Convention: every plugin module has a `locals.tf` holding its default config (`default_config`). `main.tf` uses `local.config`, which is the caller's non-null `config` merged over those defaults. Keep the interface: `control_plane_id`, `route_id` or `service_id` (exactly one), `config`, `tags`; openid-connect also `issuer`, `resource_url`.

Defaults worth knowing:

- `rate-limiting`: 60 requests per minute when no window is set; `limit_by = consumer`, `policy = local`.
- `rate-limiting-advanced` (Enterprise plugin): `limit = [60]`, `window_size = [60]`, `window_type = sliding`, `identifier = consumer`, `strategy = local`. `limit` and `window_size` are parallel lists; `cluster` and `redis` need `sync_rate`; Redis settings aren't exposed yet.
- `pre-function`: every phase defaults to an empty list, with no "at least one phase" check. Kong rejects an empty pre-function at apply.

## Open items (TODO)

- `locals.tf`: real control plane lookup (`control_plane_id`), `default_domain_mappings`, `domain_key`, `gateway_public_host` are placeholders.
- `locals.tf`: `locked_fields` list from the platform team.
- Confirm well-known paths for `dcr` and `jwks`.
- AgentCore: the real `pre-function` Lua (`examples/agentcore/lua/access.lua` is a placeholder).
- Confirm Kong's apply-time error for an AgentCore call with no pre-function code.
- Confirm plugin defaults (openid-connect auth methods and audience, rate-limiting 60/min, rate-limiting-advanced 60/60s, mcp-proxy mode) against the platform's real plugin modules.
- Decide whether additional routes must carry an auth or terminating plugin.
