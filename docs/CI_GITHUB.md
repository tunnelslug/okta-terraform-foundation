# GitHub Actions CI

Workflows shipped with **okta-terraform-foundation**:

| Workflow | Trigger | Purpose |
|----------|---------|--------|
| `lint.yml` | PR / push (TF paths) | `fmt`, no API tokens, `tflint` on every module, `validate` on every stack |
| `plan.yml` | PR touching `live/` or `modules/` | Plan each changed stack against live Okta |
| `drift.yml` | Weekday schedule + manual | Compare live Okta with the code; fail when they differ |

`lint.yml` needs no setup. Without the settings below, the plan and drift jobs show as **skipped**. They never report success without doing the work.

## Repository secrets (for plan and drift)

| Secret | Purpose |
|--------|--------|
| `OKTA_ORG_NAME` | Okta org |
| `OKTA_BASE_URL` | `okta.com` / `oktapreview.com` / … |
| `OKTA_API_CLIENT_ID` | API Services client ID |
| `OKTA_API_PRIVATE_KEY` | PEM private key |
| `OKTA_API_PRIVATE_KEY_ID` | Key ID (`kid`) |
| `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY` / `AWS_REGION` | Read access to the S3 state bucket |

## Repository variables (for plan and drift)

| Variable | Purpose |
|----------|--------|
| `TF_STATE_BUCKET` | S3 bucket that holds state. Keys follow `okta/<env>/<stack>/terraform.tfstate` |
| `OKTA_DRIFT_ENABLED` | Set to `true` to turn on `drift.yml` |

## Turning on drift checks

1. Use a private repo. Plan output goes to the run log, and logs in a public repo are public.
2. Add the secrets and `TF_STATE_BUCKET` above.
3. Set `OKTA_DRIFT_ENABLED` to `true`.
4. Run **Drift** by hand once. It fails if a setting is missing or a stack can't be checked.

## Local equivalent

```bash
make ci-local
```
