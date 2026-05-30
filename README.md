# Azure Hub-and-Spoke Network Architecture with Forced Tunneling (Bicep)

This repository contains a modular, enterprise-grade **Azure Hub-and-Spoke Network Infrastructure** deployed using **Azure Bicep**. It implements **Forced Tunneling** to route all outbound internet and inter-spoke traffic through a centralized Azure Firewall located in the Hub Virtual Network, aligning with the cloud security best practices of the Microsoft Cloud Adoption Framework (CAF).

---

## 🏗️ Architecture Overview

The infrastructure mimics a secure corporate network consisting of a centralized control network (**The Hub**) and isolated business unit environments (**The Spokes**).

* **The Hub VNet (`vnet-hub`):** Acts as the central point of connectivity. It hosts the security boundaries, managing all incoming and outgoing communication.
* **Azure Firewall (`fw-hub-central`):** A Standard Tier firewall that inspects and filters all traffic moving through the topology.


* **The Spoke VNets (`vnet-spoke-01` & `vnet-spoke-02`):** Isolate distinct workloads. Workloads inside these networks have no direct paths to the internet or to each other.
* **VNet Peerings:** Bidirectional structural highways connecting each Spoke back to the Hub.
* **User-Defined Routes (UDRs):** Custom Route Tables associated with Spoke subnets that override Azure's default routing behavior, implementing **Forced Tunneling (`0.0.0.0/0`)** to direct traffic to the Azure Firewall's private IP (`10.0.1.4`).

---

## 📂 Repository Structure

The project is structured modularly to promote reusability and maintainability:

```text
├── main.bicep          # Master orchestrator file that coordinates all modules
├── hub.bicep           # Defines Hub VNet, Subnets, and Firewall Public IP
├── firewall.bicep      # Defines Azure Firewall and Standard Firewall Policy
├── routeTable.bicep    # Defines Route Tables (UDR) with the 0.0.0.0/0 next-hop rule
├── spoke.bicep         # Reusable module for deploying Spoke VNets and local peerings
├── commands.txt        # Azure CLI deployment commands reference
└── .gitignore          # Environment and local IDE exclusion rules

```

---

## 🛠️ Detailed Component Matrix

| Module | Resource Types Deployed | Core Configurations |
| --- | --- | --- |
| **`hub.bicep`** | `virtualNetworks`, `publicIPAddresses` | Address Space: `10.0.0.0/16`<br>

<br>Subnet: `AzureFirewallSubnet` (`10.0.1.0/24`) |
| **`firewall.bicep`** | `azureFirewalls`, `firewallPolicies` | SKU: Standard Tier (`AZFW_VNet`) |
| **`routeTable.bicep`** | `routeTables` | Route: `0.0.0.0/0` ➡️ Next Hop: `VirtualAppliance` (Firewall Private IP) |
| **`spoke.bicep`** | `virtualNetworks`, `virtualNetworkPeerings` | **Spoke 1:** Space `10.1.0.0/16`, Subnet `10.1.1.0/24`<br>

<br>**Spoke 2:** Space `10.2.0.0/16`, Subnet `10.2.1.0/24` |
| **`main.bicep`** | Orchestrator & Hub-to-Spoke Peerings | Links outputs (e.g., Firewall Private IP, Subnet IDs) across modules and builds return peering tunnels. |

---

## 🚀 Deployment Guide

### Prerequisites

1. **Azure CLI** (v2.50.0 or later recommended) or Azure PowerShell.
2. An active Azure Subscription with **Contributor** access or higher.
3. A pre-created Azure Resource Group.

### Step 1: Clone the Repository

```bash
git clone https://github.com/<your-username>/azure-hub-spoke-bicep.git
cd azure-hub-spoke-bicep

```

### Step 2: Create a Resource Group (If needed)

Select your preferred Azure deployment region (e.g., `eastus`, `westeurope`, `uksouth`).

```azurecli
az group create --name rg-hubspoke-demo --location uksouth

```

### Step 3: Execute the Deployment

Deploy the entire infrastructure suite via the `main.bicep` orchestrator.

```azurecli
az deployment group create \
  --resource-group rg-hubspoke-demo \
  --template-file main.bicep

```

---

## 🔒 Verification & Traffic Flow Mechanics

Once the deployment completes successfully, routing is structurally governed by two complementary layers:

1. **The Infrastructure Layer (VNet Peering):** Establishes the network paths between the Spokes and the Hub.
2. **The Routing Layer (UDR / Route Tables):** Makes using those paths mandatory.

```text
[Spoke Workload Subnet] 
       │
       ▼ (Hits UDR: 0.0.0.0/0)
[Next Hop: 10.0.1.4 (Azure Firewall)]
       │
       ▼ (Traverses Spoke-to-Hub Peering Highway)
[Azure Firewall (Hub VNet)] ───► Policy Check ───► [Internet / Destination Spoke]

```

> 💡 **Traffic Behavior Note:** Because the route table dictates that all traffic targeting `0.0.0.0/0` goes to the Firewall, any communication from **Spoke 1 to Spoke 2** will automatically hit the firewall first. To allow traffic to pass between spokes or out to the internet, you must add Application or Network Rule Collections to the deployed **`fw-hub-central-policy`**.