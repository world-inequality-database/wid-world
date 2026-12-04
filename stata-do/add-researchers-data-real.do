// ---------------------------------------------------------------------------
// IMPORT ALL FILES
// ---------------------------------------------------------------------------

// Objective: This file adds new data provided by researchers to WID, 
// pre-cleaned in their respective folders.

// WARNING: There must a good reason for adding add directly in real rather
// than in nominal. Data imported directly in real terms will not be properly
// updated to last year's prices during the annual update unless it is handled
// correctly by calibrate-dina.do.
// (Regional data is the most common use case for the part of the code.)

// Latest modifications: A. Van Der Ree, 23 Oct 2025

//--------------------- INDEX ----------------------------------------------//
//       1. Import data
//       	  1.1 import individual country cases 
//       	  1.2 Import updated pre-tax series (2025 update)
//       	  1.3 Import updated post-tax series
//       	  1.4. Import 40 additional pre-tax countries 
//       	  1.5. Saving researchers data (tempfile)
//       2. Import meta data
//       	  2.1 Import individual country cases
//       	  2.2 Set up meta data variables
//       	  2.3 Import updated pre-tax series (2025 update)
//       	  2.4 Import updated post-tax series
//       	  2.5. Saving researchers meta data (tempfile)
//       3. Add data to WID 
// 		 4. Combine National Accounts and Distributional Meta datas

//----------------------------------------------------------------------------//

// -----------------------------------------------------------------------------
// ----------------------------- 1. Import data  -------------------------------
// -----------------------------------------------------------------------------

//======================= 1.1 import individual country cases ==================

// France inequality 2017 (GGP2017)
use "$wid_dir/Country-Updates/France/2024-ggp/france-ggp2017.dta", clear //Modif: 10 Oct 2024 by Manuel Esteban

// Germany and subregions
// Germany data was being imported twice, we prioritze import from add-researchers.do 
// because it has 2021 modifications.
*append using "$wid_dir/Country-Updates/Germany/2018/May/bartels2018.dta"
// drop if iso == "DE"

gen old=1

// Korea 2018 (Kim2018), only gdp and nni (rest is in current LCU)
/*
append using "$wid_dir/Country-Updates/Korea/2018_10/korea-kim2018-constant.dta"
preserve 
	keep if year<1950 & author == "kim2018"
	tempfile kr
	save `kr'
restore
drop if iso == "KR"
append using `kr'
*/
keep iso year p widcode value author data_quality old

assert !missing(iso, year, widcode)
isid iso year p widcode
//================= 1.2 Import updated pre-tax series (2025 update) ============

// Europe (East & West) Countries and Aggregates
// 		- ptinc series 2025 update
// 		- cainc series pulled from 2023 update
append using "$wid_dir/Country-Updates/Europe/2026_10/europe-ptinc-2026.dta"
append using "$wid_dir/Country-Updates/Europe/2026_10/europe-cainc-2026.dta"

drop if inlist(iso, "QX", "QY")

replace iso="QE-PPP" if iso=="QE"
replace iso="QM-PPP" if iso=="QM"

									//Below Modif: 18 Nov 2025 by A.Van Der Ree

// Latin America 						
drop if inlist(iso, "XL", "XL-MER")
append using "$wid_dir/Country-Updates/Latin_America/2026/latin-america-ptinc-2026.dta" 
append using "$wid_dir/Country-Updates/Latin_America/2026/latin-america-cainc-2026.dta" 

assert !missing(iso, year, widcode)
duplicates tag iso year p widcode, gen(dup)
drop if dup == 1 & old == 1
drop dup old
isid iso year p widcode

assert !missing(data_quality) if (strpos(widcode, "ptinc") | strpos(widcode, "cainc")) & p!="p0p100"


//================= 1.3 Import updated post-tax series =========================

// Post-tax series (Fisher-Post & Gethin 2023)	
										//Modif: 16 Dec 2025 by A.Van Der Ree 
	
append using "$wid_dir/Country-Updates/posttax/12_2025/post-tax-2025.dta" 

//================= 1.4 Import 40 additional pre-tax countries ===================

// 40 new additional countries accoding to the 2024 extension of the database
append using "$wid_dir/Country-Updates/Historical_series/2024_May/forty_additional_countries_ptinc_Feb2026.dta"
keep iso year p widcode value author data_quality 

assert !missing(iso, year, widcode, value)
isid iso year p widcode

assert data_quality!=. if strpos(widcode, "ptinc") 
assert data_quality!=. if strpos(widcode, "cainc")
	
// -----------------------------------------------------------------------------
// ------------------------- 2. Add data to WID --------------------------------
// -----------------------------------------------------------------------------

*append using "$work_data/calculate-per-capita-series-output.dta", generate(oldobs)
append using "$work_data/add-researchers-data-nominal-output.dta", generate(oldobs)

replace p = "pall" if p == "p0p100"

//------------------- Cleaning :
* Drop old duplicated wid data (same values)
gduplicates tag iso year p widcode, gen(duplicate)
drop if duplicate==1 & oldobs== 1
drop duplicate oldobs

isid iso year p widcode
//---------------------------

assert data_quality!=. if strpos(widcode, "ptinc") 
assert data_quality!=. if strpos(widcode, "cainc")
assert data_quality!=. if strpos(widcode, "fiinc") & p!="pall"

bysort iso year widcode: assert data_quality == data_quality[1] if strpos(widcode, "ptinc") 
drop author

compress
label data "Generated by add-researchers-data-real.do"
save "$work_data/add-researchers-data-real-output.dta", replace

// -----------------------------------------------------------------------------
// ------------------------- 2. Import Meta Data  ------------------------------
// -----------------------------------------------------------------------------

//================= 2.1 Import individual countries metadata ===================
// retrieving source and method columns 

merge 1:1 iso year p widcode using"$wid_dir/Country-Updates/France/2024-ggp/france-ggp2017.dta", keepusing(source method) update replace nogen

merge 1:1 iso year p widcode using"$wid_dir/Country-Updates/Germany/2018/May/bartels2018.dta", keepusing(source method) update replace nogen

*merge 1:1 iso year p widcode using `kr', keepusing(source method) update replace nogen

merge 1:1 iso year p widcode using "$wid_dir/Country-Updates/Historical_series/2024_May/forty_additional_countries_ptinc_Feb2026.dta", keepusing(source method) update replace nogen

//====================== 2.2 Set up metadata variables =========================

generate fivelet = substr(widcode, 2, 5)
keep iso fivelet method source 
order iso fivelet source method
drop if iso == "FR" & missing(source) & fivelet== "ptinc"
drop if iso == "FR" & fivelet=="pllin"
drop if missing(source) & inlist(iso, "DE", "FR") & fivelet=="fiinc"
drop if missing(source) & iso=="FR" & inlist(fivelet, "flinc", "pkkin")

duplicates drop
isid iso fivelet
// drop if missing(source) & missing(method)

//================= 2.3 Import updated pre-tax series (2026 update) ============
									
// Europe 
// 		- ptinc (updated 2025)
// 		- cainc & diinc (pulled from 2023 metadata)
merge 1:1 iso fivelet using "$wid_dir/Country-Updates/Europe/2026_10/europe-ptinc-cainc-2026-metadata.dta", update replace nogen

drop if iso == "FR" & method == "" & inlist(fivelet, "cainc", "ptinc", "pllin", "hweal")

// Latin America                   
merge 1:1 iso fivelet using "$wid_dir/Country-Updates/Latin_America/2026/latin-america-ptinc-cainc-2026-metadata.dta", force update replace nogen 

//================= 2.4 Import updated post-tax series =========================

// Post-tax series 
merge 1:1 iso fivelet using "$wid_dir/Country-Updates/posttax/12_2025/post-tax-2025-metadata.dta", force update replace nogen //Modif: 5 Jan 2026 by A. Van Der Ree
duplicates drop

//================= 2.5 Saving researchers meta data (tempfile) ================

isid iso fivelet


*Remove metadata that was already generated in the macro part:
drop if inlist(fivelet,"hwbol","hwbus","hwcud","hwdeb","hwequ","hwfie","hwfin") | ///
        inlist(fivelet,"hwfix","hwhou","hwnfa","hwpen","gdpro","nninc")


tempfile meta
save "`meta'"


// -----------------------------------------------------------------------------
// ------- 4. Add metadata ----------
// -----------------------------------------------------------------------------

use "$work_data/add-researchers-data-nominal-metadata.dta", clear

merge 1:1 iso fivelet using "`meta'", force nogenerate update replace 
replace method = "" if method == " "
isid iso fivelet

label data "Generated by add-researchers-data-real.do"
save "$work_data/add-researchers-data-real-metadata.dta", replace

