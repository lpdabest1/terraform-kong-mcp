locals {
  # ---------------------------------------------------------------------------
  # Platform-resolved values.
  # TODO: replace the placeholders below with the real platform lookups.
  # ---------------------------------------------------------------------------
  control_plane_id = "TODO-control-plane-id" # TODO: your existing control plane lookup

  default_domain_mappings = {
    default = "example" # TODO: your existing domain mappings
  }
  domain_mappings = merge(local.default_domain_mappings, var.domain_mappings)
  domain_key      = "default" # TODO: the key that selects this module's domain
  domain          = local.domain_mappings[local.domain_key]

  gateway_public_host = "mcp.example.com" # TODO: gateway public host

  route_prefix = "/${local.domain}/mcp/${var.ai_name}"
  resource_url = "https://${local.gateway_public_host}${local.route_prefix}"
  tags         = ["mcp", local.domain, var.ai_name]

  http_methods = ["GET", "HEAD", "OPTIONS", "POST", "PUT", "PATCH", "DELETE"]

  # ---------------------------------------------------------------------------
  # Plugin lists (defaults live in modules/plugins)
  # ---------------------------------------------------------------------------
  supported_plugins = ["mcp-proxy", "openid-connect", "rate-limiting", "rate-limiting-advanced", "request-termination", "pre-function"]

  # Use-case profile: defined in mcp_profiles.tf and selected by var.mcp_type (local.profile).

  enforced_service_plugin_names = local.profile.enforced_service_plugin_names # service level: applies to every route on the service
  enforced_route_plugin_names   = local.profile.enforced_route_plugin_names   # main route only

  # Enforced service plugins plus any the caller listed in service.plugins.
  service_plugin_names = distinct(concat(
    local.enforced_service_plugin_names,
    keys(var.service.plugins),
  ))

  service_plugin_config = {
    for p in local.service_plugin_names : p => try(var.service.plugins[p], {})
  }

  # Enforced main-route plugins plus any the caller listed in mcp_route.plugins.
  main_route_plugin_names = distinct(concat(
    local.enforced_route_plugin_names,
    keys(var.mcp_route.plugins),
  ))

  main_route_plugin_config = {
    for p in local.main_route_plugin_names : p => try(var.mcp_route.plugins[p], {})
  }

  # ---------------------------------------------------------------------------
  # Well-known catalog
  # ---------------------------------------------------------------------------
  well_known_catalog = {
    protected-resource = {
      path            = "/.well-known/oauth-protected-resource"
      methods         = ["GET", "HEAD"]
      default_plugin  = "request-termination"
      allowed_plugins = ["request-termination", "pre-function"]
      default_body    = { resource = local.resource_url, authorization_servers = [var.oidc_issuer] }
    }
    authorization-server = {
      path            = "/.well-known/oauth-authorization-server"
      methods         = ["GET", "HEAD"]
      default_plugin  = "request-termination"
      allowed_plugins = ["request-termination", "pre-function"]
      default_body    = { issuer = var.oidc_issuer }
    }
    jwks = {
      path            = "/.well-known/jwks.json"
      methods         = ["GET", "HEAD"]
      default_plugin  = "request-termination"
      allowed_plugins = ["request-termination", "pre-function"]
      default_body    = { keys = [] }
    }
    dcr = {
      path            = "/.well-known/oauth-dynamic-client-registration"
      methods         = ["POST"]
      default_plugin  = "request-termination"
      allowed_plugins = ["request-termination", "pre-function"]
      default_body    = {}
    }
  }

  # TODO: pending list from the platform team (fields teams may not override).
  locked_fields = { for type in keys(local.well_known_catalog) : type => {} }

  # Well-known: normalize
  well_known_input = {
    for type, cfg in var.well_known : type => {
      enabled     = try(cfg.enabled, true)
      path_suffix = try(cfg.path_suffix, null)
      methods     = try(cfg.methods, null)
      plugin      = coalesce(try(cfg.plugin.name, null), local.well_known_catalog[type].default_plugin)
      config      = try(cfg.plugin.config, {})
    }
  }

  well_known_enabled = { for type, cfg in local.well_known_input : type => cfg if cfg.enabled && local.profile.allow_well_known }

  # request-termination bodies: catalog default (optional) + team body + locked, nulls dropped
  rt_bodies = {
    for type, cfg in local.well_known_enabled : type => jsonencode({
      for k, v in merge(
        { for dk, dv in local.well_known_catalog[type].default_body : dk => dv if try(cfg.config.inherit_defaults, true) },
        try(cfg.config.body, {}),
        local.locked_fields[type],
      ) : k => v if v != null
    }) if cfg.plugin == "request-termination"
  }

  # Additional routes: normalize
  additional_input = {
    for name, r in var.additional_routes : name => {
      enabled     = try(r.enabled, true)
      path_suffix = try(r.path_suffix, null)
      methods     = try(r.methods, ["GET", "POST", "OPTIONS"])
      plugins     = try(r.plugins, {})
    }
  }

  additional_enabled = { for name, r in local.additional_input : name => r if r.enabled && local.profile.allow_additional_routes }

  # ---------------------------------------------------------------------------
  # Routes (every entry has the same attribute types so they merge cleanly)
  # ---------------------------------------------------------------------------
  main_route = {
    main = {
      kind    = "main"
      type    = ""
      plugin  = ""
      paths   = [local.route_prefix]
      methods = var.mcp_route.methods
    }
  }

  well_known_routes = {
    for type, cfg in local.well_known_enabled : "wk-${type}" => {
      kind   = "well_known"
      type   = type
      plugin = cfg.plugin
      paths = [
        "${coalesce(cfg.path_suffix, local.well_known_catalog[type].path)}${local.route_prefix}"
      ]
      # OPTIONS is always added for CORS preflight
      methods = distinct(concat(coalesce(cfg.methods, local.well_known_catalog[type].methods), ["OPTIONS"]))
    }
  }

  additional_routes = {
    for name, r in local.additional_enabled : "extra-${name}" => {
      kind    = "additional"
      type    = ""
      plugin  = ""
      paths   = ["${local.route_prefix}${coalesce(r.path_suffix, "/${name}")}"]
      methods = r.methods
    }
  }

  routes = merge(local.main_route, local.well_known_routes, local.additional_routes)

  # ---------------------------------------------------------------------------
  # Route plugins: one entry per plugin instance, keyed "<route>:<plugin>"
  # ---------------------------------------------------------------------------
  route_plugins = merge(
    # Main: enforced plugins, team config overrides
    {
      for p, cfg in local.main_route_plugin_config : "main:${p}" => {
        scope  = "route"
        route  = "main"
        plugin = p
        config = cfg
      }
    },

    # Well-known: exactly one plugin per type
    {
      for type, cfg in local.well_known_enabled : "wk-${type}:${cfg.plugin}" => {
        scope  = "route"
        route  = "wk-${type}"
        plugin = cfg.plugin
        config = merge(
          cfg.config,
          { for bk, bv in { body = try(local.rt_bodies[type], null) } : bk => bv if cfg.plugin == "request-termination" },
        )
      }
    },

    # Additional: whatever the caller listed
    merge([
      for name, r in local.additional_enabled : {
        for p, cfg in r.plugins : "extra-${name}:${p}" => {
          scope  = "route"
          route  = "extra-${name}"
          plugin = p
          config = merge(
            cfg,
            { for bk, bv in { body = try(jsonencode(cfg.body), null) } : bk => bv
            if p == "request-termination" && can(cfg.body) && !can(tostring(cfg.body)) },
          )
        }
      }
    ]...),
  )

  # Service-level enforced plugins, keyed "service:<plugin>". route is "" (not used).
  service_plugins = {
    for p, cfg in local.service_plugin_config : "service:${p}" => {
      scope  = "service"
      route  = ""
      plugin = p
      config = cfg
    }
  }

  all_plugins = merge(local.service_plugins, local.route_plugins)

  plugins_by_name = {
    for p in distinct([for _, v in local.all_plugins : v.plugin]) : p => {
      for k, v in local.all_plugins : k => v if v.plugin == p
    }
  }
}
