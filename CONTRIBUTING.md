# Contributing

This repo is a community study aid for AZ-104. Contributions are welcome, whether that's fixing a typo, correcting an outdated fact, or adding a new Terraform example.

## Notes (`notes/`)

- Keep facts current and cite the source in the PR description when correcting something (a Microsoft Learn link is ideal). Azure changes fast, and SKU/service retirements especially need a real source, not just recollection.
- Keep the structure aligned to the [official AZ-104 skills measured](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-104) domains where possible, so the notes stay easy to navigate against the real exam outline.
- Prefer concise, scannable bullet points over long prose. This is meant to be revised quickly, not read cover to cover.

## Terraform examples (`terraform/`)

- Each example should be self-contained: its own `main.tf`, `variables.tf`, `outputs.tf`, `README.md`, and (if it needs secrets/subscription-specific values) a `terraform.tfvars.example`.
- Run `terraform fmt -recursive` and `terraform validate` before opening a PR.
- Every example's README should state: which AZ-104 topic(s) it demonstrates, prerequisites, what gets created, and a reminder to `terraform destroy` when done (Azure resources cost money).
- Avoid Basic SKU resources (Basic Public IP / Basic Load Balancer are retired); use Standard SKU throughout.
- Don't commit `.tfstate`, `.terraform/`, or populated `.tfvars` files; see `.gitignore`.

## What not to submit

- Content copied from paid/internal training materials, course-specific lab platforms, or other copyrighted sources you don't have the rights to redistribute publicly.
