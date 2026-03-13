********************************************************************************
* PROJECT: Municipal Revenue Modeling - Public Space Exploitation
* LOCATION: Pereira, Colombia
* AUTHOR: Karen Liseth Atis Ortega
* DESCRIPTION: Data cleaning, geospatial distance calculation, and 
* econometric modeling for Agreement 078 (2008) modification.
********************************************************************************

clear all
set more off

/* 1. DATA LOADING AND INITIAL CLEANING */
* Update path to your local directory
import excel "data/raw/BASE_PUNTOS_CONTRATOS.xlsx", sheet("TABLA_PUNTOS") firstrow
drop FECHACONTRATO NRO

/* 2. PUBLIC SPACE USE CATEGORIZATION */
gen uso = .
replace uso = 1 if INSTRUMENT == "ADMINISTRACIÓN Y MANTENIMIENTO"
replace uso = 2 if INSTRUMENT == "APROVECHAMIENTO ESPECIFICO"
replace uso = 3 if INSTRUMENT == "CONCESION"
replace uso = 4 if INSTRUMENT == "USO TEMPORAL"

label define uso 1 "Admin & Maintenance" 2 "Specific Use" 3 "Concession" 4 "Temporary Use"
label values uso uso
drop if missing(uso)

* Manual corrections for specific observations
replace uso = 2 in 2
replace uso = 2 in 66
replace uso = 2 in 16

/* 3. CONTRACT VALUES & REVENUE AGGREGATION */
rename VIGENCIA year
destring year VALOR_CTO, replace 
gen revenue_raw = VALOR_CTO
format %16.0g revenue_raw

* Handling duplicate contracts to distribute revenue accurately
sort CTO_COD
duplicates tag CTO_COD, generate(rep_tag)
gen is_duplicate = 1 if rep_tag != 0
by CTO_COD: egen count_duplicates = total(is_duplicate)
replace count_duplicates = 1 if count_duplicates == 0

gen revenue_final = revenue_raw / count_duplicates

/* 4. AREA OCCUPANCY PROCESSING */
destring AREA_OCUPADA, replace 
rename AREA_OCUPADA area_raw

* Adjusting area for duplicate records and specific use types
gen area_adj = area_raw / count_duplicates
replace area_adj = 1 if uso == 4 & missing(area_adj)
replace area_adj = 1 if uso == 2 & inlist(USO_ESPACIO_TIPO, "TOLDO", "Parasol")

/* 5. GEOSPATIAL ANALYSIS: DISTANCE TO CITY HALL */
* Proximity analysis using Haversine Formula for spherical distance
rename lat latitud
rename T longitud

gen lat_alcaldia = 4.813217
gen long_alcaldia = -75.694672

* Conversion to radians
gen lat1_rad = latitud * _pi / 180
gen lon1_rad = longitud * _pi / 180
gen lat2_rad = lat_alcaldia * _pi / 180
gen lon2_rad = long_alcaldia * _pi / 180

* Haversine calculation (output in meters)
gen dlat = lat2_rad - lat1_rad
gen dlon = lon2_rad - lon1_rad
gen a = (sin(dlat/2))^2 + cos(lat1_rad) * cos(lat2_rad) * (sin(dlon/2))^2
gen c_dist = 2 * atan2(sqrt(a), sqrt(1-a))
gen distance_m = 6371000 * c_dist

/* 6. SOCIO-ECONOMIC AND LAND USE CONTEXT */
* Assigning neighborhood strata averages
gen stratum = .
* (Logic for Neighborhood Strata mapping as per local data)
* Example: replace stratum = 4.8494 if neighborhood_code == 1 ...

* Land Use Index: Ratio of commercial activities per neighborhood
gen commercial_index = .
* (Logic for Commercial soil prevalence as per GIS data)

/* 7. SEASONALITY ANALYSIS */
* Parsing variable date formats
gen strL clean_date = lower(trim(FECHAINICIO))
replace clean_date = regexr(clean_date, "^(\\d{1,2}/\\d{2})(\\d{4})$", "$1/$2")

gen double dt_fin = date(clean_date, "DMY", 2050)
format dt_fin %td

* Seasonality dummy: 1=High (Aug), 2=Medium (Apr/Dec), 3=Low
gen byte month_idx = month(dt_fin)
gen byte season = .
replace season = 1 if month_idx == 8
replace season = 2 if inlist(month_idx, 4, 12)
replace season = 3 if !missing(month_idx) & missing(season)
label define season_lbl 1 "High" 2 "Medium" 3 "Low"
label values season season_lbl

/* 8. ECONOMETRIC MODELING */
gen ln_revenue = ln(revenue_final)
gen ln_area = ln(area_adj)
gen ln_density = ln(densidad)

* Model 1: Basic OLS with Robust SE
reg ln_revenue ln_area ln_density i.uso i.comuna stratum distance_m, vce(cluster comuna)
estimates store m1

* Model 2: Full Specification (Land use + Seasonality)
reg ln_revenue ln_area ln_density i.uso i.comuna stratum distance_m commercial_index i.season, vce(cluster comuna)
estimates store m2

* Exporting results
estimates table m1 m2, star(.05 .01 .001) b(%9.3f)

/* 9. VISUALIZATION: PUBLICATION-READY PANELS */
* Creating dispersion panels with linear fits as seen in presentation panels A-D [cite: 221-237]
set scheme s2mono

* Panel A: Area Effect
twoway (scatter ln_revenue ln_area, mcolor(gs7)) (lfit ln_revenue ln_area, lcolor(black)), ///
    title("A) Occupied Area") name(p1, replace)

* Panel B: Population Density Effect
twoway (scatter ln_revenue ln_density, mcolor(gs7)) (lfit ln_revenue ln_density, lcolor(black)), ///
    title("B) Population Density") name(p2, replace)

graph combine p1 p2, col(2) title("Revenue Determinants in Pereira")
