// -----------------------------------------------------------------------------
// -------------------------------------------------------------------------- //
* 	           Aggregates macro variables to Regions
// -------------------------------------------------------------------------- //
// -----------------------------------------------------------------------------

// Note: The purpose of this do-file is to aggregate some of the macro variables 
// in order to calculate estimates for the well-defined regions and world estimates.

// --------------- 0.  Index -------------------------------------------------//
// 	1. Get Macroeconomic data 
// 		1.1  Store PPP and exchange rates as extra variables
// 		1.2 Get Macro Variables to be aggregated 
//      1.3  Store weighted data_quality for: Prices and exchange rates 1970-$pastyear (only data_quality)
// 		1.3 Generate constant, current and XR comparable values
///     2.3  Calculation: Prices and exchange rates 1970-$pastyear (only data_quality)
//  2. Generate Regional Aggregations
//      2.1  Call the region definition
//		2.2  Calculation: Population 1800-$pastyear
// 		2.3  Calculation: Macro variables 1970-$pastyear
// 			2.3.1 Expansion of the macro variables to the subregions OL and OK
//          2.3.2 Expansion of the macro variables to the subregions QP and QF
//  3. Generate World Aggregations
// 		3.1 Calculate WO
//  4. Generate currency values, price indexes and xrates
// 		4.1 Generate W and Y of the regional variables
//		4.2 Use mnninc values for estimating regional price indexes and XR
// 		4.3 Retain only MER USD values of regions
//		4.4 Call intlcu for regions 
//      4.5 Format for appending  
//  5. Merge Historical regions from Nievas & Piketty (2025)
//  	5.1 Calculate missing conf  
//      5.2. Bring wealth to product ratios (y)
//      5.3. Generate constant $pastyear monetary values
//      5.4. Calculate wealth to income ratios (w)
// 		5.5. Extend exchange rate to regions-MER before 1970 
// 		5.6. Extend PPP to regions-MER before 1970
//		5.7. Extend exchange rate to regions-MER before 1970
//      5.7. Complete Price index for regions -PPP  
//      5.8.  Extend Population to regions-PPP
// 		5.9.  Extend aggregates  to regions-PPP
//      5.8.  Complete intclu 
//      5.11. Exclusion checks
//  6. Merge Historical countries from Nievas & Piketty (2025)
//  7. Final Formating and export
//      7.1. Pile countries 
//      7.2. Add regions
//      7.3.  Save
//  8. Create metadata
//------------------------------------------------------------------------------
clear all
tempfile regions_index
save    `regions_index', emptyok



tempfile regions_npopul
save    `regions_npopul', emptyok

tempfile regions_rest
save    `regions_rest', emptyok


// -------------------------------------------------------------------------- //
* 	1. Get Macroeconomic data 
// -------------------------------------------------------------------------- //

// --------- 1.1  Store PPP and exchange rates as extra variables ----------- //

use "$work_data/add-wealth-aggregates-output.dta", clear
drop s_

keep if substr(widcode, 1, 3) == "xlc"

keep if year == $pastyear
keep iso widcode value
duplicates drop iso widcode, force
greshape wide value, i(iso) j(widcode) string
foreach v of varlist value* {
	drop if `v' >= .
}
rename valuexlceup999i pppeur
rename valuexlceux999i exceur
rename valuexlcusp999i pppusd
rename valuexlcusx999i excusd
rename valuexlcyup999i pppcny
rename valuexlcyux999i exccny
drop if inlist(iso, "CN-UR", "CN-RU")


tempfile pppexc
save "`pppexc'"


// --------- 1.2 Get Macro Variables to be aggregated ----------------------- //

* Call Data
use "$work_data/add-wealth-aggregates-output.dta", clear
drop  s_ // data_quality

// Keep desired variables
keep if p == "pall"
gen     flag= 0
* Keep populations
replace flag= 1 if  (substr(widcode, 1, 6) == "npopul" & inlist(substr(widcode, 10, 1), "i", "f", "m"))
* keep wealth aggregates		
replace flag= 1 if  inlist(widcode, "mnninc999i", "mndpro999i", "mgdpro999i") | ///
				   (inlist(widcode, "mgweal999i", "mhweal999i","mnweal999i", "mpweal999i")  & year>=1980) 

replace flag= 1	if inlist(substr(widcode, 1, 6),"mnwnxa","mnwgxd","mnwgxa")
					
replace flag= 1	if (inlist(substr(widcode, 1, 6),        "mnwnfa","mnwhou","mnwbus", "mnwagr", "mnwboo")                   | /// 
				  inlist(substr(widcode, 1, 6), "mnwdka","mcwres","mgwass", "mpwnfa","mpwhou","mpwbus","mpwagr") | ///  
				  inlist(substr(widcode, 1, 6), "mpwodk","mpwfin","mpwfiw", "mpweqi", "mpwpen","mpwdeb","miweal","mcwboo") | ///  
				  inlist(substr(widcode, 1, 6), "mcwnfa","mcwhou","mcwbus", "mcwfin", "mcwdeb","mcwdeq","mgwnfa","mgwhou") | ///  
				  inlist(substr(widcode, 1, 6), "mgwbus","mgwfin","mgwdeb"))  & year>=1980 //  "mnweal"  ,"mpweal","mhweal" ,"mgweal" "icwtoq",
* Keep Macro variables
replace flag= 1 if inlist(substr(widcode, 1, 6), "mnnfin", "mfinrx", "mfinpx", "mcomnx", "mpinnx", "mnwnxa", "mnwgxa", "mnwgxd") ///
				 | inlist(substr(widcode, 1, 6), "mcomhn", "mfkpin", "mconfc", "mcomrx", "mcompx", "mpinrx", "mpinpx", "mfdinx") ///
				 | inlist(substr(widcode, 1, 6), "mfdirx", "mfdipx", "mptfnx", "mptfrx", "mptfpx", "mflcin", "mflcir", "mflcip") /// 
				 | inlist(substr(widcode, 1, 6), "mncanx", "mtbnnx", "mcomnx", "mopinx", "mscinx", "mtbxrx", "mtbmpx", "mopirx") /// 
				 | inlist(substr(widcode, 1, 6), "mopipx", "mscirx", "mscipx", "mfkarx", "mfkapx", "mfkanx", "mtgncx", "mtgxcx") /// 
				 | inlist(substr(widcode, 1, 6), "mtaxnx", "mfsubx", "mftaxx", "mtgnmx", "mtgxmx", "mtgmmx", "mtgmcx") /// 
				 | inlist(substr(widcode, 1, 6), "mtgmpx", "mtgnnx", "mtgxrx", "mtsmpx", "mtsnnx", "mtsxrx") ///
				 | inlist(substr(widcode, 1, 6), "mexpgo", "mgpsge", "mdefge", "mpolge", "mecoge", "menvge", "mhouge", "mheage") ///
				 | inlist(substr(widcode, 1, 6), "mrecge", "meduge", "medpge", "medsge", "medtge", "msopge", "mspige", "msacge") ///
				 | inlist(substr(widcode, 1, 6), "msakge", "mrevgo", "mpitgr", "mcitgr", "mscogr", "mpwtgr", "mintgr", "mottgr") /// 
				 | inlist(substr(widcode, 1, 6), "mntrgr", "mpsugo", "mretgo","mssugo")   

replace flag= 1 if 	inlist(substr(widcode, 1, 6), "mfdixa", "mfdixd", "mfdixn", "mgninc", "mptdpx", "mptdrx", "mptdxa", "mptdxd") | ///
					inlist(substr(widcode, 1, 6), "mptepx", "mpterx", "mptexa", "mptexd", "mptfrn", "mptfrp", "mptfrr", "mptfxa") | ///
					inlist(substr(widcode, 1, 6), "mptfxd", "mptfxn", "mptrrx", "mptrxa", "mscgnx", "mscgpx", "mscgrx", "msconx") | ///
					inlist(substr(widcode, 1, 6), "mscopx", "mscorx", "mscrnx", "mscrpx", "mscrrx", "mtsonx", "mtsopx", "mtsorx") | ///
					inlist(substr(widcode, 1, 6), "mtstnx", "mtstpx", "mtstrx", "mtsvnx", "mtsvpx", "mtsvrx") // New set of variables  16/JUL/25

replace flag= 1 if (inlist(substr(widcode, 1, 6), "mptxgo", "mgvato", "mgvago", "mceugo", "mgsrgo", "mnsrgo", "mcfcgo", "mgvaco") | ///
				    inlist(substr(widcode, 1, 6), "mceuco", "mgsrco", "mnsrco", "mcfcco", "mgvahn", "mceuhn", "mgmxhn", "mnmxhn") | ///
				    inlist(substr(widcode, 1, 6), "mccmhn", "mgsrhn", "mnsrhn", "mccshn")) & year>=1980 
					
* Keep exchange rates and indexes
replace flag= 1 if inlist(substr(widcode, 1, 6), "xlcusx", "xlcusp", "xlceux", "xlceup", "xlcyux", "xlcyup") /// 
				 | inlist(substr(widcode, 1, 6), "inyixx") // , "intlcu","xrerus") ///
			//     | (substr(widcode, 1, 1) == "m")
drop if flag==0
drop flag

preserve 
// Generate list for calculating W and Y ratios
	drop data_quality
	keep if  substr(widcode,1,1)=="m"
	keep  widcode
	duplicates drop
	replace widcode=substr(widcode,2,10)
	sort widcode
	glevelsof widcode, local(agg_var)
restore 

/*
// Retain price index and xrates MER and PPP for calculating 
preserve
	keep if year<1970
	keep if  inlist(widcode,"inyixx999i", "xlcusx999i", "xlcusp999i", "xlceux999i", "xlceup999i", "xlcyux999i", "xlcyup999i")
	keep iso year widcode value
	reshape wide value, i(iso year) j(widcode) string
	tempfile country_idx
	save    `country_idx'
restore
*/

* Formating
drop currency
rename data_quality q_
greshape wide value q_, i(iso year p) j(widcode) string
renvars value*, pred(5)

// ----->> Data in LCU Constant Prices

// --------- 1.3  Store weighted data_quality for: Prices and exchange rates 1970-$pastyear (only data_quality)
// Note: the prices and ewcahgne retes are calcuated implictly from the added nninc expressed in 
// different currencies and terms. Here we want to retain a weighted averages data_quality o these 
// variables that will allocated latter, in section 4.2

// Call the Regions defitions
merge m:1 iso using "$work_data/import-core-country-codes-output.dta", nogen keep(matched)
drop titlename shortname TH corecountry 

foreach x of varlist region* {
preserve
	*keep iso year q_inyixx999i q_xlceup999i q_xlceux999i q_xlcusp999i q_xlcusx999i q_xlcyup999i q_xlcyux999i npopul999i region*  
	drop if missing(`x')
	*collapse (sum) mcitgr999i_pppeur-mnninc999i_nomyup, by(year `x')
	collapse (mean) q_inyixx999i q_xlceup999i q_xlceux999i q_xlcusp999i q_xlcusx999i q_xlcyup999i q_xlcyux999i [weight = npopul999i], by(year `x')
	
	rename `x' region
	
	tempfile `x'
	append using `regions_index'
	save "`regions_index'", replace
restore
}

// --------- 1.3 Generate constant, current and XR comparable values -------- //
// Add PPP and exchange rates 
merge n:1 iso using "`pppexc'", nogenerate 

//Make a copy of variable list for using in section 2.3.1 Expansion of the macro 
//variables to the subregions OL and OK
ds iso year p npopul*  ppp* exc* xlc* inyixx* q_* region*, not    // xrerus intlcu
local allvars `r(varlist)'

// Calculate convert LCU constant values to PPP(USD, EUR, CNY) and MER (USD, EUR, CNY) values
ds iso year p npopul*  ppp* exc* xlc* inyixx region* , not  // xrerus intlcu
*foreach v in `r(varlist)' {
foreach v in mnninc999i {
	foreach l of varlist ppp* exc* {
		gen double `v'_`l' = `v'/`l' 
		gen int   q_`v'_`l'= q_`v'
	}
}

*merge  1:1 iso year usign "`country_idx'", nogen keep(master match)
foreach v in `allvars' {
	foreach l in xlceu xlcus xlcyu {
		foreach x in x p {
			gen double `v'_`l'`x'_curr = (`v'*inyixx999i)/`l'`x'999i 
			gen int  q_`v'_`l'`x'_curr = q_`v'
		}
	}
}


// ----->> Data in MER (USD, EUR, CNY) and PPP (USD, EUR, CNY) Constant Prices

// Calculate nninc in current prices in MER and PPP currencies
foreach l in x p {
	foreach c in us eu yu{
		generate double mnninc999i_nom`c'`l' = (mnninc999i*inyixx)/xlc`c'`l'
		generate int  q_mnninc999i_nom`c'`l' = q_mnninc999i
	}
}

// ----->> Data in MER (USD, EUR, CNY) and PPP (USD, EUR, CNY) Current Prices

*drop mcitgr999i-mtaxnx999i pppeur-exccny inyixx999i xlc*
drop mccmhn999i-mtsxrx999i q_mccmhn999i-q_mtsxrx999i  pppeur-exccny  xlc* q_xlc*   *inyixx999i // xrerus999i intlcu999i

tempfile countries
save `countries'  

// -------------------------------------------------------------------------- //
* 	2. Generate Regional Aggregations
// -------------------------------------------------------------------------- //

// --------- 2.1  Call the region definition
preserve
	collapse (firstnm) region*, by(iso year)
	generate region7 = "World"
	greshape long region, i(iso year) j(j)
	drop j
	drop if region == ""
	generate value = 1
	duplicates drop
	greshape wide value, i(region year) j(iso)
	foreach v of varlist value* {
		replace `v' = 0 if missing(`v')
	}
	renvars value*, predrop(5)
	rename region iso
	merge m:1 iso using "$work_data/import-region-codes-output.dta", keep(matched) nogen
	drop iso shortname matchname
	rename titlename region 
	order region AD
	gsort region year
	
	export excel "$wid_dir/wid-regions-list.xlsx", sheet("WID", replace) firstrow(variables)
restore
// --------- 2.2  Calculation: Population 1800-$pastyear
* The population data is available for all the core countries since 1800 
foreach x of varlist region* {
preserve
	drop if missing(`x')
	collapse (rawsum) npopul001f-npopul999m (mean) q_npopul001f-q_npopul999m[weight=npopul999i], by(year `x')
	
	rename `x' region
	
	tempfile `x'
	append using `regions_npopul'
	save "`regions_npopul'", replace
restore
}

// --------- 2.3  Calculation: Macro variables 1970-$pastyear

keep if year>=1970 

order iso year p npopul* q_npopul* m* q_m* region*
foreach x of varlist region* {
preserve
	drop if missing(`x')
	*collapse (sum) mcitgr999i_pppeur-mnninc999i_nomyup, by(year `x')
	collapse (rawsum) mnninc999i_pppeur-mnninc999i_nomyup (mean)  q_mnninc999i_pppeur-q_mnninc999i_nomyup [weight = npopul999i], by(year `x')
	
	rename `x' region
	
	tempfile `x'
	append using `regions_rest'
	save "`regions_rest'", replace
restore
}

use  "`regions_npopul'", clear
merge 1:1 region year using  "`regions_rest'", nogenerate
gsort region year 


// --------- 2.3.1 Expansion of the macro variables to the subregions OL and OK
* Following the simplifaction of the WID region in 2025, only OK(other NorthAmerica) 
*       and OL(other Occeania) were retained as subregions of NAOC (OH). In order to 
*       complete the data for these regions,  we used the ratio between the GDP
*       percapita of OL and the one of OH (assigning 1- ratio to OK) for cacluating 
*       proportional values of the macroeconomic variables for each subregions 
*       comming from the values of the whole residual region OH.

* Step 1: call the GDP and population of OL and OH and calculate the percapita GDP
preserve
	keep if inlist(region,"OL","OH") & year==1970
	keep year region npopul999i mgdpro999i*
	*drop  *_curr
	foreach p in eu us yu {
		foreach c in p x {
			*replace mgdpro999i_xlc`p'`c'_curr= mgdpro999i_xlc`p'`c'_curr /npopul999i
			rename  mgdpro999i_xlc`p'`c'_curr `p'`c'
			}
	}
	drop npopul999i
	
* Step 2: calculate the ration GDPPerCap_OL/GDPPerCap_OH
	reshape wide eux eup usx usp yux yup, i(year) j(region) string
		foreach c in p x {
			foreach p in eu us yu {
				replace `p'`c'OL= `p'`c'OL/`p'`c'OH
				}
			}

	drop *OH
	reshape long
* Step 3: calculate the 1- ration for OK
	expand 2, gen(xpnd)
	replace region="OK" if xpnd==1
	drop  year xpnd
	foreach v in eux eup usx usp yux yup {
		replace `v'=1-`v' if region=="OK"
	}
	label data "Generated by aggregate-macro-regions.do"
	save "$work_data/ratioOKOL.dta",replace
restore

* Step 4: Make a copy of macroeconomic variables of OH
preserve
	keep if inlist(region,"OH") //& year<1970
	drop npopul*
	renvars mnninc999i_pppeur-mnninc999i_nomyup, pref("OH")
	expand 2, gen(xpnd)
	replace region="OK" if xpnd==0
	replace region="OL" if xpnd==1
	drop xpnd
	
	tempfile OH_data
	save `OH_data'
restore
* Step 5: Bring OH variables and ratios to the existing macroencomi variables
merge 1:1 region year using "`OH_data'",   nogenerate
merge m:1 region      using "$work_data/ratioOKOL.dta", nogenerate

* Step 6: Fill the macroeconomic variables for the missing years
*    Step 6.1:  Extrapolate proportionaly(based on ratio) the OH data to OK and OL 
foreach v of local allvars {
    foreach p in p x {
        foreach c in eu us yu {
            replace   `v'_xlc`c'`p'_curr = OH`v'_xlc`c'`p'_curr  * `c'`p'   if inlist(region, "OK", "OL") & year < 1970
			replace q_`v'_xlc`c'`p'_curr = 1 if !missing(`v'_xlc`c'`p'_curr) & inlist(region, "OK", "OL") & year < 1970 
			gen     s_`v'_xlc`c'`p'_curr = "`v'"+ region +"_ratio(agdpro" + region + "1970/agdproOH1970)" if !missing(`v'_xlc`c'`p'_curr) & inlist(region, "OK", "OL") & year < 1970 
			
        }
    }
}

foreach c in us eu yu {
	foreach p in x p {
		replace   mnninc999i_nom`c'`p'= OHmnninc999i_nom`c'`p' * `c'`p'     if inlist(region, "OK", "OL") & year < 1970
		replace q_mnninc999i_nom`c'`p'= 1 if  !missing(mnninc999i_nom`c'`p') & inlist(region, "OK", "OL") & year < 1970
		gen     s_mnninc999i_nom`c'`p'= "nninc"+ region +"_ratio(agdpro" + region + "1970/agdproOH1970)" if  !missing(mnninc999i_nom`c'`p') & inlist(region, "OK", "OL") & year < 1970
	}
}


*    Step 6.2:  Extrapolate proportionaly(based on ratio) the OH data to OK and OL for new NP2025 variables from 1970
foreach v in mtgncx999i mtgxcx999i mtgmcx999i mtgnmx999i mtgxmx999i mtgmmx999i {
    foreach p in p x {
        foreach c in eu us yu {
            replace   `v'_xlc`c'`p'_curr = OH`v'_xlc`c'`p'_curr  * `c'`p'   if inlist(region, "OK", "OL") & year < 1970
			replace q_`v'_xlc`c'`p'_curr = 1 if !missing(`v'_xlc`c'`p'_curr) & inlist(region, "OK", "OL") & year < 1970
			replace s_`v'_xlc`c'`p'_curr = "`v'"+ region +"_ratio(agdpro" + region + "1970/agdproOH1970)" if !missing(`v'_xlc`c'`p'_curr) & inlist(region, "OK", "OL") & year < 1970
        }
    }
}

drop OH* eux eup usx usp yux yup


// --------- 2.3.2 Expansion of the macro variables to the subregions QF and QP
* Following the simplifaction of the WID region in 2025, only QF(NorthAmerica) 
*       and QP(Occeania) were retained as subregions of NAOC (XB). In order to 
*       complete the data for these regions,  we used the ratio between the GDP
*       percapita of OL and the one of XB (assigning 1- ratio to QF) for cacluating 
*       proportional values of the macroeconomic variables for each subregions 
*       comming from the values of the whole region XB.

* Step 1: call the GDP and population of QF and XB and calculate the percapita GDP
preserve
	keep if inlist(region,"QF","XB") & year==1970
	keep year region npopul999i mgdpro999i*
	*drop  *_curr
	foreach p in eu us yu {
		foreach c in p x {
			*replace mgdpro999i_xlc`p'`c'_curr= mgdpro999i_xlc`p'`c'_curr /npopul999i
			rename  mgdpro999i_xlc`p'`c'_curr `p'`c'
			}
	}
	drop npopul999i
	
* Step 2: calculate the ration GDPPerCap_QF/GDPPerCap_XB
	reshape wide eux eup usx usp yux yup, i(year) j(region) string
		foreach c in p x {
			foreach p in eu us yu {
				replace `p'`c'QF= `p'`c'QF/`p'`c'XB
				}
			}

	drop *XB
	reshape long
* Step 3: calculate the 1- ration for QF
	expand 2, gen(xpnd)
	replace region="QP" if xpnd==1
	drop  year xpnd
	foreach v in eux eup usx usp yux yup {
		replace `v'=1-`v' if region=="QP"
	}
	label data "Generated by aggregate-macro-regions.do"
	save "$work_data/ratioQPQF.dta", replace
restore

* Step 4: Make a copy of macroeconomic variables of XB
preserve
	keep if inlist(region,"XB") //& year<1970
	drop npopul*
	renvars mnninc999i_pppeur-mnninc999i_nomyup, pref("XB")
	expand 2, gen(xpnd)
	replace region="QP" if xpnd==0
	replace region="QF" if xpnd==1
	drop xpnd
	
	tempfile XB_data
	save `XB_data'
restore
* Step 5: Bring XB variables and ratios to the existing macroencomic variables
merge 1:1 region year using "`XB_data'",   nogenerate
merge m:1 region      using "$work_data/ratioQPQF.dta", nogenerate

* Step 6: Fill the macroeconomic variables for the missing years
*    Step 6.1:  Extrapolate proportionaly(based on ratio) the OH data to OK and OL
foreach v of local allvars {
    foreach p in p x {
        foreach c in eu us yu {
            replace   `v'_xlc`c'`p'_curr = XB`v'_xlc`c'`p'_curr  * `c'`p'   if inlist(region, "QP", "QF") & year < 1970
			replace q_`v'_xlc`c'`p'_curr = 1 if !missing(`v'_xlc`c'`p'_curr) & inlist(region, "QP", "QF") & year < 1970
			replace s_`v'_xlc`c'`p'_curr = "nninc"+ region +"_ratio(agdpro" + region + "1970/agdproXB1970)" if !missing(`v'_xlc`c'`p'_curr) & inlist(region, "QP", "QF") & year < 1970
        }
    }
}

foreach c in us eu yu {
	foreach p in x p {
		replace   mnninc999i_nom`c'`p' = XBmnninc999i_nom`c'`p' * `c'`p'    if inlist(region, "QP", "QF") & year < 1970
		replace q_mnninc999i_nom`c'`p' = 1 if !missing(mnninc999i_nom`c'`p') & inlist(region, "QP", "QF") & year < 1970
		replace s_mnninc999i_nom`c'`p' = "nninc"+ region +"_ratio(agdpro" + region + "1970/agdproXB1970)" if !missing(mnninc999i_nom`c'`p') & inlist(region, "QP", "QF") & year < 1970
	}
}

*    Step 6.2:  Extrapolate proportionaly(based on ratio) the OH data to OK and OL for new NP2025 variables from 1970
foreach v in tgncx tgxcx tgmcx tgnmx tgxmx tgmmx {
    foreach p in p x {
        foreach c in eu us yu {
            replace   m`v'999i_xlc`c'`p'_curr = XBm`v'999i_xlc`c'`p'_curr  * `c'`p'    if inlist(region, "QP", "QF") & year < 1970
			replace q_m`v'999i_xlc`c'`p'_curr = 1 if !missing(m`v'999i_xlc`c'`p'_curr ) & inlist(region, "QP", "QF") & year < 1970
			replace s_m`v'999i_xlc`c'`p'_curr = "`v'"+ region +"_ratio(agdpro" + region + "1970/agdproXB1970)" if !missing(m`v'999i_xlc`c'`p'_curr ) & inlist(region, "QP", "QF") & year < 1970
        }
    }
}
drop XB* eux eup usx usp yux yup
order region year npopul*  m* q_npopul* q_m* s_m*
// -------------------------------------------------------------------------- //
* 	3. Generate World Aggregations
// -------------------------------------------------------------------------- //
//------- 3.1 Calculate WO
preserve
	keep if inlist(region, "QE","XB","XF","XL","QL","XN","XR","XS") & year<1970
	order region year npopul*  m* q_npopul* q_m* s_m*
	ds year region, not
	collapse (rawsum) npopul001f-npopul999m (mean) q_npopul001f-q_npopul999m [weight = npopul999i] , by(year) // mnninc999i_nomyup, by(year)
	generate region = "WO"
	
	tempfile world_1800
	save `world_1800'
restore

** Note: here the program sum all the values available for each avariables. For 
**       the 216 core countries after 1970 this will lead to world aggregates. 
**       Before 1950, a world estimation based on the continents will lead to 
**       estimates.
preserve
	* Call country data 
	use "`countries'", clear
	* Keep only corecountries
	merge m:1 iso using "$work_data/import-core-country-codes-output.dta", nogen keepusing(corecountry) 

	* keep only core countries
	keep if corecountry == 1 & year>=1970 //| (inlist(iso, "OA", "OB", "OC", "OD", "OE", "OH", "OI", "OJ", "QM") & year>=1970)

	* Calculate world sum for all the years and variables included
	*ds year iso p, not
	order iso year npopul*  m* q_npopul* q_m* //s_m*
	collapse (rawsum) npopul001f-mnninc999i_nomyup (mean) q_npopul001f-q_mnninc999i_nomyup [weight = npopul999i], by(year)
	generate region = "WO"

	tempfile world_1970
	save `world_1970'
restore

append using "`world_1800'"
append using "`world_1970'"
 
 
// -------------------------------------------------------------------------- //
* 	4. Generate currency values, price indexes and xrates .
// -------------------------------------------------------------------------- //

// --------- 4.1 Generate W and Y of the regional variables ----------------- //
* Format
renvars npopul001f-npopul999m mnninc999i_pppeur-mnninc999i_nomyup, pref("value")
/*
* Calculate W values for the macro variables ( variables as shares of nninc)
foreach v of local agg_var {
	gen double valuew`v'_excusd = valuem`v'_excusd/valuemnninc999i_excusd
}
drop  valuewnninc999i_excusd

* Calculate y values for the macro variables ( variables as shares of gdpro)
foreach v of  local agg_var {
	gen double valuey`v'_excusd = valuem`v'_excusd/valuemgdpro999i_excusd
}
drop  valueygdpro999i_excusd
*/
** Formating
duplicates tag year region, gen(dup)
duplicates tag , gen(dup1)
assert dup == 0 & dup1 == 0
drop dup*


duplicates drop
greshape long value q_ s_, i(year region) j(widcode) string

assert value==0 if strpos(widcode, "npopul") & !inlist(substr(widcode,7,3),"014", "156", "991", "992", "997", "999") & year<1950 //& region!="WO"







drop            if strpos(widcode, "npopul") & !inlist(substr(widcode,7,3),"014", "156", "991", "992", "997", "999") & year<1950
drop if year<1970 & substr(widcode,1,1) != "n" // Keep only npopul variables before 1970


// --------- 4.2 Use mnninc values for estimating regional price indexes and XR //
preserve
	keep if strpos(widcode, "mnninc999i")
	drop q_ s_
	greshape wide value, i(year region) j(widcode) string
	renvars value*, pred(5)
	merge 1:1 region year using  "`regions_index'", nogenerate keep(master match) update replace
	// PPPs
	*constant
	//generate valuexlceup999i = mnninc999i_pppusd/mnninc999i_pppeur 
	//generate valuexlcusp999i = mnninc999i_pppusd/mnninc999i_pppusd 
	//generate valuexlcyup999i = mnninc999i_pppusd/mnninc999i_pppcny 
	*nominal 
	generate double valuexlceup999i     = mnninc999i_nomusx/mnninc999i_nomeup 
	generate double valuexlcusp999i     = mnninc999i_nomusx/mnninc999i_nomusp 
	generate double valuexlcyup999i     = mnninc999i_nomusx/mnninc999i_nomyup 
	generate double valuexlceup999i_ppp = mnninc999i_nomusp/mnninc999i_nomeup 
	generate double valuexlcusp999i_ppp = mnninc999i_nomusp/mnninc999i_nomusp 
	generate double valuexlcyup999i_ppp = mnninc999i_nomusp/mnninc999i_nomyup 
	
	*generate q_xlceup999i     = 
	*generate q_xlcusp999i     = 
	*generate q_xlcyup999i     = 
	generate q_xlceup999i_ppp = q_xlceup999i
	generate q_xlcusp999i_ppp = q_xlcusp999i
	generate q_xlcyup999i_ppp = q_xlcyup999i
	
	generate s_xlceup999i     = "inplicitnninc"
	generate s_xlcusp999i     = "inplicitnninc"
	generate s_xlcyup999i     = "inplicitnninc"
	generate s_xlceup999i_ppp = "inplicitnninc"
	generate s_xlcusp999i_ppp = "inplicitnninc"
	generate s_xlcyup999i_ppp = "inplicitnninc"
	
	// MERs
	*constant
	//generate valuexlceux999i = mnninc999i_excusd/mnninc999i_exceur 
	//generate valuexlcusx999i = mnninc999i_excusd/mnninc999i_excusd 
	//generate valuexlcyux999i = mnninc999i_exceud/mnninc999i_exccny 
	*nominal 
	generate double valuexlceux999i     = mnninc999i_nomusx/mnninc999i_nomeux 
	generate double valuexlcusx999i     = mnninc999i_nomusx/mnninc999i_nomusx 
	generate double valuexlcyux999i     = mnninc999i_nomusx/mnninc999i_nomyux 
	generate double valuexlceux999i_ppp = mnninc999i_nomusp/mnninc999i_nomeux 
	generate double valuexlcusx999i_ppp = mnninc999i_nomusp/mnninc999i_nomusx 
	generate double valuexlcyux999i_ppp = mnninc999i_nomusp/mnninc999i_nomyux 
	
	*generate q_xlceux999i     = 
	*generate q_xlcusx999i     = 
	*generate q_xlcyux999i     = 
	generate q_xlceux999i_ppp = q_xlceux999i
	generate q_xlcusx999i_ppp = q_xlcusx999i
	generate q_xlcyux999i_ppp = q_xlcyux999i
	
	generate s_xlceux999i     = "inplicitnninc"
	generate s_xlcusx999i     = "inplicitnninc"
	generate s_xlcyux999i     = "inplicitnninc" 
	generate s_xlceux999i_ppp = "inplicitnninc" 
	generate s_xlcusx999i_ppp = "inplicitnninc" 
	generate s_xlcyux999i_ppp = "inplicitnninc"
	
	// Price index 
	generate double valueinyixx999i     = mnninc999i_nomusx/mnninc999i_excusd 
	generate double valueinyixx999i_ppp = mnninc999i_nomusp/mnninc999i_pppusd
	
	*generate q_inyixx999i     = 
	generate q_inyixx999i_ppp = q_inyixx999i
	
	generate s_inyixx999i     = "inplicitnninc"
	generate s_inyixx999i_ppp = "inplicitnninc"
	*generate double valueinyixx999i    = mnninc999i_nomusp/mnninc999i_pppusd // former "_exc"
	
	*generate        valueinyusx999i = mnninc999i_nomusx/mnninc999i_excusd
	*generate        valueinyusp999i = mnninc999i_nomusp/mnninc999i_pppusd
	*generate        valueinyyux999i = mnninc999i_nomyux/mnninc999i_exccny
	*generate        valueinyyup999i = mnninc999i_nomyup/mnninc999i_pppcny
	
	keep region year value* q_* s_*
	
	greshape long value q_ s_, i(region year) j(widcode) string
	drop if missing(value)

	tempfile ppp
	save "`ppp'"
restore

// --------- 4.3 Define PPP and  MER USD values of regions ---------------------- //
// Note: Prior May 2025, the bydefault data of the regions was EUR PPP. Now the 
//       data is presented, as all the other countries, in LCU in Constant prices, 
//       wher the LCU is the USD.

* Drop Nominal Values
drop if inlist(widcode, "mnninc999i_nomeup", "mnninc999i_nomeux", "mnninc999i_nomusp", "mnninc999i_nomusx", "mnninc999i_nomyup", "mnninc999i_nomyux")


*Retain current value aggregations 
drop if (strpos(widcode,"_exc") | strpos(widcode, "_ppp")) 

replace  widcode =  substr(widcode,1,11) + "exc" + substr(widcode,15,2) if /// 
									strpos(widcode,"_curr") & strpos(widcode,"_xlc") & substr(widcode, 17,1)=="x"
replace  widcode =  substr(widcode,1,11) + "ppp" + substr(widcode,15,2) if /// 
									strpos(widcode,"_curr") & strpos(widcode,"_xlc") & substr(widcode, 17,1)=="p"

replace widcode= widcode+"d" 				if  substr(widcode,15,2)=="us"  
replace widcode= widcode+"r" 				if  substr(widcode,15,2)=="eu" 
replace widcode= substr(widcode,1,14)+"cny" if  substr(widcode,15,2)=="yu" 


* Generate PPP regions
generate currency = upper(substr(widcode, -3, 3)) if !strpos(widcode, "npopul")
generate type     = upper(substr(widcode, -6, 3)) if !strpos(widcode, "npopul")
replace type = "-PPP" if type == "PPP"

replace region = region + type if !missing(type) & type == "-PPP"


*We choose to retain the USD
drop if inlist(currency, "CNY", "EUR")
drop type

* Reformat variables names
replace widcode = substr(widcode, 1, 10)


* Call ppp data                        
append using "`ppp'" 

replace region = region + "-PPP" if strpos(widcode, "_ppp") 
replace widcode = substr(widcode,1,10)

* bring WO values to constant prices again
preserve
	keep if inlist(widcode,"inyixx999i")
	keep year region value
	rename value index
	tempfile reg_idx
	save 	`reg_idx'
restore

merge m:1 year region using "`reg_idx'", nogenerate 

replace value=value/index if !missing(index) & substr(widcode,1,1)=="m"
drop index

* Complete the (W) y (Y) for WO
preserve
	keep if inlist(widcode, "mnninc999i", "mgdpro999i")
	drop currency q_ s_
	
	greshape wide value, i(region year) j(widcode) string
	rename value* *
	
	tempfile nninc_gdpro
	save `nninc_gdpro'
restore

preserve
	keep if substr(widcode,1,1)=="m"
	merge m:1 region year using "`nninc_gdpro'", nogen
	
	gen double valuey = value/mgdpro999i
	gen           q_y = q_
	gen           s_y = s_
	gen double valuew = value/mnninc999i
	gen           q_w = q_
	gen           s_w = s_
	
	keep region year widcode valuey valuew q_y q_w s_y s_w
	greshape long value q_ s_, i(region year  widcode) j(onelet) string
	replace widcode= onelet + substr(widcode,2,9)
	drop onelet
	
	drop if inlist(widcode,"ygdpro999i", "wmnninc999i")
	gen new=1
	
	tempfile reg_yw
	save `reg_yw'
restore

append using "`reg_yw'"
duplicates tag region year widcode, gen (dup)
drop if dup==1 & new==1
duplicates tag region year widcode, gen (dup2)
asser dup2==0
drop dup* new

rename q_ data_quality
// --------- 4.3 Extend Populations to PPP regions ---------------------- //
expand 2 if strpos(widcode,"npopul"), gen(xpnd)
replace region=region+"-PPP" if xpnd==1
drop xpnd

// --------- 4.4 Call intlcu for regions  ----------------------------------- //
preserve
	use  "$work_data/nievaspiketty2025_70.dta", clear
	*merge 1:1 iso year widcode using "`dietrish'", nogen keep(match master) 
	*replace value = value_d if !missing(value_d)
	*drop value_d
	 rename q_ data_quality
	* Deep relevant observations
	keep if year>=1970
	keep if widcode=="intlcu999i" 
	keep if inlist(substr(iso, 1, 1), "X", "O") | inlist(iso,"QL", "QM","WO","QE")
	
	* Complete data for QF and QP (North america and Oceania)
	expand 2 if iso=="XB",gen(xpnd)
	replace iso="QF" if xpnd==1
	drop xpnd
	
	expand 2 if iso=="XB",gen(xpnd)
	replace iso="QP" if xpnd==1
	drop xpnd
	
	* Complete data for OK and OL (Other North america and other Oceania)
	expand 2 if iso=="OH",gen(xpnd)
	replace iso="OK" if xpnd==1
	drop xpnd
	
	expand 2 if iso=="OH",gen(xpnd)
	replace iso="OL" if xpnd==1
	drop xpnd
	

	
	
	rename iso region

	tempfile intlcu_70
	save 	`intlcu_70'
restore

append using "`intlcu_70'"
/*
preserve
	keep if widcode=="inyixx999i" & !strpos(region,"-PPP") & year==2022 // last year of Nievas piketty
	keep  region value
	rename value inyixx_23
	tempfile  indx_xlc
	save `indx_xlc'
restore
*/


// --------- 4.5 Format for appending  ----------------------------------- //
gen new=1
replace p="pall" if missing(p)
rename region iso
drop if missing(value)

* clean variables that were unavailable 1970-1980 ( they values should be 0 anyways)
gen flag= 1    if  (inlist(substr(widcode, 2, 5), "gweal", "hweal", "nweal", "pweal")  & year<1980) 

*** Wealth data
replace flag= 1	if (inlist(substr(widcode, 2, 5), "nwnfa", "nwhou", "nwbus", "nwagr", "nwboo") ///  "mnweal",
				| 	inlist(substr(widcode, 2, 5), "nwdka", "cwres", "cwtoq", "gwass", "pwnfa", "pwhou", "pwbus", "pwagr") ///  ,"mpweal"
				| 	inlist(substr(widcode, 2, 5), "pwodk", "pwfin", "pwfiw", "pweqi", "pwpen", "pwdeb", "iweal", "cwboo") ///  ,"mhweal"
				| 	inlist(substr(widcode, 2, 5), "cwnfa", "cwhou", "cwbus", "cwfin", "cwdeb", "cwdeq", "gwnfa", "gwhou") ///  ,"mgweal"
				| 	inlist(substr(widcode, 2, 5), "gwbus", "gwfin", "gwdeb"))  & year<1980 //
*** Institutional factor shares data
replace flag= 1 if (inlist(substr(widcode, 2, 5), "ptxgo", "gvato", "gvago", "ceugo", "gsrgo", "nsrgo", "cfcgo", "gvaco") | ///
				    inlist(substr(widcode, 2, 5), "ceuco", "gsrco", "nsrco", "cfcco", "gvahn", "ceuhn", "gmxhn", "nmxhn") | ///
				    inlist(substr(widcode, 2, 5), "ccmhn", "gsrhn", "nsrhn", "ccshn")) & year<1980 
		
*** Public finance data					
replace flag= 1 if (inlist(substr(widcode, 2, 5), "citgr", "defge", "ecoge", "edpge", "edsge", "edtge", "eduge", "envge") | ///
				    inlist(substr(widcode, 2, 5), "expgo", "gpsge", "heage", "houge", "inpgo", "intgr", "ntrgr", "ottgr") | ///
				    inlist(substr(widcode, 2, 5), "pitgr", "polge", "psugo", "pwtgr", "recge", "retgo", "revgo", "sacge") | ///
				    inlist(substr(widcode, 2, 5), "sakge", "salgr", "samgr", "sangr", "scogr", "sopge", "spige", "ssugo")) & year<1980 

drop if flag==1
drop flag

** Generate data quality
replace data_quality=0  if !missing(value) & missing(data_quality)
replace s_="reginhouse" if !missing(value) & missing(s_)

tempfile full_post_1970
save `full_post_1970'



// -------------------------------------------------------------------------- //
* 	7. Final Formating and export
// -------------------------------------------------------------------------- //
 
// --------- 7.1. Pile regions -------------------------------------------- //
use "$work_data/add-wealth-aggregates-output.dta", clear
append using  "`full_post_1970'"
*drop s_
duplicates tag iso year widcode p, gen(dup)
drop if new!=1 & dup==1
duplicates tag iso year widcode p, gen(dup2)
assert dup2==0
drop dup* new


// --------- 7.3.  Save ----------------------------------------------------- //
compress

sort iso year widcode p
label data "Generated by aggregate-macro-regions.do"
save "$work_data/aggregate-regions-output.dta", replace

// -------------------------------------------------------------------------- //
* 8. Create metadata
// -------------------------------------------------------------------------- //
/*
use "`full_post_1970'", clear
keep iso year widcode s_ 
rename s_ metadata

* Generate sixlet
gen sixlet=substr(widcode,1,6)
drop widcode

bysort iso sixlet : egen lastyear = max(year)
drop if lastyear==year & inlist(year,1970,1980)
drop lastyear

*Identify frontier years
gen      aux=0 
replace  aux=1 if year>=1970
sort iso sixlet year metadata

sort iso sixlet aux year
bysort iso sixlet aux (year): ///
gen spell = sum(metadata != metadata[_n-1])
bysort iso sixlet aux spell: egen firstyear = min(year)
bysort iso sixlet aux spell: egen lastyear = max(year)

collapse (first) metadata, by(iso sixlet firstyear lastyear)

bysort iso sixlet (firstyear lastyear): gen categ = sum(firstyear != firstyear[_n-1] | lastyear  != lastyear[_n-1])

*Split source and method
split metadata, parse(_) generate(treat)



*drop if substr(sixlet, 1, 3) == "xlc"
gduplicates drop
generate source=""
generate method=""


replace source = string(firstyear) + "-" + string(lastyear) + ":  [URL][URL_LINK]https://wid.world/document/wid-national-accounts-series-updated-and-extended-coverage-1800-2023-world-inequality-lab-technical-note-2025-02/[/URL_LINK][URL_TEXT] Nievas, G., Piketty, T.(2025) `WID National Accounts Series: Updated and Extended Coverage 1800-2023'[/URL_TEXT][/URL]" if treat1=="np2025"

replace method = string(firstyear) + "-" + string(lastyear) + ": This data is computed by aggregating the estimated values of countries in this region; See  [URL][URL_LINK]https://wid.world/document/distributional-national-accounts-dina-guidelines-2025-methods-and-concepts-used-in-the-world-inequality-database/[/URL_LINK][URL_TEXT] Chancel L., FLores, I., Moshirf, R, Nievas, G. , Pikkety, T. (2025) `Distributional National Accounts Guidelines'[/URL_TEXT][/URL]" if missing(treat1)

replace source = string(firstyear) + "-" + string(lastyear) + ": In-house calculation;" if missing(source)
replace method = string(firstyear) + "-" + string(lastyear) + ": Observed data;" if missing(method)

drop metadata  categ treat*

* Collase the metadata
foreach v in source method {
	preserve
		generate `v'_new = string(firstyear) + ": " + `v' + ";" ///
			if (firstyear == lastyear) & (`v'!="")
		replace `v'_new = string(firstyear) + "-" + string(lastyear) + ///
			": " + `v' + ";" if  (firstyear != lastyear)  & (`v'!="")
		drop firstyear lastyear 

		keep iso sixlet categ `v'_new 
		drop if `v'_new == ""
		duplicates drop

		greshape wide `v'_new, i(iso sixlet) j(categ)
		egen `v' = concat(`v'_new*), punct(" ")
		keep iso sixlet `v' 
		
		tempfile metadata_`v'
		save    `metadata_`v''
	restore
}

u "`metadata_method'", clear
merge 1:1 iso sixlet using "`metadata_source'", nogen 
order iso sixlet method source

gen new=1
append using "$work_data/add-wealth-aggregates-metadata.dta"
duplicates tag iso sixlet, gen(dup)
assert dup==0
drop dup

label data "Generated by aggregate-macro-regions.do"
save "$work_data/aggregate-regions-metadata.dta", replace
