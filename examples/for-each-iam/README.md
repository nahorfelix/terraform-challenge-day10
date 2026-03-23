# for_each IAM demo

- **Set example:** `aws_iam_user.by_name` keyed by username.
- **Map example:** `aws_iam_user.with_meta` with `each.key` / `each.value.department`.

Outputs use a **for expression** to produce `map(username => arn)`.

Destroy when done: `terraform destroy`.
