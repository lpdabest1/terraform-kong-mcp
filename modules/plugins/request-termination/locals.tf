locals {
  default_config = {
    status_code  = 200
    content_type = "application/json"
    body         = "{}"
  }

  # Caller overrides (non-null) on top of default_config.
  overrides = { for k, v in var.config : k => v if v != null }

  config = merge(local.default_config, local.overrides)
}
