# Full Party on AWS (Lightsail)

Terraform for the production-bound server. **Nothing here has been applied.**
It is reviewed through a PR first, and the owner runs `terraform apply`.

Not validated locally (no Terraform binary in the authoring environment). The
`infra` workflow runs `terraform fmt -check`, `init` and `validate` on every
change; treat a red check as a blocker.

## What it creates

| Resource | Why |
|---|---|
| 1 Lightsail instance (`small_3_0`: 2 GB RAM, 2 vCPU, 60 GB SSD) | Runs the API, Postgres 18 and `cloudflared` in Docker Compose |
| Daily automatic snapshot (06:00 UTC) | Whole-machine restore point |
| 1 Lightsail bucket (`small_1_0`: 5 GB) | Off-machine copy of encrypted database dumps |
| Bucket access for the instance | The server writes dumps without any access key |
| Firewall: only SSH, via Lightsail browser SSH | Web traffic arrives through an outbound-only Cloudflare Tunnel, so 80 and 443 stay closed |

There is no load balancer, NAT gateway, managed database or second server. That
is deliberate: it is the cheapest shape that works for the first customers. Add
those later, when there is a reason.

## Safeguards

- `allowed_account_ids` has **no default**. Terraform refuses to run against any
  other account, which protects the Maré account from this code and the other
  way round.
- Every resource is tagged `project=full-party`.
- Keep this AWS account **standalone**. Joining AWS Organizations upgrades a
  Free plan account to Paid automatically (AWS docs).
- Secrets never go in Terraform or in Git. `cloud-init.sh` installs software
  only.

## Cost (prices read from the AWS API on 2026-12-30, us-east-1)

| Item | US$/month |
|---|---|
| Instance `small_3_0` | 12.00 |
| Bucket `small_1_0` | 1.00 |
| **Fixed total** | **13.00** |
| Snapshots | billed per GB stored; **not measured yet**, check Billing after the first week |

US$ 13 a month for 6 months is US$ 78, inside the US$ 100 starting credit, before
snapshots. `medium_3_0` (4 GB) is US$ 24 and only fits if the extra credits from
AWS activities are earned.

## Region

`us-east-1`. The Full Party account (ID ending 9772) denies São Paulo and most
other regions through an organization policy (observed 2026-12-30): Lightsail is
allowed in `us-east-1` and `us-east-2`; EC2 and managed databases are not usable
in `us-east-1`. Latency from Brazil to Virginia is **not measured yet**.

## Apply (after approval)

```sh
cd infra/aws
cp terraform.tfvars.example terraform.tfvars   # put the Full Party account ID
terraform init
terraform plan
terraform apply
```

Use your own AWS credentials. Check `aws sts get-caller-identity` shows the Full
Party account first. The configuration fails closed if it does not.

State is local and Git-ignored for now. Move it to a remote backend before a
second person applies.

## Before the first real user

- [ ] Domain bought and on Cloudflare; named tunnel created (needs a domain).
- [ ] `docker compose` file for API + Postgres 18 + `cloudflared`, and a published
      API image (follow-up PR).
- [ ] Daily encrypted `pg_dump` to the bucket, key stored **off** the machine
      (follow-up PR). Up to 24 h of data can be lost with a daily dump; use hourly
      once payments exist.
- [ ] **A restore test** from the bucket onto a clean machine.
- [ ] Billing budget alert set in the console.
- [ ] Worker variable `API_ORIGIN` pointed at the tunnel hostname.
- [ ] Upgrade to the Paid plan **before the Free plan ends** (6 months, or when the
      credits run out). Otherwise the account closes automatically; AWS keeps data
      for 90 days.
- [ ] Commit `.terraform.lock.hcl` once `terraform init` has generated it.
