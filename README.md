# ABM Water Awareness Diffusion Model

## Overview

This repository contains a NetLogo Agent-Based Model (ABM) developed to simulate the diffusion of water conservation behavior within a social network representing the population of the Federal District of Brazil.

The model was designed to evaluate how social influence, homophily, network topology, and public awareness campaigns affect the adoption of sustainable water consumption practices during periods of water scarcity.

The simulation compares three intervention strategies:

* No Campaign : Baseline scenario in which no awareness campaign is implemented and behavioral change occurs only through social interactions among agents.
* General Campaign: Broad awareness campaign that activates a distributed set of agents across the network, aiming to stimulate widespread diffusion of water-saving behaviors.
* Targeted Campaign: Focused awareness campaign that activates strategically selected agents in the most interconnected and high-consumption regions to maximize diffusion efficiency through key network positions.

The model is documented according to the ODD (Overview, Design Concepts, Details) and ODD+D protocols.

---

## Research Motivation

Water scarcity events have highlighted the limitations of traditional awareness campaigns based solely on information dissemination.

Behavioral change depends not only on access to information but also on social influence, peer reinforcement, network structure, and local social contexts.

This model investigates how water-saving behaviors spread through social networks and how public interventions can leverage network structures to accelerate collective adoption.

The Federal District of Brazil provides a particularly relevant case study due to the severe water crisis experienced between 2016 and 2018 and the strong socioeconomic heterogeneity observed across its Administrative Regions.

---

## Purpose

The main objective of the model is to compare the effectiveness of different awareness campaign strategies in promoting the adoption of rational water consumption behavior.

Model performance is evaluated using:

* Total adoption rate
* Time required for adoption
* Reduction in water consumption
* Spatial diffusion patterns
* Diffusion across network centrality levels

---

## Model Entities

### Agents

Agents represent residents of the Federal District.

Each agent possesses:

* Age
* Income
* Education level
* Housing type
* Administrative Region
* Initial water consumption
* Final water consumption
* Change threshold
* Communication bias
* Adoption status

### Social Links

Agents are connected through undirected social relationships.

Each link contains:

* Source agent
* Target agent
* Social weight

The weight represents the intensity of social influence between connected agents.

---

## Network Structure

The social network is derived from empirical data and contains:

* 44,735 agents
* 205,020 social connections

---

## Behavioral Mechanisms

### Social Influence

Agents receive influence from neighboring adopters.

Adoption probability increases as exposure to adopting neighbors increases.

### Complex Contagion

Behavioral change requires reinforcement from multiple social contacts rather than a single exposure.

### Homophily

Agents preferentially interact with socially similar individuals according to:

* Administrative Region
* Water consumption
* Housing type
* Income
* Education
* Age

### Dynamic Rewiring

Social links can be reorganized over time.

Agents may replace existing links with more socially similar contacts.

---

## Intervention Scenarios

### No Campaign

Behavior spreads exclusively through social interactions.

### General Campaign

Awareness interventions are applied to highly central agents throughout the network.

### Targeted Campaign

Awareness interventions are applied to highly central agents located in strategically selected Administrative Regions:

* Plano Piloto
* Vicente Pires
* Águas Claras
* Jardim Botânico
* Taguatinga

---

## Input Data

The model uses two input datasets.

### Nodes Dataset

Contains:

* Sociodemographic attributes
* Water consumption indicators
* Administrative Region
* Network centrality measures

### Edges Dataset

Contains:

* Social connections
* Link weights

The network was constructed from empirical data obtained from:

* PDAD (CODEPLAN)
* ADASA

---

## Simulation Process

1. Agents and social links are loaded.
2. Initial adopters are selected.
3. Campaign interventions are applied according to the selected scenario.
4. Agents interact with neighbors.
5. Adoption probabilities are calculated.
6. Water consumption is updated.
7. Network rewiring occurs.
8. Results are recorded.
9. The simulation ends when:

   * all agents adopt the behavior, or
   * 100 ticks are reached.

---

## Output Indicators

The model records:

* Adoption rate
* Adoption time
* Water consumption reduction
* Regional adoption patterns
* Centrality-based diffusion patterns
* Agent-level outputs

Simulation results are exported as CSV files.

---

## Software

Model development:

* NetLogo

Statistical analysis:

* R
* tidyverse
* RColorBrewer

---

## Scientific Foundations

The model integrates concepts from:

* Diffusion of Innovations (Rogers, 2003)
* Theory of Planned Behavior (Ajzen, 1991)
* Complex Contagion (Centola, 2010; 2018)
* Small-World Networks (Watts & Strogatz, 1998)
* Homophily Theory (McPherson et al., 2001)
* Agent-Based Modeling (Epstein & Axtell, 1996)

---

## Documentation

Additional documentation included in this repository:

* ODD Protocol
* ODD+D Extension
* Data Dictionary
* Reproducibility Guide
* Simulation Parameters
* Sensitivity Analysis Results

---

## Citation

Lousada, A., & Perez, L.

Simulating Awareness: Agent-Based Modeling of Water Conservation Behavior Diffusion Scenarios in the Federal District of Brazil.

Université de Montréal.

---

## Author

Andrea Lousada


