# Demo Guide - azure-container-scenarios

📑 Demo Guide Contents

---

### azure-container-scenarios - demo scenario

<div style="background: lightgreen;
            font-size: 14px;
            color: black;
            padding: 5px;
            border: 1px solid lightgray;
            margin: 5px;">

**Note:** Below demo steps should be used **as a guideline** for doing your own demos.

</div>

---

### 1. What Resources are getting deployed

This scenario compares four Azure container hosting options using one shared image and one shared monitoring plane.
A single container image is pulled from ACR into ACI, Container Apps, AKS, and App Service for Containers.
The demo shows platform trade-offs in scaling, networking, and operations while keeping app behavior constant.

- rg-contscendmo - Azure Resource Group.
- crcontscencontscendmo7ytwnh - Azure Container Registry.
- ci-container-scenarios-contscendmo - Azure Container Instances.
- ca-contscen-contscendmo - Azure Container Apps app.
- aks-container-scenarios-contscendmo - Azure Kubernetes Service cluster.
- app-contscen-contscendmo-7ytw - Azure App Service container host.
- log-container-scenarios-contscendmo and appi-container-scenarios-contscendmo - monitoring stack.

<img src="images/resource-group-overview.png" alt="Resource group overview in Azure Portal" style="width:70%;" />
<br></br>

<img src="images/deployment-history.png" alt="Deployment history in Azure Portal" style="width:70%;" />
<br></br>

<img src="images/containerapps-overview.png" alt="Container Apps overview blade" style="width:70%;" />
<br></br>

<img src="images/aks-overview.png" alt="AKS overview blade" style="width:70%;" />
<br></br>

### 2. What can I demo from this scenario after deployment

Pre-demo checklist:

- PASS: `az group show --name rg-contscendmo --output table`
- PASS: `az resource list --resource-group rg-contscendmo --output table`
- PASS: `az containerapp show --name ca-contscen-contscendmo --resource-group rg-contscendmo --query properties.provisioningState -o tsv`
- PASS: `az aks show --name aks-container-scenarios-contscendmo --resource-group rg-contscendmo --query provisioningState -o tsv`

Demo flow (Technical, 30 minutes):

1. (4 min) Open Resource Group overview and describe the four container hosts plus shared ACR and monitoring.
2. (4 min) Show ACR repository and explain the single-image strategy across all compute targets.
3. (5 min) Open ACI and compare startup simplicity and public endpoint behavior.
4. (5 min) Open Container Apps and discuss scale-to-zero and managed ingress.
5. (5 min) Open AKS and highlight operational control versus management overhead.
6. (4 min) Open App Service container app and compare platform familiarity for web teams.
7. (3 min) Open Application Insights and compare request behavior across targets.

Useful live URLs:

- Container Apps: https://ca-contscen-contscendmo.proudsand-8bc5f19d.eastus2.azurecontainerapps.io
- ACI IP: 172.193.55.168

Contingency playbook:

- ACA unreachable:
  - Diagnose: `az containerapp revision list -n ca-contscen-contscendmo -g rg-contscendmo -o table`
  - Recover: `az containerapp revision restart -n ca-contscen-contscendmo -g rg-contscendmo --revision <revision>`
- AKS service not responding:
  - Diagnose: `az aks command invoke -g rg-contscendmo -n aks-container-scenarios-contscendmo -c "kubectl get pods,svc -A"`
  - Recover: `az aks command invoke -g rg-contscendmo -n aks-container-scenarios-contscendmo -c "kubectl rollout restart deploy -A"`
- ACR pull failures:
  - Diagnose: `az acr repository list -n crcontscencontscendmo7ytwnh -o table`
  - Recover: verify AcrPull role assignments and retry deployment.

<img src="images/containerapps-homepage.png" alt="Deployed Container Apps homepage" style="width:70%;" />
<br></br>

<img src="images/observability-overview.png" alt="Application Insights overview blade" style="width:70%;" />
<br></br>

---


