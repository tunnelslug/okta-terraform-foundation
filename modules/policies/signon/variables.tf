variable "global_session_policies" {
  description = "Global session policies (okta_policy_signon)"
  type = list(object({
    name            = string
    status          = optional(string, "ACTIVE")
    description     = optional(string)
    priority        = number
    groups_included = list(string)
  }))
  default = []
}

variable "global_session_rules" {
  description = "Rules for global session policies"
  type = list(object({
    policy_name        = string
    name               = string
    status             = optional(string, "ACTIVE")
    priority           = number
    access             = optional(string, "ALLOW")
    network_connection = optional(string, "ANYWHERE")
    network_includes   = optional(list(string))
    network_excludes   = optional(list(string))
    users_excluded     = optional(list(string))
    mfa_required       = optional(bool, false)
    mfa_prompt         = optional(string)
    session_idle       = optional(number)
    session_lifetime   = optional(number)
    session_persistent = optional(bool, false)
    # PASSWORD_IDP_ANY_FACTOR lets a phishing-resistant authenticator
    # (FastPass, FIDO2) be the first factor; PASSWORD_IDP forces a password.
    primary_factor = optional(string)
  }))
  default = []
}

variable "app_signon_policies" {
  description = "App sign-on (authentication) policies"
  type = list(object({
    name        = string
    description = optional(string)
    # false sets the catch-all rule to DENY: anything not matched by a rule
    # is refused. Use false for every policy that enforces phishing resistance.
    # Okta applies this only when the policy is created, not on later updates.
    catch_all = optional(bool, true)
  }))
  default = []
}

variable "app_signon_rules" {
  description = "Rules for app sign-on policies"
  type = list(object({
    policy_name     = string
    name            = string
    status          = optional(string, "ACTIVE")
    priority        = number
    access          = optional(string, "ALLOW")
    groups_included = optional(list(string))
    groups_excluded = optional(list(string))
    users_excluded  = optional(list(string))

    factor_mode                 = optional(string, "2FA")
    re_authentication_frequency = optional(string)
    inactivity_period           = optional(string)

    # Require every possession factor to be phishing-resistant, device-bound
    # and user-present. Satisfied by Okta FastPass and FIDO2 keys; Okta Verify
    # push, OTP, SMS, voice and email cannot satisfy it.
    phishing_resistant = optional(bool, false)

    # Device conditions. device_assurance_ids requires a registered device
    # (Okta Verify installed and enrolled).
    device_assurance_ids = optional(list(string))
    device_is_registered = optional(bool)
    device_is_managed    = optional(bool)

    network_connection = optional(string, "ANYWHERE")
    network_includes   = optional(list(string))
    network_excludes   = optional(list(string))
  }))
  default = []

  validation {
    condition = alltrue([
      for r in var.app_signon_rules :
      length(coalesce(r.device_assurance_ids, [])) == 0 || coalesce(r.device_is_registered, false)
    ])
    error_message = "device_assurance_ids needs device_is_registered = true."
  }
}
