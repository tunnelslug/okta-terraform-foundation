locals {
  # Authenticator constraint: any possession factor used must be
  # phishing-resistant, bound to the device and prove user presence.
  phishing_resistant_constraints = [jsonencode({
    possession = {
      phishingResistant = "REQUIRED"
      deviceBound       = "REQUIRED"
      userPresence      = "REQUIRED"
    }
  })]
}

resource "okta_policy_signon" "global" {
  for_each = { for p in var.global_session_policies : p.name => p }

  name            = each.value.name
  status          = each.value.status
  description     = each.value.description
  priority        = each.value.priority
  groups_included = each.value.groups_included
}

resource "okta_policy_rule_signon" "global" {
  for_each = { for r in var.global_session_rules : "${r.policy_name}-${r.name}" => r }

  policy_id          = okta_policy_signon.global[each.value.policy_name].id
  name               = each.value.name
  status             = each.value.status
  priority           = each.value.priority
  access             = each.value.access
  network_connection = each.value.network_connection
  network_includes   = each.value.network_includes
  network_excludes   = each.value.network_excludes
  users_excluded     = each.value.users_excluded
  mfa_required       = each.value.mfa_required
  mfa_prompt         = each.value.mfa_prompt
  session_idle       = each.value.session_idle
  session_lifetime   = each.value.session_lifetime
  session_persistent = each.value.session_persistent
  primary_factor     = each.value.primary_factor
}

resource "okta_app_signon_policy" "this" {
  for_each = { for p in var.app_signon_policies : p.name => p }

  name        = each.value.name
  description = coalesce(each.value.description, each.value.name)
  catch_all   = each.value.catch_all
}

resource "okta_app_signon_policy_rule" "this" {
  for_each = { for r in var.app_signon_rules : "${r.policy_name}-${r.name}" => r }

  policy_id       = okta_app_signon_policy.this[each.value.policy_name].id
  name            = each.value.name
  status          = each.value.status
  priority        = each.value.priority
  access          = each.value.access
  groups_included = each.value.groups_included
  groups_excluded = each.value.groups_excluded
  users_excluded  = each.value.users_excluded

  type                        = "ASSURANCE"
  factor_mode                 = each.value.factor_mode
  re_authentication_frequency = each.value.re_authentication_frequency
  inactivity_period           = each.value.inactivity_period
  constraints                 = each.value.phishing_resistant ? local.phishing_resistant_constraints : null

  device_assurances_included = each.value.device_assurance_ids
  device_is_registered       = each.value.device_is_registered
  device_is_managed          = each.value.device_is_managed

  network_connection = each.value.network_connection
  network_includes   = each.value.network_includes
  network_excludes   = each.value.network_excludes
}
