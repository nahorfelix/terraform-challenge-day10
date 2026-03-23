# count pitfall demo

Creates IAM users with `count = length(var.user_names)`.

**Try this:** apply with the default list, then change `user_names` to `["bob", "charlie"]` (remove `alice`) and run `terraform plan`. Notice Terraform wants to replace users because indices shifted.

**Cleanup:** `terraform destroy` when finished.
