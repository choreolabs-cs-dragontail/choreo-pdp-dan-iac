# Production (dp-e2), deferred

Phase 1 deploys the Hub and Non-Production (dp-e1) only. The Production files are kept here so Terraform does not load them: Terraform only reads the `.tf` files directly in the layer directory, not in subdirectories.

To add Production later, either:

- Move these files back into the layer directory, and uncomment every block marked `PROD-DEFERRED` in this layer's files and in `terraform/conf/` (`grep -rn PROD-DEFERRED terraform/`); or
- Use them as the base for a separate Production layer with its own state, reading the Hub outputs from layer 1's state.

Decide which before Production is first applied.

When adding Production, also: set CloudWatch log retention to 365 days for Production log groups (Non-Production uses 90), add ElastiCache alarms and a maintenance window for Production's Redis (as for Non-Production), and set the Production account ID and profile (`dp_e2_account_id`, `dp_e2_profile_name`).
