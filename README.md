# Water Conservation Awareness: Networks, Agent-Based Modelling and Territorial Strategies

## Overview

This repository brings together selected data, analytical scripts and an agent-based model developed during the doctoral research of **Andrea Amaziles Antunes Alves de Carvalho Lousada**, at **Université de Montréal**.

The thesis investigates how synthetic social networks, agent-based modelling and territorial analysis can inform water conservation awareness campaigns in Brazil’s Federal District.

The research connects three analytical stages:

1. Construction and analysis of a synthetic social network informed by sociodemographic and water-consumption data.
2. Agent-based simulation of behavioural diffusion under alternative awareness campaign strategies.
3. Territorial analysis of network centralities and communities to propose differentiated campaign phases across Administrative Regions.

## Purpose of this repository

**The materials are provided for consultation, methodological review and examination of the procedures supporting the thesis.**

The scripts preserve the code, filenames and paths used in the author’s working environment. They were not consolidated into an automated execution package.

Execution in another environment requires adaptations, including:

- Updating file paths and working directories.
- Installing the required software and packages.
- Identifying the appropriate input files.
- Following dependencies between analytical stages.
- Accounting for software versions, random seeds and numerical precision.

Some scripts define functions, use objects created in earlier stages or refer to historical comparison files. Chapter-specific README files explain the selected materials and their roles.

## Repository structure

The materials are organized as follows. The collection is being assembled progressively; some folders or documents may be added in subsequent updates.

    abm-water-awareness-diffusion-model/
    ├── README.md
    ├── CITATION.cff
    ├── LICENSE.md
    ├── LICENSES/
    │   ├── code-license.txt
    │   └── data-documentation-license.txt
    ├── chapter_02_network_analysis/
    │   ├── README.md
    │   ├── scripts/
    │   ├── data/
    │   │   └── inputs/
    │   └── outputs/
    ├── chapter_03_agent_based_model/
    │   ├── README.md
    │   ├── model/
    │   ├── scripts/
    │   ├── data/
    │   │   └── inputs/
    │   └── outputs/
    └── chapter_04_territorial_strategy/
        ├── README.md
        ├── scripts/
        ├── data/
        │   └── inputs/
        └── outputs/
            ├── robustness/
            └── communities/

The repository focuses on the analytical materials associated with Chapters 2, 3 and 4. Chapters 1 and 5 provide the broader context, synthesis and perspectives of the thesis.

## Chapter 2 — Synthetic Network Construction and Analysis

This chapter develops a synthetic social network using individual and household attributes.

The selected materials document the preparation of network inputs, the generation and processing of links, and the analysis of network properties and territorial connections.

Where calculations were performed directly in Excel, their formulas and procedures are documented through the accompanying spreadsheets or explanatory material.

## Chapter 3 — Agent-Based Modelling

This chapter uses a NetLogo agent-based model to explore the diffusion of water conservation behaviour through a synthetic network.

The model represents heterogeneous agents, social influence, homophily, probabilistic adoption and changes in network connections. It supports comparisons between alternative awareness campaign strategies.

The chapter folder contains the selected model version and its supporting data, scripts and documentation. Model settings, experimental configurations and interpretation of outputs are described in the chapter-specific materials.

## Chapter 4 — Territorial Campaign Strategies

This chapter translates individual network positions and community structure into a territorial analysis of the Administrative Regions.

The materials cover:

- Individual centrality calculations and aggregation by Administrative Region.
- Community detection and territorial distribution.
- Community characteristics and partition stability.
- Classification of Administrative Regions into three hypothetical campaign phases.
- Sensitivity analyses and cartographic representations.

The proposed phases are exploratory planning hypotheses. Their internal stability does not establish their effectiveness in behavioural diffusion.

## Data sources and analytical scope

The research draws on official sources, including:

- **PDAD 2021**, produced by CODEPLAN, for sociodemographic and household information.
- **ADASA**, for administrative water-consumption information.
- Cartographic sources identified in the relevant chapter documentation.

The analytical framework covers **33 Administrative Regions**, corresponding to the territorial coverage of the survey used in the research. Later administrative divisions may appear in contextual maps without belonging to the analytical sample.

Water-consumption values originating from Administrative Region-level data should be interpreted at that level, including when assigned to individual agents.

## Nature of the synthetic network

**The network does not represent directly observed interpersonal relationships.**

Links are generated through explicit construction rules informed by individual and household attributes. Network centralities, communities and simulated diffusion therefore describe the constructed system under its stated assumptions.

Results are exploratory and should not be interpreted as direct predictions of population behaviour.

## Inputs, outputs and selected versions

The repository contains a selection of materials supporting the results presented in the thesis. It does not reproduce the complete working archive.

Input folders contain the data used by the selected analyses, or documentation identifying their location. Output folders contain selected derived datasets and results useful for checking the reported findings.

Files may retain their original names in Portuguese, French or English to preserve correspondence with the scripts.

Different research stages may use distinct network representations or subsets. Consult the relevant chapter README before combining files across chapters.

## Software and execution environment

The research uses:

- **NetLogo** for agent-based modelling.
- **R** for statistical analysis, network analysis, classification and visualization.
- **Python/Jupyter notebooks** for selected data-processing and network-construction procedures.
- **Excel** for selected calculations and data preparation.
- Additional tools identified in the chapter-specific documentation.

Consult the supplied execution metadata, including `sessionInfo.txt` where available, for recorded software and package versions.

## Citation

If you use these materials, please acknowledge their author and cite the repository and the associated thesis or publication relevant to your use.

Citation metadata will be provided in `CITATION.cff`. Chapter-specific documentation identifies related research outputs where applicable.

## Licensing and third-party materials

Consult `LICENSE.md` and the files in `LICENSES/` for the applicable terms as they are added to this release.

Third-party datasets and cartographic materials remain subject to their original terms. Inclusion in this repository does not transfer ownership or replace source-specific conditions.

## Author

**Andrea Amaziles Antunes Alves de Carvalho Lousada**  
Doctoral research in Geography  
Université de Montréal

Repository: https://github.com/AndreaLousada/abm-water-awareness-diffusion-model
