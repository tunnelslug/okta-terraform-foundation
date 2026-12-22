output "global_session_policy_ids" {
  value = { for k, p in okta_policy_signon.global : k => p.id }
}

output "app_signon_policy_ids" {
  description = "Consumed by the apps stack for authentication_policy"
  value       = { for k, p in okta_app_signon_policy.this : k => p.id }
}
