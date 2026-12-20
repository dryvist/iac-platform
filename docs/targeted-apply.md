# Targeted apply

The `Plan and apply (targeted)` Terrakube template (declared in the
`templates.tf` file in the
[`jpe-opentofu/tf-terrakube`](https://github.com/jpe-opentofu/tf-terrakube)
repository) has the same flow and the same approval gate as
`Plan and apply`: the approval step before the apply is held by the
`TERRAFORM_CLI` team. It carries no targets of its own. The target list is
supplied per job as the job's `targetAddrs` attribute, a list of resource
addresses, which the API turns into `-target` flags on the plan step. The apply
step applies that saved plan, so it covers exactly the same addresses.

```json
POST /api/v1/organization/<org-id>/job
{"data": {"type": "job", "attributes": {
   "templateReference": "<template-id>",
   "targetAddrs": ["module.example.resource_type.name"]},
  "relationships": {"workspace": {"data": {"type": "workspace", "id": "<workspace-id>"}}}}}
```

Nothing is stored on the workspace and later runs are unaffected. A
`TF_CLI_ARGS_plan` workspace variable takes precedence over `targetAddrs`, so
none may be set.

Targeted applies are allowed through this template. Follow these rules:

- Run every targeted apply through this template, never a hand-built CLI
  `-target` apply that skips the approval gate. The gated converge script in
  JacobPEvans/.github takes the same targets as `TARGET_ADDRS`, with the
  template ID in `TERRAKUBE_TARGETED_TEMPLATE_ID`.
- The plan must show zero destroys and zero replaces unless the operator
  approved those exact resources. The gated converge script enforces zero
  destroys.
- A targeted run leaves everything outside its targets unreconciled. Run a full
  plan afterward to see what remains.
