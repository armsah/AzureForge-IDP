# ADR-0001: Pull-Request-Driven Infrastructure Provisioning

**Status:** Accepted  
**Date:** 2026-08-29

## Context

AzureForge needs to provision infrastructure requested through a developer-facing interface without granting that interface broad Azure subscription permissions.

Executing Terraform directly from a control API would simplify provisioning but increase the impact of an application defect or compromised service identity. Infrastructure changes also need to remain inspectable before execution.

## Decision

AzureForge uses GitHub pull requests as the boundary between developer intent and privileged infrastructure operations.

The .NET CLI validates service specifications and generates deterministic Terraform desired state. A GitHub Actions workflow places the generated configuration in a pull request without accessing Azure.

Following review and merge, separate provisioning workflows execute Terraform using Microsoft Entra workload identity federation. The CI path does not require long-lived Azure client secrets.

## Consequences

This design provides a version-controlled infrastructure change history and keeps privileged Azure permissions out of the developer-facing interface. Reviewers can inspect generated configuration, and Terraform plans can be evaluated before application.

The trade-off is a longer provisioning process with a dependency on GitHub availability and workflow configuration. Production use would also require enforced review rules, protected environments and appropriately scoped deployment identities.

## Alternatives considered

**Direct Terraform execution from the platform API** was rejected because it would expand the API's privileged security boundary.

**Application teams running Terraform independently** was rejected because it would undermine standardized provisioning and central governance.

The chosen model favors controlled infrastructure changes over immediate provisioning.
