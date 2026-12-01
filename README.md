# Project 9 — Terraform Security Gate with Checkov

An **educational, non-deployable** Infrastructure-as-Code security project that tests whether a GitHub pull request introducing insecure Terraform settings is stopped by a required Checkov status check.

## Project outcome

1. **Secure baseline:** Terraform has four S3 public-access settings enabled and SSH limited to an example internal CIDR.
2. **Controlled failure:** A demo branch switches those settings to insecure values. Checkov should fail its five selected policies.
3. **Verified fix:** Restoring the secure configuration should make the same policies pass.
4. **Enforced merge gate:** GitHub branch protection or a ruleset makes the Checkov check mandatory. A failed workflow **by itself does not block merging**.

**Important:** This repository does not create or deploy AWS resources. No AWS account or credentials are needed to scan the Terraform files. The repository uses **five selected checks** as a teaching example; that is not a complete infrastructure-security audit.

## File guide

| Path | Purpose |
|---|---|
| `terraform/main.tf` | Secure configuration scanned by GitHub Actions |
| `examples/insecure/main.tf` | Intentionally vulnerable example (never auto-scanned or deployed) |
| `examples/secure/main.tf` | Original secure configuration used to restore the demo |
| `.github/workflows/checkov.yml` | GitHub Actions security-gate workflow |
| `scripts/setup.ps1` | Windows local Checkov installation |
| `scripts/scan.ps1` | Local targeted Checkov scan (choose directory) |
| `scripts/use-insecure.ps1` | Copy vulnerable example to the active Terraform file on a demo branch |
| `scripts/restore-secure.ps1` | Restore secure Terraform after showing blocked PR |
| `docs/` | Step-by-step guide, policies, evidence checklist, report template, presentation notes |
| `presentation/` | Editable slide deck with *evidence placeholders*, not invented screenshots |

## Requirements

- Git and GitHub account
- Windows PowerShell (the convenience scripts use PowerShell)
- Python **3.12** (`py -3.12 --version`)
- VS Code (optional)
- Terraform CLI (optional; not needed for Checkov scanning)

## Quick start (PowerShell in project root)

```powershell
.\scripts\setup.ps1
.\scripts\scan.ps1
```

Expected: the five targeted policies pass. If PowerShell prevents scripts from running, use `powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1` only if your organization's policies allow it; otherwise run the commands from the scripts manually.

Create a GitHub repository and push this secure starter to the `main` branch. The workflow runs on pushes to `main` and pull requests targeting `main`.

**Enable a required status check:** Repository **Settings > Branches > Add branch protection rule** (or **Settings > Rules > Rulesets**) for `main`; require the check named **`checkov-security-gate`**. If the check is not in the dropdown, wait for the first workflow run to complete, then refresh. Availability of branch protection depends on repository visibility and GitHub plan; public repositories are the simplest training option.

## Demo: fail, then repair

```powershell
git switch -c demo/insecure-terraform
.\scripts\use-insecure.ps1
.\scripts\scan.ps1  # expected to FAIL

git add terraform/main.tf
git commit -m "Demo: introduce insecure S3 access controls and SSH ingress"
git push -u origin demo/insecure-terraform
```

Open a PR to `main`. Save a screenshot of the failed check **and** the PR's merge restriction. Then:

```powershell
.\scripts\restore-secure.ps1
.\scripts\scan.ps1  # expected to PASS

git add terraform/main.tf
git commit -m "Fix: restore S3 public access protections and narrow SSH"
git push
```

The existing PR reruns and should pass. Save the successful check and code diff. **Do not merge insecure commits without the fix.** The slide deck has placeholders for your real evidence.

See [`docs/STEP_BY_STEP.md`](docs/STEP_BY_STEP.md) for detailed steps, [`docs/EVIDENCE_CHECKLIST.md`](docs/EVIDENCE_CHECKLIST.md) for your submission proof, and [`docs/REPORT_TEMPLATE.md`](docs/REPORT_TEMPLATE.md) for your project write-up.

## What the policy test covers

| Rule | Purpose |
|---|---|
| `CKV_AWS_24` | Rejects a security group that permits SSH from all IPv4 addresses |
| `CKV_AWS_53` | Requires blocking public S3 ACLs |
| `CKV_AWS_54` | Requires blocking public S3 bucket policies |
| `CKV_AWS_55` | Requires ignoring public S3 ACLs |
| `CKV_AWS_56` | Requires restricting public S3 bucket access |

The vulnerable S3 example disables protections but **does not by itself make the bucket public**. The main risk is that separate ACLs/policies could expose it. The SSH example uses `0.0.0.0/0` in an ingress rule for TCP port 22.

## References

- [Checkov Terraform policy index](https://www.checkov.io/5.Policy%20Index/terraform.html)
- [Checkov CLI reference](https://www.checkov.io/2.Basics/CLI%20Command%20Reference.html)
- [GitHub Actions documentation](https://docs.github.com/en/actions)
- [GitHub protected branch documentation](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches)

**Do not claim results in your submission until your own GitHub workflow proves them.**
