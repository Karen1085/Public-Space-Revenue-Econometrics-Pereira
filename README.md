# Analysis of Municipal Revenue Potential from Public Space in Pereira

## Project Overview
This project provides a technical and empirical evaluation of the municipal revenue generated through the economic exploitation of public space in **Pereira, Colombia**. [cite_start]Based on contracts historical data under **Agreement 078 of 2008**, the study analyzes the efficiency, equity, and sustainability of the current methodology[cite: 194, 195].

[cite_start]The primary goal is to provide a data-driven foundation for a new methodology that responds to urban dynamics and payment capacity[cite: 196].

## Methodology & Modeling
The study employs a log-linear econometric model to identify the determinants of municipal revenue:

[cite_start]**Equation:** $ln(Revenue_i) = \beta_0 + \beta_1 ln(Area_i) + \beta_2 ln(Density_i) + \gamma D_{Use} + \delta D_{Comuna} + \beta_3 Stratum_i + \beta_4 Distance_i + \beta_5 Commercial_i + X_i' \eta + u_i$ [cite: 249]

### Key Features:
- [cite_start]**Spatial Analysis:** Calculated distances using the **Haversine formula** to measure proximity to the City Hall (Alcaldía)[cite: 256].
- [cite_start]**Feature Engineering:** Developed indices for commercial density, socio-economic strata, and seasonal effects[cite: 255, 257, 301].
- **Data Cleaning:** Processed historical contracts, managing duplicates and revenue aggregation at the contract level.

## Key Findings
- [cite_start]**Revenue Heterogeneity:** High dispersion in contract values ($7.49M average), indicating the formula does not consistently discriminate by area magnitude[cite: 201, 272].
- [cite_start]**Spatial Determinants:** Locations in high-density areas tend to generate lower revenue, likely due to lower profitability in popular sectors[cite: 277, 279].
- [cite_start]**Commercial Impact:** Contracts in consolidated commercial zones increase contributions significantly (+3.3 coefficient)[cite: 298, 299].
- [cite_start]**Strata Neutrality:** Socio-economic classification does not currently influence revenue, suggesting an untapped potential for fee structures based on payment capacity[cite: 292, 293].

## Tools Used
- **Language:** Stata (Advanced Scripting)
- **Techniques:** OLS with Robust/Cluster Standard Errors, Geospatial Calculations, Descriptive Statistics, and Visualization.

##  Repository Structure
- `/scripts`: Full Stata do-file for data processing and modeling.
- `/docs`: Summary of findings and econometric results.# Public-Space-Revenue-Econometrics-Pereira
