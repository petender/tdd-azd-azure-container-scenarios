# Demo Guide - Azure Container Scenarios

This demo compares ACI, Azure Container Apps, AKS, and App Service. ACI,
Container Apps, and App Service run the same public sample image. AKS is
provisioned without a workload; follow the optional AKS instructions in the
[README](../README.md) to deploy it. ACR is empty and is not the image source.

## Before the demo

Deploy with `azd up` as described in the README. Use the actual resource group
and resource names shown in the Azure portal or deployment outputs; names and
endpoints from previous deployments will differ.

The sample endpoints are public and unauthenticated, and ACI uses HTTP. An
optional AKS LoadBalancer also creates a public endpoint and additional costs.
Use only fictional data and remove resources after the demo.

## Suggested walkthrough

1. In the resource group, compare the ACI container group, Container App, AKS
   cluster, and App Service. ACR and monitoring resources are also present.
2. Open the ACI public IP, Container App FQDN, and App Service URL. Compare
   startup and platform management. The same mutable public image tag is used
   by all three services, but deployments may pull it at different times.
3. In Container Apps, inspect revisions and scale-to-zero settings.
4. Inspect the AKS node pool. If you deployed the optional workload, use
   `kubectl get pods,services` to inspect its pod and public service.
5. Explore the empty ACR and discuss the separate identity and registry
   configuration required for private image pulls. AcrPull role assignments
   alone do not configure those pulls.
6. Inspect platform diagnostics in Log Analytics. Application Insights is
   provisioned but the public sample is not instrumented to send it request
   telemetry, so do not expect a cross-platform request comparison there.

For troubleshooting, inspect the affected resource's deployment and runtime
logs in the portal. For AKS, `kubectl get pods,services` and
`kubectl describe pod <pod-name>` can help after cluster credentials are set up.
Clean up the optional Kubernetes service and deployment, then run `azd down`
as described in the README.
