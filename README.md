# Water Conservation Awareness: Networks, Simulation and Territorial Strategies

## About the project

This project explores how social network structure, individual characteristics and territorial differences can inform water conservation awareness campaigns in Brazil’s Federal District.

It combines three complementary approaches:

- Construction and analysis of a synthetic social network informed by sociodemographic and water-consumption data.
- Agent-based modelling of behavioural diffusion under alternative campaign strategies.
- Territorial analysis of network centralities and communities to identify potential campaign priorities.

## Repository contents

| Folder | Contents |
| --- | --- |
| `chapter_02_network_analysis/` | Synthetic network construction, processing and structural analysis. |
| `chapter_03_agent_based_model/` | NetLogo model and supporting simulation materials. |
| `chapter_04_territorial_strategy/` | Territorial indicators, community analysis, campaign-phase classification and sensitivity tests. |

The folder numbering follows the original research documentation. Each folder includes a README describing its data, scripts and selected outputs.

Materials are being added progressively.

## Using the materials

**The scripts are provided for consultation and methodological review.**

They preserve the code, filenames and paths used in the original working environment. Execution on another computer requires adaptations to paths, dependencies, input-file locations and the sequence of analytical steps.

Some scripts rely on objects generated earlier or refer to historical comparison files. Consult the documentation in each folder before executing them.

Original filenames may be in Portuguese, French or English.

## Data and scope

The project uses processed data from PDAD 2021, ADASA and the cartographic sources identified in the accompanying documentation.

The analyses cover 33 Administrative Regions of Brazil’s Federal District, corresponding to the territorial coverage of the survey used in the project.

**Network links are synthetic: they are generated through explicit construction rules and do not represent directly observed interpersonal relationships.**

Water-consumption data provided at Administrative Region level should be interpreted at that level, including when assigned to individual agents.

The analyses and simulations are exploratory. Their results depend on the selected data, construction rules and model assumptions.

## Software

The materials include:

- NetLogo models.
- R scripts.
- Python/Jupyter notebooks.
- Excel spreadsheets.
- Cartographic data and selected derived outputs.

Software versions and execution settings are documented where available.

## Citation and licensing

See `CITATION.cff` for citation information and `LICENSE.md` for reuse conditions.

Third-party data and cartographic materials remain subject to their original terms.
