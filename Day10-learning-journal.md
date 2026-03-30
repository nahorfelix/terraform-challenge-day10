Day 10 — Workspace documentation (loops and conditionals)

Repository: terraform-challenge-day10. Under 5,000 words. Plain text for pasting into Word or the challenge editor.


COUNT — WORKING CODE AND WHAT count.index IS

From labs/iam-count-list/main.tf:

variable "user_names" {
  type    = list(string)
  default = ["nina", "omar", "priya"]
}

resource "aws_iam_user" "indexed" {
  count = length(var.user_names)
  name  = "${var.name_prefix}-${var.user_names[count.index]}"
}

output "users_by_index" {
  value = { for i, u in aws_iam_user.indexed : i => u.name }
}

count.index is the loop position: 0, 1, 2, and so on. The first resource is aws_iam_user.indexed[0], the second [1], etc. You use it to read the same position in var.user_names.

Breakage when you remove a middle item: Terraform ties state to index, not to the human name. If the list goes from ["nina", "omar", "priya"] to ["nina", "priya"] by deleting omar, everything after that slot shifts. Whatever used to be at [2] may now be at [1]. Terraform then plans destroys and creates to match the new indices, even when a person (e.g. priya) is still the same person in real life. That is the churn people warn about. count is fine for fixed, anonymous copies; it is a poor default for mutable name lists.


FOR_EACH — SET AND MAP (WHY IT IS SAFER)

From labs/iam-for-each/main.tf.

Set from a list:

resource "aws_iam_user" "from_set" {
  for_each = toset(var.user_names)
  name     = "${var.name_prefix}-${each.value}"
}

Map:

resource "aws_iam_user" "from_map" {
  for_each = var.staff
  name     = "${var.name_prefix}-${each.key}"
  tags = {
    Unit  = each.value.unit
    Owner = tostring(each.value.owner)
  }
}

Addresses look like aws_iam_user.from_set["omar"], not [1]. Removing nina does not renumber omar; only nina’s object is destroyed. For a set built with toset(), each.value is the string. For a map, each.key is the map key and each.value is the object. Duplicate strings in a list collapse when you toset() them.


FOR EXPRESSION — OUTPUTS

IAM lab (merged ARNs):

output "principal_arns" {
  value = merge(
    { for k, u in aws_iam_user.from_set : k => u.arn },
    { for k, u in aws_iam_user.from_map : k => u.arn }
  )
}

Webserver module:

output "security_group_rule_ids_by_key" {
  value = merge(
    { for k, r in aws_security_group_rule.instance : "instance:${k}" => r.id },
    { for k, r in aws_security_group_rule.alb : "alb:${k}" => r.id }
  )
}

output "autoscaling_policy_arns_by_key" {
  value = { for k, p in aws_autoscaling_policy.scaling : k => p.arn }
}

These turn collections into maps with stable keys (names instead of [0]). Easier to read and to hand to another module or a runbook without translating indices.


CONDITIONAL LOGIC — AUTOSCALING AND ENVIRONMENT SIZING

Autoscaling: In locals.tf, scaling_policies and cpu_alarms are only built when var.enable_autoscaling is true; otherwise they are empty maps. Policies and alarms use for_each on those locals, so when autoscaling is false you get zero resources—no need for four separate count toggles.

Instance size: effective_instance_type uses lookup(local.default_instance_type_by_env, var.environment, "t3.micro") when instance_type is left blank; my defaults use t3.micro for dev and t3.small for production.

Plan true vs false: In live/dev/services/webserver-cluster/main.tf, enable_autoscaling = true includes policies and alarms in the plan (or no change if already applied). Set it to false and run terraform plan—those resources should destroy if they exist in state, or never appear on a fresh apply. Paste your own trimmed plan output here; redact account IDs.


REFACTORED INFRASTRUCTURE

Security group rules: I replaced several separate aws_security_group_rule blocks with two resources (instance and alb) using for_each over maps in locals.tf (keys like from_alb, egress_all, http_public).

Autoscaling: I replaced separate optional count pairs with one aws_autoscaling_policy.scaling and one aws_cloudwatch_metric_alarm.cpu, driven by conditional maps that go empty when autoscaling is off.

Outputs: I added for-based maps so I do not maintain parallel lists by hand.


COUNT VS FOR_EACH — VERDICT

Use count when you need N identical things, or count = condition ? 1 : 0 when [0] is fine and names do not matter. Use for_each when each object has a stable key (user, rule name, map entry) or membership changes. Neither is wrong; the exam cares about list order plus count versus keys plus for_each.


CHAPTER 5 — REFERENCES

With count, resources are name[0], name[1], … Reference one with aws_iam_user.indexed[i], or the whole list as aws_iam_user.indexed (splats as needed).

With for_each, one instance is aws_iam_user.from_set["omar"]. Outputs often use { for k, u in aws_iam_user.from_set : k => u.arn } so callers get a map.


CHALLENGES AND FIXES

each.key vs each.value: On a map, key is the map key string and value is the object. On toset(list), use each.value for the element.

Types: for_each needs a set or map, not a raw list—use toset() or build a map.

Optional resources: The book often uses count = var.x ? 1 : 0. I used empty maps plus for_each for scaling so keys stay named (scale_up, high, etc.).

merge: If two maps share a key, later values overwrite—keep IAM name sets disjoint if you merge outputs.


