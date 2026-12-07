locals {
  # TODO: confirm defaults with the platform team (auth methods, audience binding).
  default_config = {
    auth_methods      = ["bearer"]
    audience_required = [var.resource_url]
    scopes_required   = null
  }

  # Caller overrides (non-null) on top of default_config.
  overrides = { for k, v in var.config : k => v if v != null }

  config = merge(local.default_config, local.overrides)
}
