clear all 
/*
use "/Users/rowaidamoshrif/Downloads/merge-historical-aggregates (11).dta", clear

// keep if (substr(widcode, 1, 1) == "m" | substr(widcode, 1, 1) == "a" | substr(widcode, 1, 1) == "w")
keep if  inlist(substr(widcode, 1, 6), "npopul") ///
	   | inlist(substr(widcode, 2, 5), "nninc", "ndpro", "gdpro") ///
	   | inlist(substr(widcode, 2, 5), "nnfin", "finrx", "finpx", "comnx", "pinnx", "nwnxa", "nwgxa", "nwgxd") ///
	   | inlist(substr(widcode, 2, 5), "comhn", "fkpin", "confc", "comrx", "compx", "pinrx", "pinpx", "fdinx") ///
	   | inlist(substr(widcode, 2, 5), "fdirx", "fdipx", "ptfnx", "ptfrx", "ptfpx", "flcin", "flcir", "flcip") ///
	   | inlist(substr(widcode, 2, 5), "ncanx", "tbnnx", "comnx", "opinx", "scinx", "tbxrx", "tbmpx", "opirx") ///
	   | inlist(substr(widcode, 2, 5), "opipx", "scirx", "scipx", "fkarx", "fkapx", "fkanx") ///
	   | inlist(substr(widcode, 2, 5), "taxnx", "fsubx", "ftaxx") ///
	   | inlist(substr(widcode, 2, 5), "nyixx", "lceux", "lceup", "lcyux", "lcyup", "lcusx", "lcusp") ///
	   | inlist(substr(widcode, 2, 5), "expgo", "gpsge", "defge", "polge", "ecoge", "envge", "houge", "heage") ///
	   | inlist(substr(widcode, 2, 5), "recge", "eduge", "edpge", "edsge", "edtge", "sopge", "spige", "sacge") ///
	   | inlist(substr(widcode, 2, 5), "sakge", "revgo", "pitgr", "citgr", "scogr", "pwtgr", "intgr", "ottgr") ///
	   | inlist(substr(widcode, 2, 5), "ntrgr", "psugo", "retgo") 
	   
	   *| inlist(substr(widcode, 2, 5), "", "", "", "", "", "", "", "")
	   

replace p = "p0p100"
replace value = round(value, 0.1)    if inlist(substr(widcode, 1, 1), "a", "t")
replace value = round(value, 1)      if inlist(substr(widcode, 1, 1), "m", "n")
replace value = round(value, 0.0001) if inlist(substr(widcode, 1, 1), "s")
drop if strpos(iso, "XX")
drop if missing(year)
keep iso year p widcode value 

rename iso Alpha2
rename p   perc
order Alpha2 year perc widcode
export delim "$output_dir/$time/wid-data-$time-core-macro.csv", delimiter(";") replace
*/
//------------------------------------------------------------------------------
// Macro update Data
//------------------------------------------------------------------------------


clear all 
**
use "$work_data/calculate-per-capita-series-output.dta", clear
*use "/Users/rowaidamoshrif/Downloads/merge-historical-aggregates (22).dta", clear
keep if (substr(widcode, 1, 1) == "m" | substr(widcode, 1, 1) == "w" | substr(widcode, 1, 1) == "y")
generate fivelet = substr(widcode, 2, 5)
levelsof fivelet, local(fivelet)
**
use "$work_data/calculate-per-capita-series-output.dta", clear
*use "/Users/rowaidamoshrif/Downloads/merge-historical-aggregates (22).dta", clear
replace p = "p0p100" if p=="pall"

// ------- Export only iso codes that are in the WID-Admin tool ----------------
// Nov 2026: iso codes in backend cleaned with software engineer Antonis

preserve
// load 216 countries + 5 former countries + 61 sub-regions in countries 
		use "$work_data/import-db-entries-country-codes-output.dta", clear
// load 22 MER regions + 22 PPP regions
		append using "$work_data/import-region-currency-codes-output.dta"
		keep iso
		tempfile official_isos
		save `official_isos'
restore
merge m:1 iso using `official_isos', keep(match) nogen
//------------------------------------------------------------------------------


generate fivelet = substr(widcode, 2, 5)
generate tokeep = 0

drop if p!="p0p100"

foreach l in `fivelet' {
	replace tokeep = 1 if fivelet == "`l'"
}
replace tokeep = 1 if inlist(substr(widcode, 1, 6), "npopul")
replace tokeep = 1 if inlist(substr(widcode, 2, 5), "nyixx", "ntlcu", "lceux", "lceup", "lcyux", "lcyup", "lcusx", "lcusp")
replace tokeep = 1 if inlist(substr(widcode, 2, 5), "rerus", "rereu", "reryu")
replace tokeep = 0 if inlist(substr(widcode, 1, 1), "s", "t", "o")
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "fdimp", "fdion", "fdiop", "fdior",           "fkfiw", "nwoff")
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "ptfor",           "ptfhr", "ptfon", "ptfop", "ptfop", "comco")
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "comgo", "comnf", "comfc")
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "gninc", "wealg", "wealh", "weali", "wealn") // Obsolet variables
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "gwass", "cwtoq", "icwto")  // new variables unincluded variables
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "cwequ", "gwequ", "hwequ", "iwequ", "pwequ")


replace tokeep = 0 if inlist(substr(widcode, 2, 5), "ceufc", "ceuho", "ceunf", "ceunp","wealp","cwcub","gwcub") 
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "cwnat","iwnat","nwnat", "gwnat")
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "gvbco", "gvbfc", "gvbgo", "gvbhn", "gvbho", "gvbnf", "gvbnp")
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "lscgv","lscnv","lsgdp","lsgni","lsndp","lsnni")
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "sbpco","sbpfc","sbpgo","sbphn","sbpho","sbpnf","sbpnp")
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "tapco","tapfc","tapgo","taphn","tapho","tapnf","tapnp")
replace tokeep = 0 if inlist(substr(widcode, 2, 5), "tspco","tspfc","tspgo","tsphn","tspho","tspnf","tspnp")
replace tokeep = 0 if inlist(substr(widcode, 2, 3), "csc","csg","csn")

replace tokeep = 0 if inlist(substr(widcode, 2, 5), "sangr", "salgr", "samgr")

replace tokeep = 1 if widcode=="icwtoq999i"
replace tokeep = 0 if inlist(widcode, "wlabsh999i","wcapsh999i")

*replace tokeep = 0 if inlist(substr(fivelet, 1, 2), "gw")

/*
levelsof fivelet if inlist(substr(widcode, 1, 1), "s", "t", "o"), local(fivelet_2)
foreach l in `fivelet_2' {
	replace tokeep = 0 if fivelet == "`l'" 
}
*/

keep if tokeep == 1
drop if inlist(widcode, "aTH999992i", "aTH999999i", "mTH999i", "wicwtoq999i", "micwtoq999i") 


replace value = round(value, 0.1)    if inlist(substr(widcode, 1, 1), "a", "t")
replace value = round(value, 1)      if inlist(substr(widcode, 1, 1), "m", "n")
replace value = round(value, 0.0001) if inlist(substr(widcode, 1, 1), "s","y","w")

drop if strpos(iso, "XX")
drop if inlist(iso, "KV","EH")
drop if missing(year)

replace data_quality = round(data_quality, 1)     

keep iso year p widcode value data_quality
order iso year p widcode value data_quality


* Drop the distrubutional fivelets, it will be exported in the distribution part
drop if inlist(substr(widcode,2,5),"hweal","ptinc","fiinc","cainc")

// Prepare to export
//------------- wealth only available until 2023
*gen flag= 1	if  ( inlist(substr(widcode, 2, 5), "nwnfa","nwhou","nwbus","nwagr","nwboo") ///  "mnweal",
				| inlist(substr(widcode, 2, 5), "nwdka","cwres","cwtoq","gwass","pwnfa","pwhou","pwbus","pwagr") ///  ,"mpweal"
				| inlist(substr(widcode, 2, 5), "pwodk","pwfin","pwfiw","pweqi","pwpen","pwdeb","iweal","cwboo") ///  ,"mhweal"
				| inlist(substr(widcode, 2, 5), "cwnfa","cwhou","cwbus","cwfin","cwdeb","cwdeq","gwnfa","gwhou") ///  ,"mgweal"
				| inlist(substr(widcode, 2, 5), "gwbus","gwfin","gwdeb"))  & year==2024
				
*drop if  flag==1 & value==0
*drop if year=2024 & strpos(widcode,"nwnxa")
*drop flag

*gen regions=0

tempfile core_macro
save `core_macro'
*save "$work_data/core-macro-output-final.dta", replace 

//---------------- Temporary -----------------------
/*
drop regions
gen region = 1 if (inlist(substr(iso, 1, 1), "X", "O") & !inlist(iso,"OM","XI")) | inlist(substr(iso, 1, 2), "QL","QM","WO","QE","QP","QF")
keep if region==1
drop region
gen      type = substr(iso,4,3)  
replace  type = "MER"            if missing(type)
replace   iso = substr(iso,1,2)	  

reshape wide value, i(iso year widcode p) j(type) string

replace valuePPP=valueMER if inlist(substr(widcode,1,1),"x","i") & missing(valuePPP)
replace valueMER=valuePPP if inlist(substr(widcode,1,1),"x") & missing(valueMER)
gen valueA = valuePPP

reshape long value, i(iso year p widcode) j(type) string
replace iso = iso + "-" + type if inlist(type,"MER","PPP")
drop type

gen regions=1

tempfile regions
save `regions'
*/
/*
rename iso Alpha2
rename p   perc
order Alpha2 year perc widcode

preserve
	keep if inlist(substr(Alpha2,1,2),"QF","QP")
	*export delim "$output_dir/$time/wid-data-$time-macro-var-$year-QFQP.csv", delimiter(";") replace
restore

foreach onelet in w  { //a i m n  w y x { //   p
	preserve
		keep if substr(widcode,1,1)=="`onelet'"
		di "Exporting `onelet'..."
		*export delim "$output_dir/$time/wid-data-$time-macro-var-$year_`onelet'_regions.csv", delimiter(";") replace
	restore
}
*/
//--------------------------------------------------
/*
use "`core_macro'", clear
*append using "`regions'"

duplicates tag iso year widcode p, gen(dup)
drop if dup==1 & regions!=1
duplicates tag iso year widcode p, gen(dup2)
assert dup2==0
drop dup*


rename iso Alpha2
rename p   perc
order Alpha2 year perc widcode


preserve
	*drop if Alpha2=="RU"
	*keep if year==2024
	gen flag=0
	replace flag= 1 if  inlist(substr(widcode, 2, 5), "ptxgo", "gvato", "gvago", "ceugo", "gsrgo", "nsrgo", "cfcgo", "gvaco") | ///
				    inlist(substr(widcode, 2, 5), "ceuco", "gsrco", "nsrco", "cfcco", "gvahn", "ceuhn", "gmxhn", "nmxhn") | ///
				    inlist(substr(widcode, 2, 5), "ccmhn", "gsrhn", "nsrhn", "ccshn","confc")
	replace flag= 1 if  inlist(substr(widcode, 1, 6), "ylsgdp", "ylsndp", "ycsgdp", "ycsndp", "wlsgni", "wlsnni", "wcsgni") | ///
						inlist(substr(widcode, 1, 6),"wcsnni", "ylscgv", "ylscnv", "ycscgv","ycscnv")
	keep if flag==1 
	drop flag regions
	
	gen region = 1 if (inlist(substr(Alpha2, 1, 1), "X", "O") & !inlist(Alpha2,"OM","XI")) | inlist(substr(Alpha2, 1, 2), "QL","QM","WO","QE","QP","QF")
	drop if region == 1  & substr(Alpha2,3,1)!="-"
	drop region
	*export delim "$output_dir/$time/wid-data-$time-macro-var-$year-dietrischetal25.csv", delimiter(";") replace
restore

preserve
	keep if p=="p0p100" | p=="pall"
	gen flag=0
	replace flag= 1 if  inlist(substr(widcode, 2, 5), "ptxgo", "gvato", "gvago", "ceugo", "gsrgo", "nsrgo", "cfcgo", "gvaco") | ///
						inlist(substr(widcode, 2, 5), "ceuco", "gsrco", "nsrco", "cfcco", "gvahn", "ceuhn", "gmxhn", "nmxhn") | ///
						inlist(substr(widcode, 2, 5), "ccmhn", "gsrhn", "nsrhn", "ccshn","confc")
	replace flag= 1 if  inlist(substr(widcode, 1, 6), "ylsgdp", "ylsndp", "ycsgdp", "ycsndp", "wlsgni", "wlsnni", "wcsgni") | ///
						inlist(substr(widcode, 1, 6), "wcsnni", "ylscgv", "ylscnv", "ycscgv","ycscnv")
						
	replace flag= 1	if 	( inlist(substr(widcode, 2, 5),widcode, "cwagr", "cwbol", "cwboo", "cwbus", "cwcud", "cwdeb", "cwdeq", "cwdwe") ///
						| inlist(substr(widcode, 2, 5),widcode, "cwequ", "cwfie", "cwfin", "cwfiw", "cwhou", "cwlan", "cwnat", "cwnfa") ///
						| inlist(substr(widcode, 2, 5),widcode, "cwoff", "cwpen", "cwres", "gwagr", "gwass", "gwbol", "gwbus", "gwcud"))
	replace flag= 1	if  ( inlist(substr(widcode, 2, 5),widcode, "gwdec", "gwdwe", "gweal", "gweqi", "gwequ", "gwfie", "gwfin", "gwfiw") ///
						| inlist(substr(widcode, 2, 5),widcode, "gwlan", "gwnat", "gwnfa", "gwodk", "gwoff", "gwpen", "hwagr", "hwbol") ///
						| inlist(substr(widcode, 2, 5),widcode, "hwcud", "hwdeb", "hwdwe", "hweal", "hweqi", "hwequ", "hwfie", "hwfin"))
	replace flag= 1	if  ( inlist(substr(widcode, 2, 5),widcode, "hwhou", "hwlan", "hwnat", "hwnfa", "hwodk", "hwoff", "hwpen",  "iwagr") ///
						| inlist(substr(widcode, 2, 5),widcode, "iwbol", "iwbus", "iwcud", "iwdeb", "iwdwe", "iweal", "iweqi", "iwequ") ///
						| inlist(substr(widcode, 2, 5),widcode, "iwfin", "iwfiw", "iwhou", "iwlan", "iwnat", "iwnfa", "iwodk", "iwoff"))
	replace flag= 1	if  ( inlist(substr(widcode, 2, 5),widcode, "nwagr", "nwboo", "nwbus", "nwdka", "nwdwe", "nweal", "nwgxa", "nwgxd") ///
						| inlist(substr(widcode, 2, 5),widcode, "nwlan", "nwnat", "nwnfa", "nwnxa", "nwodk", "nwoff", "pwagr", "pwbol") ///
						| inlist(substr(widcode, 2, 5),widcode, "pwcud", "pwdeb", "pwdwe", "pweal", "pweqi", "pwequ", "pwfie", "pwfin"))
	replace flag= 1	if  ( inlist(substr(widcode, 2, 5),widcode, "pwhou", "pwlan", "pwnat", "pwnfa", "pwodk", "pwoff", "pwpen") ///
						| inlist(substr(widcode, 2, 5),widcode, "cweqi", "cwodk", "gwdeb", "gwhou", "hwbus", "hwfiw", "iwfie", "iwpen") ///
						| inlist(substr(widcode, 2, 5),widcode, "nwhou", "pwbus", "pwfiw"))
	replace flag=1 if strpos(widcode,"icwtoq")
	keep if flag==1 
	drop flag regions
	
	gen region = 1 if (inlist(substr(Alpha2, 1, 1), "X", "O") & !inlist(Alpha2,"OM","XI")) | inlist(substr(Alpha2, 1, 2), "QL","QM","WO","QE","QP","QF")
	drop if region == 1  & substr(Alpha2,3,1)!="-"
	drop region
	*export delim "$output_dir/$time/wid-data-$time-macro-var-$year-wealth_diertchetal25.csv", delimiter(";") replace
restore


preserve
	keep if Alpha2=="ZW"
	keep if substr(widcode,1,3)=="xlc"
	drop regions
	*export delim "$output_dir/$time/wid-data-$time-macro-var-$year-ZWconvFact.csv", delimiter(";") replace
restore

preserve
	drop if Alpha2=="RU"
	*keep if year==2024
	drop regions
	*export delim "$output_dir/$time/wid-data-$time-macro-var-$year.csv", delimiter(";") replace
restore

preserve
	keep if year<2024
	keep if region==1
	drop regions
	keep if substr(widcode,1,1)=="w"
	*export delim "$output_dir/$time/wid-data-$time-macro-var-$year-reg_w.csv", delimiter(";") replace
restore

preserve
	*keep if strpos(Alpha2,"-PPP")
	keep if region==1
	drop regions
	*drop if strpos(Alpha2,"-MER") & !inlist(widcode,"xlceup999i","xlceux999i","xlcusp999i","xlcusx999i","xlcyup999i","xlcyux999i") 
	*export delim "$output_dir/$time/wid-data-$time-macro-var-$year-reg.csv", delimiter(";") replace
restore

foreach onelet in a i m n  w y x { //   p
	preserve
		keep if substr(widcode,1,1)=="`onelet'"
*		export delim "$output_dir/$time/wid-data-$time-macro-var-$year_var_`onelet'.csv", delimiter(";") replace
	restore
	
}

*/

preserve
	rename iso Alpha2
	rename p   perc
	order Alpha2 year perc widcode value data_quality
	export delim "$output_dir/$time/wid-data-$time-macro-var-2026.csv", delimiter(";") replace
restore



//------------------------------------------------------------------------------
//  ----------------- Export Metdata for Macro update --------------------------
//------------------------------------------------------------------------------

u "`core_macro'", clear
generate fivelet = substr(widcode, 2, 5)

//------------------------------------------------------------------------------
// ------------------- 1. Generate average quality score -----------------------
//------------------------------------------------------------------------------

// ------- 1.1 Drop obs that will create inconsistencies in the fivelet data quality 
drop if data_quality==.

* Drop the distrubutional fivelets, it will be exported in the distribution part
drop if inlist(fivelet,"hweal","ptinc","fiinc","cainc")

// population is the only exception where dq varies in the fivelet because the 
// different age groups have different sources and hence different dq. 
// we keep the general population 999i dq for the average quality generation. 
drop if fivelet == "popul" & widcode!="npopul999i"

keep iso year fivelet data_quality
duplicates drop

// --------1.2. ensure consistency in data quality
bysort iso year fivelet: assert data_quality == data_quality[1]

// ---------1.3. 	construct weighted average data quality  
display $pastyear //currently its 2025 
drop if year == $pastyear // latest year is almost always extrapolated 
gen d = ($pastyear - 1) - year // distance "how many years back" // "2" until pretax update 2026 is complete

// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -
// [USER PARAMETERS] established by Central Team based on I. Flores graphs (03.2026)
local c 20 
local k  5 
gen w = 1/(1 + exp((d - `c')/`k')) // weight
gen wquality = w * data_quality
bysort iso fivelet: egen double sumw = total(w) 
bysort iso fivelet: egen double sumwquality = total(wquality)
gen double avg_quality = round(sumwquality / sumw, 0.1) // adapt rounding to preference
// - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

// ------- 1.4. ensure consistency in average quality score 
bysort iso fivelet: assert avg_quality == avg_quality[1]
keep iso fivelet avg_quality
duplicates drop
isid iso fivelet

//------------------------------------------------------------------------------
// -------------- 2. Bring the rest of the metadata (source, method) -----------
//------------------------------------------------------------------------------

merge m:1 iso fivelet using "$work_data/generate-macro-metadata.dta" , keep(match) nogen

* Drop the distrubutional fivelets, it will be exported in the distribution part
drop if inlist(fivelet,"hweal","ptinc","fiinc","cainc")
drop if iso=="EH"

//------------------------------------------------------------------------------
// -------------------- 3. Save final metadata & csv export --------------------
//------------------------------------------------------------------------------

drop if inlist(fivelet, "sangr", "salgr", "samgr")
duplicates drop
isid iso fivelet 

label data "Generated by export-core-macro-var.do"
*save "$work_data/core_macro-metadata-final.dta", replace 

// -------------- 3.1 prepare for csv export

rename iso alpha2
generate twolet = substr(fivelet, 1, 2)
generate threelet = substr(fivelet, 3, 3)

keep alpha2 twolet threelet method source avg_quality
duplicates drop

duplicates tag alpha2 twolet threelet, gen(dup)
assert dup==0
drop dup

order alpha2 twolet threelet method source avg_quality // NB! score has to be last variable for wid.admin
sort alpha2 twolet threelet

export delim "$output_dir/$time/metadata/var-notes-$time-macro-var-2026.csv", delimiter(";") replace

/*
