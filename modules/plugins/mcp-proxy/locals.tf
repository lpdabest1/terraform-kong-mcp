locals {
  default_config = {
    mode                  = "passthrough-listener"
    max_request_body_size = null
  }

  # Caller overrides (non-null) on top of default_config.
  overrides = { for k, v in var.config : k => v if v != null }

  config = merge(local.default_config, local.overrides)
}
