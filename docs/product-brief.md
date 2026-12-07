# AzureForge Product Brief

## Problem

Application teams repeatedly implement the same cloud infrastructure requirements, including resource naming, identity management, monitoring, deployment automation, security and governance.

Independent implementations increase operational overhead, configuration inconsistency and infrastructure maintenance costs.

AzureForge provides a standardized internal developer platform for approved Azure service patterns.

## Target users

Application teams use AzureForge to request infrastructure without maintaining the underlying Terraform implementation.

The platform engineering team owns the service contract, infrastructure modules, provisioning workflows, security controls and operational defaults.

Application teams remain responsible for application code, service behavior and application-specific operational requirements.

## Platform capabilities

AzureForge translates declarative YAML service specifications into deterministic Terraform desired state.

The current golden path targets .NET services running on Azure Container Apps in a development environment. Optional capabilities include PostgreSQL, Service Bus and governed namespaces on externally managed AKS clusters.

The platform controls resource naming, tagging, approved regions, workload identity, monitoring, governance, remote state and infrastructure execution.

Developers select supported capabilities rather than defining arbitrary Azure resources.

## Security and ownership

Infrastructure changes pass through GitHub pull requests before privileged execution. GitHub Actions authenticates to Azure through Microsoft Entra workload identity federation.

The developer-facing interface does not require broad Azure subscription permissions.

Unsupported infrastructure requirements require a platform-level decision or a separately managed infrastructure path.

AzureForge is not a generic Terraform execution service, secrets-management system, full developer portal or Kubernetes cluster management platform.

## Success criteria

The platform should enable application teams to request supported infrastructure through a small service specification and receive consistent, reviewable desired state.

Future platform adoption can be evaluated through provisioning success rates, provisioning time, onboarding time, policy compliance, drift frequency and the number of infrastructure exceptions requiring platform-team intervention.

Production-oriented extensions include stronger deployment boundaries, private connectivity, expanded service catalogs and automated lifecycle management.
