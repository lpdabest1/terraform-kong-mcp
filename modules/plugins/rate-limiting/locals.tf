locals {
  default_config = {
    second              = null
    minute              = null
    hour                = null
    day                 = null
    month               = null
    year                = null
    limit_by            = "consumer"
    policy              = "local"
    fault_tolerant      = null
    hide_client_headers = null
  }

  # Applied only when the caller sets no window at all: 60 requests/minute.
  fallback_limit = { minute = 60 }

  # Caller overrides (non-null) on top of default_config.
  overrides = { for k, v in var.config : k => v if v != null }

  limit_set = anytrue([for k in ["second", "minute", "hour", "day", "month", "year"] : contains(keys(local.overrides), k)])

  config = merge(
    local.default_config,
    { for k, v in local.fallback_limit : k => v if !local.limit_set },
    local.overrides,
  )
}
