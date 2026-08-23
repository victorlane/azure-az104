# AZ-104 Study Notes & Terraform Playground

A public, community-maintained knowledge hub for **Exam AZ-104: Microsoft Azure Administrator**. It bundles condensed study notes organized around the official exam domains, plus a set of hands-on Terraform examples so you can build (and break) the things the notes describe.

This is **not** a replacement for official training material. It's just an extra study aid. The notes may contain *more* or *less* detail than you actually need for the exam, and are kept up to date on a best-effort basis. Corrections and additions via pull request are very welcome; see [CONTRIBUTING.md](CONTRIBUTING.md).

## Links

- [AZ-104 official study guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-104): the source of truth for exam skills measured
- [MicrosoftLearning AZ-104 course materials](https://microsoftlearning.github.io/AZ-104-MicrosoftAzureAdministrator/)

## Study Notes

| # | Topic | Exam domain |
|---|-------|-------------|
| - | [Exam Overview](notes/00-exam-overview.md) | - |
| - | [Azure Tools and Management](notes/01-tools-and-management.md) | (cross-cutting) |
| 1 | [Identity and Governance](notes/02-identity-and-governance.md) | Manage Azure identities and governance (20-25%) |
| 2 | [Storage](notes/03-storage.md) | Implement and manage storage (15-20%) |
| 3 | [Compute and Deployment](notes/04-compute-and-deployment.md) | Deploy and manage Azure compute resources (20-25%) |
| 4 | [Virtual Networking](notes/05-virtual-networking.md) | Implement and manage virtual networking (15-20%) |
| 5 | [Monitoring and Backup](notes/06-monitoring-and-backup.md) | Monitor and maintain Azure resources (10-15%) |
| - | [Simulator Tasks](notes/07-simulator-tasks.md) | (hands-on lab practice) |

## Terraform Examples

The [`terraform/`](terraform/) directory has one self-contained example per topic area, plus one larger example (`landing-zone`) that ties governance, networking, identity, storage, and monitoring together into a single "how would you actually set up an Azure environment" reference. See [terraform/README.md](terraform/README.md) for the full index, prerequisites, and cost/cleanup notes.

## Contributing

Found an outdated fact, a broken link, or want to add a topic that's missing? Pull requests are welcome; see [CONTRIBUTING.md](CONTRIBUTING.md).
