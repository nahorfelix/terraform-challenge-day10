# Day 10: Terraform Loops and Conditionals

This repo is **Day 10** of the 30-Day Terraform Challenge: `count`, `for_each`, `for` expressions, and conditionals applied to a real **webserver cluster** module plus small **IAM examples**.

## What’s inside

| Path | Purpose |
|------|--------|
| `modules/services/webserver-cluster/` | Refactored cluster: `for_each` SG rules & scaling, `locals` for instance sizing |
| `live/dev/services/webserver-cluster/` | Dev: `environment = "dev"`, autoscaling **on** |
| `live/production/services/webserver-cluster/` | Prod: `environment = "production"`, autoscaling **off** |
| `examples/count-pitfall/` | IAM users with `count` — shows **list index** danger |
| `examples/for-each-iam/` | IAM users with `for_each` **set** + **map**, `for` outputs |

## Quick commands (VS Code terminal)

```powershell
cd C:\Users\felix\terraform-challenge-day10\live\dev\services\webserver-cluster
terraform init
terraform validate
terraform plan
```

Toggle autoscaling in that folder’s `main.tf` (`enable_autoscaling = false`), then:

```powershell
terraform plan
```

Compare: with `false`, scaling policies and CPU alarms should **disappear** from the plan.

Production root:

```powershell
cd C:\Users\felix\terraform-challenge-day10\live\production\services\webserver-cluster
terraform init
terraform validate
terraform plan
```

## Educational examples (IAM)

**Fragile `count`:**

```powershell
cd C:\Users\felix\terraform-challenge-day10\examples\count-pitfall
terraform init
terraform apply
# Edit user_names in main.tf (remove middle item), terraform plan — see replacements
terraform destroy
```

**Safe `for_each`:**

```powershell
cd C:\Users\felix\terraform-challenge-day10\examples\for-each-iam
terraform init
terraform apply
terraform output user_arns_by_username
terraform destroy
```

## Ideas you should be able to explain after this

- **`count.index`** vs **`each.key` / `each.value`**
- Why **`count` + list order** causes destructive churn when the list changes
- Why **`for_each` on a set/map** keeps stable resource addresses
- **`for [...]`** and **`{ for k, v in ... }`** for shaping outputs
- **`locals`** to avoid repeating ternary logic in many resources

## Requirements

- Terraform `>= 1.0`
- AWS provider `~> 5.0`
- AWS credentials configured

---

**Public repo:** create/push with GitHub CLI (see instructions your instructor sent) — this README is the only long-form doc committed; keep personal learning journals **local** (patterns like `SUBMISSION*.md` are gitignored).
