# Security

Agent Guard only reads plan JSON and your git history; it never applies a plan or calls a cloud API itself.
`tofu plan` runs only when you don't pass `plan-json`, with whatever credentials your workflow gives it, so give
it read-only ones.

Report vulnerabilities privately through
[GitHub Security Advisories](https://github.com/balakrishnagatla/infralens-agent-guard/security/advisories/new).
Rule bugs (a risky change that passes, or a false block) are welcome as normal issues, ideally with a minimal plan
JSON.
