# infralens Agent Guard

A GitHub Action that reviews OpenTofu/Terraform plans in pull requests, with **stricter rules when an AI agent
wrote the change**. Offline rules, no API keys, no account.

AI coding agents now open infrastructure pull requests, and the code usually looks fine. The risk is in what the
plan does: a wildcard IAM policy, a bucket made public, SSH open to the internet, a database replaced. Agent Guard
reads the plan and says so in one PR comment, before anything merges.

![verdict](https://img.shields.io/badge/verdict-pass%20%7C%20warn%20%7C%20block-blue)

## Quick start

```yaml
on: pull_request
permissions: { contents: read, pull-requests: write }
jobs:
  guard:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
        with: { fetch-depth: 0 }
      - uses: balakrishnagatla/infralens-agent-guard@v1.0.0
        with: { working-directory: infra }
```

A fuller example with cloud credentials is in [`examples/agent-guard.yml`](examples/agent-guard.yml). Already make
a plan in your workflow? Pass it with `plan-json:` and the action won't run `tofu plan` itself.

## What it checks

| Rule | Level | What it catches |
| --- | --- | --- |
| `iam-wildcard` | block | IAM policy allowing `"Action": "*"` |
| `iam-admin` | block | Attaching AdministratorAccess |
| `s3-public` | block | Public access block turned off, public ACLs, bucket policies open to `Principal: *` |
| `open-ingress` | block | SSH, RDP, database ports or all ports open to `0.0.0.0/0` or `::/0` (other ports: warn) |
| `destroy-stateful` | block | Destroying or replacing databases, buckets, volumes, queues, keys and other stateful resources |
| `destroy-prod` | block | Destroying or replacing anything tagged `env = prod` |
| `iam-service-wildcard` | warn, block for agents | `s3:*` and similar on every resource |
| `iam-notaction` | warn, block for agents | Allow with NotAction |
| `destroy` | warn, block for agents | Any other delete |
| `module-source`, `provider-lock` | warn, block for agents | Changed module/provider sources or lock-file hashes |
| `cost-increase` | warn, block for agents | Monthly cost increase above `max-monthly-increase` (default $500) |
| `missing-owner` | warn | New resources without an `owner` or `team` tag |
| `checkov:*` | warn | Checkov failures, when `checkov: "true"` |

Cost is a list-price estimate for the resources that cause most surprise bills (EC2, RDS, NAT gateways, EKS, load
balancers, EBS, Elastic IPs). Add `infracost-api-key` to use [Infracost](https://www.infracost.io)'s full estimate
instead.

## How it spots AI-written changes

Any one of these marks a PR as agent-written:

- opened by an AI coding agent account (Copilot, Devin, Cursor, Claude, Codex, Jules and others; Dependabot and
  Renovate don't count)
- a commit `Co-authored-by` an AI tool
- a description that says it was generated with an AI tool
- the `ai-generated` label (configurable)

Set `agent: "yes"` to apply the strict rules to every PR, or `agent: "no"` to turn them off.

## When it blocks

The check fails, and the comment explains each finding with a suggested fix. After review, a maintainer can add
the `agent-guard-approved` label and re-run the job to accept the findings. Labels need write access, so the
author of an outside PR can't approve their own change.

## Inputs

| Input | Default | |
| --- | --- | --- |
| `working-directory` | `.` | Where to run `tofu init` + `tofu plan` |
| `plan-json` | | Plan JSON path(s), one per line; skips running a plan |
| `tofu-version` | `latest` | OpenTofu version |
| `agent` | `auto` | `auto`, `yes` or `no` |
| `agent-label` | `ai-generated` | Label that marks a PR as agent-written |
| `approved-label` | `agent-guard-approved` | Label that accepts blocking findings |
| `required-tags` | `owner,team` | Any one is enough; empty turns the rule off |
| `max-monthly-increase` | `500` | USD per month |
| `fail-on` | `block` | `block`, `warn` or `never` |
| `comment` | `true` | Post or update one PR comment |
| `checkov` | `false` | Run Checkov on the plan |
| `infracost-api-key` | | Use Infracost for the cost change |
| `infralens-version` | pinned | infralens-mcp version from PyPI |

Outputs: `verdict` (`pass`, `warn`, `block`, `approved`), `agent` (`true`/`false`), `monthly-cost-delta`.

## Run it locally

```bash
pip install infralens-mcp
tofu plan -out plan.out && tofu show -json plan.out > plan.json
infralens guard --plan plan.json --agent yes
```

## Part of infralens

Agent Guard is the pull-request half of [infralens](https://github.com/balakrishnagatla/infralens), an open-source
MCP server that gives AI agents safe, read-only access to AWS, Azure and Kubernetes. The rules live in
`infralens guard`, so they're versioned and tested there.

MIT licensed.
