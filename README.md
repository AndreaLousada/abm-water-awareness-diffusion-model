# ABM Water Awareness Diffusion Model

## Overview

This repository contains a NetLogo Agent-Based Model (ABM) developed to simulate the diffusion of water conservation behavior within an empirical social network representing residents of the Federal District of Brazil.

The model combines concepts from social network analysis, homophily theory, behavioral diffusion, and agent-based modeling to investigate how water-saving practices spread through interpersonal interactions. Agents are characterized by sociodemographic attributes, residential location, water consumption levels, and individual behavioral traits that influence their propensity to adopt conservation practices.

The social network is constructed from empirical data and enriched with dynamic rewiring mechanisms inspired by small-world network theory. Throughout the simulation, agents interact with their neighbors, exchange social influence, and decide whether to adopt rational water consumption behavior according to their individual resistance to change and the influence exerted by adopting neighbors.

The model evaluates three intervention scenarios:

* **No Campaign** – Baseline scenario in which behavioral change emerges exclusively through social interactions within the network.

* **General Campaign** – Awareness campaign targeting influential agents throughout the network based on multiple centrality measures, promoting widespread dissemination of conservation behavior.

* **Targeted Campaign** – Awareness campaign focused on influential agents located in strategically selected Administrative Regions characterized by high water consumption and strong interregional connectivity.

Model outputs include behavioral adoption rates, adoption timing, changes in water consumption, regional diffusion patterns, network centrality effects, and agent-level indicators exported for external analysis.

The model is documented following the ODD (Overview, Design Concepts, and Details) and ODD+D (ODD + Decision-Making) protocols.

---

## Research Motivation

Water scarcity has become one of the major environmental challenges facing urban regions worldwide. In the Federal District of Brazil, the severe water crisis experienced between 2016 and 2018 exposed the vulnerability of water supply systems and highlighted the need for strategies capable of promoting rapid and large-scale behavioral change.

Traditional awareness campaigns often assume that providing information is sufficient to change individual behavior. However, research in social and behavioral sciences suggests that the adoption of sustainable practices depends not only on information availability but also on social influence, peer reinforcement, network structure, and the characteristics of local communities.

From this perspective, water conservation behavior can be understood as a socially transmitted phenomenon that spreads through interpersonal interactions. Individuals are influenced by their social contacts, and behavioral change may emerge through processes of social reinforcement, homophily, and network diffusion.

This model investigates how water-saving behaviors spread through an empirical social network representing residents of the Federal District of Brazil. By comparing different awareness campaign strategies, the model explores how social network structures can be leveraged to accelerate collective adoption of sustainable water consumption practices.

The Federal District provides a particularly relevant case study due to its recent history of water scarcity, its pronounced socioeconomic heterogeneity, and the strong contrasts observed among its Administrative Regions, making it an ideal environment for studying the diffusion of pro-environmental behaviors at multiple social and territorial scales.

---

## Purpose

The purpose of this model is to examine how water conservation behavior spreads through an empirical social network and to assess how social influence, homophily, and network topology affect the diffusion process.

The model is used to compare alternative awareness campaign strategies and to evaluate their effects on behavioral adoption, water consumption reduction, and diffusion dynamics across a socially heterogeneous population.

Model outcomes are assessed through:

* Overall adoption rate
* Adoption time
* Water consumption reduction
* Temporal diffusion dynamics
* Regional diffusion patterns
* Diffusion across network centrality groups
* Campaign effectiveness

---

## Model Entities

### Agents

Agents represent residents of the Federal District of Brazil and are characterized by empirical sociodemographic and water consumption attributes.

Each agent contains:

* Unique identifier
* Administrative Region
* Age
* Income
* Education level
* Housing type
* Initial water consumption rate
* Final water consumption rate
* Change threshold
* Communication bias
* Adoption status
* Adoption time
* Campaign participation status
* Degree centrality
* Closeness centrality
* Betweenness centrality
* Eigenvector centrality

### Social Links

Agents are connected through undirected social relationships derived from an empirical social network.

Each link contains:

* Source agent
* Target agent
* Social weight

Link weights range from 1 to 4 and represent the relative strength of social influence between connected agents.

---

## Network Structure

The model relies on an empirical social network constructed from sociodemographic and water consumption data from the Federal District.

The complete network contains:

* 44,735 agents
* 205,020 social connections

During simulation, a representative subset of agents covering all 33 Administrative Regions is selected and expanded through their observed social connections.

The network exhibits small-world properties characterized by local clustering and short path lengths, facilitating behavioral diffusion.

---

## Behavioral Mechanisms

### Social Influence

Agents are influenced by the adoption status of their direct neighbors.

Social influence is weighted according to the strength of social ties and the proportion of connected adopters.

### Complex Contagion

Behavioral adoption requires repeated social reinforcement.

The probability of adoption increases as exposure to adopting neighbors accumulates.

### Homophily

Social interactions are influenced by similarity between agents.

Homophily is calculated using:

* Administrative Region
* Initial water consumption
* Housing type
* Income
* Education level
* Age

The relative weights used in the homophily function are:

* Administrative Region = 0.30
* Water Consumption = 0.20
* Housing Type = 0.15
* Income = 0.15
* Education = 0.10
* Age = 0.10

### Adoption Decision

Agents evaluate the weighted influence received from adopting neighbors.

Adoption probability is calculated through a logistic function that combines:

* Social influence
* Individual resistance to change
* Network exposure

### Dynamic Rewiring

The social network evolves over time.

At each tick, agents may replace an existing social connection with a new one exhibiting higher homophily.

This mechanism simulates the dynamic evolution of social relationships.

---

## Intervention Scenarios

### No Campaign

Behavioral diffusion emerges exclusively through social interactions.

### General Campaign

Campaign interventions are directed toward highly central agents identified through:

* Degree centrality
* Closeness centrality
* Betweenness centrality
* Eigenvector centrality

### Targeted Campaign

Campaign interventions are directed toward highly central agents located in strategically selected Administrative Regions:

* Plano Piloto
* Taguatinga
* Águas Claras
* Jardim Botânico
* Vicente Pires

These regions were selected because of their high interregional connectivity within the empirical network.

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

The empirical network was constructed using data from:

* PDAD (CODEPLAN)
* ADASA

---

## Simulation Process

1. Agent and network data are loaded from CSV files.
2. A representative sample of agents is selected.
3. Social connections are reconstructed.
4. Initial adopters are randomly assigned (5% of agents).
5. Campaign interventions are applied according to the selected scenario.
6. Agents interact with socially similar neighbors.
7. Adoption probabilities are calculated using a logistic function.
8. Water consumption is progressively reduced among adopters.
9. Social links may be rewired according to homophily.
10. Network indicators and adoption statistics are updated.
11. Results are exported.

The simulation stops when:

* All agents have adopted the behavior, or
* 100 ticks are reached.

---

## Output Indicators

The model records:

* Overall adoption rate
* Adoption time
* Water consumption reduction
* Total network water consumption
* Adoption by Administrative Region
* Adoption by centrality group
* Campaign reach
* Agent-level adoption trajectories
* Centrality measures

Simulation outputs are automatically exported as CSV files.

---

## Software

### Model Development

* NetLogo 6.4.0

### NetLogo Extensions

* csv
* table
* nw
* palette
* rngs
* stats
* string

### Data Analysis and Visualization

* R
* tidyverse
* RColorBrewer

---

## Scientific Foundations

The model integrates concepts from several complementary theoretical and methodological traditions:

### Behavioral Diffusion

* Diffusion of Innovations (Rogers, 2003)
* Theory of Planned Behavior (Ajzen, 1991)
* Nudge Theory (Thaler & Sunstein, 2008)

### Social Influence and Network Diffusion

* Complex Contagion (Centola, 2010; 2018)
* Social Influence Theory
* Social Network Analysis (Easley & Kleinberg, 2010)

### Network Structure

* Small-World Networks (Watts & Strogatz, 1998)
* Homophily Theory (McPherson, Smith-Lovin & Cook, 2001)

### Simulation and Computational Modeling

* Agent-Based Modeling (Epstein & Axtell, 1996)
* ODD Protocol (Grimm et al., 2006; 2010; 2020)
* ODD+D Protocol (Müller et al., 2013)

### Methodological Inspiration

The design of this model was partially inspired by network-oriented behavioral diffusion models that use homophily, social contagion, and centrality-based interventions to study the spread of socially desirable behaviors, particularly:

* Araujo, E., Ferro, M., & Silva, G. (2020). *Disconnecting for the Good: A Network-Oriented Model for Social Contagion of Opinions and Social Network Interventions to Increase Adherence to Social Distancing.*

The present model extends these concepts to the diffusion of water conservation behavior using empirical social network data, territorial heterogeneity, and water consumption indicators from the Federal District of Brazil.

---

## Documentation

Additional documentation available in this repository includes:

* ODD Protocol Description
* ODD+D Protocol Extension
* Model Description and Assumptions
* Data Dictionary
* Input Data Specifications
* Reproducibility Guide
* Simulation Parameters
* Sensitivity Analysis Results
* Experimental Design
* Results and Outputs Documentation

---

## Citation

## Citation

If you use this model in academic research, please cite:

> Lousada, A., & Perez, L. (2026).  
> *ABM Water Awareness Diffusion Model: Simulating Water Conservation Behavior Diffusion in the Federal District of Brazil* (Version 1.0) [Computer software].  
> Université de Montréal.

---

## Authors

### Andrea Lousada

PhD Candidate  
Department of Geography  
Université de Montréal  
Laboratory of Environmental Geosimulation (LEDGE)

### Liliana Perez

Professor and Research Supervisor  
Department of Geography  
Université de Montréal  
Laboratory of Environmental Geosimulation (LEDGE)


