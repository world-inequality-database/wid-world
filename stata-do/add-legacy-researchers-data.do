
// =============================================================================
// 								IMPORT ALL FILES
// =============================================================================

// Objective: This file adds all new data provided by researchers to WID, 
// pre-cleaned in their respective folders.

//--------------------- INDEX ------------------------------------------------//
//       1. Import series that are not regularly updated
//            1.1. Import fiinc series
//            1.2. Import other series
//            1.3. Import series that include wealth aggregates
//            1.4. Dropping wealth aggregates 
//       2. Import updated ptinc series
//       	  2.1. Save researchers data (tempfile)
//       3. Import meta data
//       	  3.1. Dropping wealth aggregates
// 		 4. Final cleaning & pulling old data
// 		 	  4.1 Add data to WID
// 		 	  4.2 Add meta data to WID

//----------------------------------------------------------------------------//

// -----------------------------------------------------------------------------
// ----------- 1. Import series that are not regularly updated  ----------------
// -----------------------------------------------------------------------------

// ===================== 1.1. Import fiinc series ==============================

// Poland 2017 (Novokmet2017) - fiinc series
use using "$wid_dir/Country-Updates/Poland/2021_July/poland_fiinc_novokmet2017.dta", clear

// Germany 2017 (Bartles2017 & update 2021) - fiinc series
append using "$wid_dir/Country-Updates/Germany/2021_August/germany-fiinc-Aug2021.dta"

// Czech Republic 2018 (Novokmet2018) - fiinc series
append using "$wid_dir/Country-Updates/Czech_Republic/2018/March/czech-novokmet2018.dta"

// Bulgaria 2018 (Novokmet2018) - fiinc series
append using "$wid_dir/Country-Updates/Bulgaria/2018/March/bulgaria-novokmet2018.dta"

// Slovenia and Croatia 2018 (Novokmet 2018) - fiinc series
append using "$wid_dir/Country-Updates/Croatia/2018/April/croatia_slovenia-novokmet2018.dta"

// Belgium 2019 (Decoster2019) - fiinc series
append using "$wid_dir/Country-Updates/Belgium/2019_02/belgium-decoster2019.dta" 

// Norway - fiinc series
append using "$wid_dir/Country-Updates/Norway/2021_August/Norway_fiscal2021.dta"
replace data_quality=5 if iso=="NO" & inrange(year, 2012, 2019) & strpos(widcode, "fiinc992j") // following original Norway paper 

// Greece 2019 (chrissis2019&Kout2021) - fiinc series
append using "$wid_dir/Country-Updates/Greece/2021_August/greece-fiinc-2021.dta"
// 8 observations have missing value & year for Greece (2019 observations)
drop if missing(value) & iso == "GR"

// Brazil 2017 (Morgan2017) - fiinc series
append using "$wid_dir/Country-Updates/Brazil/2018_January/BR_fiinc_Jan2018.dta"

// Chile 2018 (Flores2018) - fiinc series
append using "$wid_dir/Country-Updates/Chile/2018_October/chile-flores2018.dta"

// French Colonies [Cameroon, Algeria, Tunisia, Vietnam] (ACP2020) - fiinc series
append using "$wid_dir/Country-Updates/French_Colonies/french_colonies.dta"

// US States (frank2021 & update 2021) - fiinc series
append using "$wid_dir/Country-Updates/US_states/2021_April/us-states-Apr2021.dta"

// Ivory Coast 2017 (Czajka2017 + update 2020) - fiinc series 
append using "$wid_dir/Country-Updates/Ivory_Coast/2022/ivory_coast_2022.dta"
// ptinc series from this file is redundant as it has been more recently updated in Section 2 (Africa file)
drop if iso == "CI" & author == "czajka2017+update" & strpos(widcode, "ptinc")

// Netherlands 2019 (Salverda2019) - fiinc series
append using "$wid_dir/Country-Updates/Netherlands/2019_05/netherlands-salverda2019.dta"

// UK 2021 (alvaredo2017&AST2021) -  fiinc series 
append using "$wid_dir/Country-Updates/UK/2021_August/UK-fiinc-Aug2021.dta"

assert !missing(iso, year, widcode)
isid iso year p widcode

// ========================= 1.2. Import other series  =========================
// Notes: 
// 		"macro series" = do not vary by percentile (eg. nninc, inyixx)
// 		"distributional series" = vary by percentile (eg. fiinc, hweal)

// Netherlands 2022 (Tousaint 2022) - macro series (inyixx, nninc, taxma)
append using "$wid_dir/Country-Updates/Netherlands/2022_11/netherlands-tousaint2022.dta"
replace p = "p0p100" if missing(p) & iso=="NL" & widcode=="inyixx999i"

// UK 2017 (Alvaredo2017) -  distributional series (only ahweal, shweal)
append using "$wid_dir/Country-Updates/UK/2017/June/uk-wealth-alvaredo2017.dta"

// Hungary 2017 (Mosberger2017) 
// 				- macro series (gdpro, popul, taxad, cpixx)
// 				- & distributional series (fiinc)
append using "$wid_dir/Country-Updates/Hungary/2017/September/hungary-mosberger2017.dta"

// France 2018 (Goupille2018) - Gender series
append using "$wid_dir/Country-Updates/France/2018/January/france-goupille2018-gender.dta"

// India 2018 (Bharti2018) -  distributional series (ahweal, bhweal, shweal, thweal)
*append using "$wid_dir/Country-Updates/India/2018/November/india-bharti2018.dta"
drop if widcode=="bhweal992j" & iso=="IN" // reconstructed in calc-pareto-ceof

assert !missing(iso, year, widcode)
isid iso year p widcode, missok 

//================ 1.3. Import series that include wealth aggregates ===========

// -----------------------------------------------------------------------------
// Note - 23 Oct 2025: 
// 		to lighten the file, we are dropping macro wealth aggregates from the 
// 		files below. Any previous files added do not contain macro wealth aggs. 
// 		We are dropping them because they are redudant here, since we import  
// 		wealth aggregates later in add-wealth-aggregates.do.
// ----------------------------------------------------------------------------

// Wealth Aggregates (Bauluz & Brassac 2020 + update 2021 for all countries) 
// 					- wealth aggregates 
// 					- macro series (inyixx & others, only for ES and SE)
//append using "$wid_dir/Country-Updates/Wealth/2021_July/macro-wealth-Jul2021.dta"

// Russia 2017 (NPZ2017) - macro series +  distributional series 
append using "$wid_dir/Country-Updates/Russia/2017/August/russia-npz2017.dta"
drop if iso=="RU" & substr(widcode, 1,1)=="b" // b variables are generated at the end of main.do

// South Africa 2020 (ccg2020) - macro series + distributional series 
append using "$wid_dir/Country-Updates/South_Africa/2020/April/south-africa-wealth-Apr2020.dta"

// India 2019 - macro series (many inc. wwealn) (Kumar2019) 
append using "$wid_dir/Country-Updates/India/2019_April/india-kumar2019.dta"
drop if iso == "IN" & author == "kumar2019" & inlist(widcode, "npopul999i") & year>1947

// Korea 2018 (Kim2018) - macro series + distributional series (gdp & nni cstt LCU imported in add-researchers-real.do) 
append using "$wid_dir/Country-Updates/Korea/2018_10/korea-kim2018-current.dta"
// dropping fiinc as there are newer versions of this data for KR added in Section (1.1) 
drop if iso == "KR" & inlist(widcode, "afiinc992i", "sfiinc992i", "tfiinc992i") & author == "kim2018"

// --------------------- Modified 22 Oct 2026: -----------------------------

// Australia, New Zealand, Canada - legacy macro series +  distributional series 
*append using "$wid_dir/Country-Updates/North_America/2025_10/aucanz-other-macro-dist-2025.dta"
append using "$wid_dir/Country-Updates/North_America/2026_10/naoc-legacy-distributions-2026.dta"
append using "$wid_dir/Country-Updates/North_America/2026_10/naoc-legacy-aggregates-2026.dta"

// Asia (China, Hong Kong, Indonesia, Malaysia, Singapore, Thailand, Taiwan) 
// 	-  legacy macro series + distributional series
append using "$wid_dir/Country-Updates/Asia/2026/asia-legacy-distributions-2026.dta" 
append using "$wid_dir/Country-Updates/Asia/2026/asia-legacy-aggregates-2026.dta" 


//======================= 1.4. Dropping wealth aggregates ======================

gen is_wealth_agg = regexm(lower(widcode), "^(m[cghinp]w[a-z]{3}(999)i)$") ///
    | regexm(lower(widcode), "^wweal[cgnph](999)i$")
drop if is_wealth_agg
drop if widcode == "wincta992i"
drop is_wealth_agg

assert !missing(iso, year, widcode)
isid iso year p widcode, missok 

// -----------------------------------------------------------------------------
// --------------------- 2.1. Import non-updated ptinc series  -----------------
// -----------------------------------------------------------------------------

// ----------------------- Below not updated in Autumn 2025: -------------------
											  
// Hong Kong 2021 (PY2021) - ptinc series
append using "$wid_dir/Country-Updates/Hong Kong/HongKong_ptinc_2021_Feb2026.dta"

// Georgia 2021 (Neef & BMN 2021) - ptinc series
append using "$wid_dir/Country-Updates/Georgia/2021_08/dina_georgia_8sep2021_Feb2026.dta"

// ------------------ Below modified 07 Oct 2025 by Manuel Esteban:: -----------
								 
// Russia (Neef 2022) -  ptinc series - 
append using "$wid_dir/Country-Updates/Russia/2024/Russia2024_Feb2026.dta"								
// Other Russia and central Asia countries 1980-1990 
// (extension of RU series following Neef 2022) -  ptinc series - 
append using "$wid_dir/Country-Updates/OtherRussia_CentralAsia/2025/otherrussia-ptinct-8090-2025_Feb2026.dta"

// -----------------------------------------------------------------------------
// --------------- 2.2. Import updated macro data (onluy NAOC)  ----------------
// -----------------------------------------------------------------------------
// NOTE: in Macro Update 2027, we should stop importing this file below 
// 		- macro aggregates (nninc, inyixx) for stability of macro section 
append using "$wid_dir/Country-Updates/North_America/2026_10/naoc-macro-aggregates-2026.dta"

drop if missing(value)
isid iso year p widcode

tempfile legacy_researchers
save `legacy_researchers'

// -----------------------------------------------------------------------------
// ---------------------- 3. Calling old data from WTID ------------------------
// -----------------------------------------------------------------------------

use "$work_data/calculate-average-over-output.dta", clear
*drop if inlist(iso, "NZ", "AU", "CA", "ID", "SG", "TW")
drop if iso == "NL" & inlist(widcode, "inyixx999i", "mnninc999i")
drop if missing(value)

// New from Oct 2025: dropping wealth aggregates from old file 
gen is_wealth_agg = regexm(lower(widcode), "^(m[cghinp]w[a-z]{3}(999)i)$") ///
    | regexm(lower(widcode), "^wweal[cgnph](999)i$")
drop if is_wealth_agg
drop if inlist(widcode, "wincta992i", "wincta992t")
drop is_wealth_agg 

generate oldobs = 1

append using "`legacy_researchers'"
replace currency = "EUR" if iso == "NL" & inlist(widcode, "inyixx999i", "mnninc999i")

replace p = "pall" if p == "p0p100"
replace oldobs = 0 if missing(oldobs)

// Extend available data_quality for the missing values
bysort iso year widcode p : egen mode_dq = mode(data_quality)
*bysort iso year widcode p : egen  mode_s = mode(s_)
replace data_quality = mode_dq if mi(data_quality) & p=="pall" & strpos(widcode,"fiinc")
drop mode_dq

// Drop old rows available in new data
sort iso year p widcode oldobs
gduplicates tag iso year p widcode, gen(dup)
drop if dup & oldobs
drop dup

// US 2017: drop specific widcodes
drop if (inlist(widcode, "ahweal992j", "shweal992j", "afainc992j", "sfainc992j", "aptinc992j") ///
	   | inlist(widcode, "sptinc992j", "adiinc992j", "sdiinc992j", "npopul992i", "mhweal992j") ///
	   | inlist(widcode, "mfainc992j", "mptinc992j", "mdiinc992j", "mnninc999i") /// 	
	   | inlist(widcode, "mgdpro999i", "mnnfin999i", "mconfc999i")) ///
	   & (iso=="US") & (oldobs==1)
	   
// France 2017: drop specific widcodes
drop if (inlist(widcode, "ahwbol992j", "ahwbus992j", "ahwcud992j", "ahwdeb992j", "ahweal992j") ///
	   | inlist(widcode, "ahwequ992j", "ahwfie992j", "ahwfin992j", "ahwfix992j", "ahwhou992j") ///
	   | inlist(widcode, "ahwnfa992j", "ahwpen992j", "bhweal992j", "ohweal992j", "shweal992j", "thweal992j") ///
	   | (substr(widcode, 2, 2) == "fi") & substr(widcode, 1, 1) != "m") ///
	   & (iso == "FR") & (oldobs == 1)
	   
// Korea 2018: drop all old variables present in updates
drop if iso == "KR" & oldobs == 1 ///
	& (inlist(widcode, "aficap992i", "afidiv992i", "afiinc992i", "afiinc999i", "afiint992i") ///
	 | inlist(widcode, "afilin992i", "ahweal992i", "bfiinc992i", "inyixx999i", "mcwboo999i", "mcwdeb999i", "mcwdeq999i", "mcwfin999i") ///
	 | inlist(widcode, "mcwnfa999i", "mcwres999i", "mcwtoq999i", "mfiinc999i", "mhweal999i", "mnwboo999i", "mnweal999i", "npopul992i") ///
	 | inlist(widcode, "npopul999i", "sfiinc992i", "shweal992i", "tfiinc992i", "thweal992i"))

// Drop old Malaysian top shares (fiinc992i)
drop if iso == "MY" & strpos(widcode, "fiinc992i")> 0

// b variables are re-generated at the end of main.do
drop if substr(widcode, 1,1)=="b" 

gduplicates tag iso year p widcode, gen(duplicate)
assert duplicate == 0

// -----------------------------------------------------------------------------
// --------------- 4. Correcting aggregate wealth widcodes ---------------------
// -----------------------------------------------------------------------------

local old_codes nwhom nwodm nwnfm nwbum nwdem nwfim
local new_codes nwhou nwodk nwnfa nwbus nwdeb nwfin
generate changed = 0
forvalues i = 1/6 {
	local old: word `i' of `old_codes'
	local new: word `i' of `new_codes'
	
	replace changed = 1 if substr(widcode, 2, 5) == "`old'"
	replace widcode = substr(widcode, 1, 1) + "`new'" + substr(widcode, 7, 4) if substr(widcode, 2, 5) == "`old'"
}
gsort iso year p widcode -changed
duplicates tag iso year p widcode, generate(dup)

// We remove the duplicate that hasn't changed because the last updates
// of the data follow the old codes, while the old WTID data have been
// automatically updated to the new codes via WID_dictionary.xlsx
drop if dup & !changed
drop dup changed
duplicates tag iso year p widcode, generate(dup)
assert dup == 0
drop dup

// correcting to new name for wealth aggregates 
replace widcode = subinstr(widcode, "fix", "fiw", .) 

// -----------------------------------------------------------------------------
// -------------------------- 4. Split data export -----------------------------
// -----------------------------------------------------------------------------

bysort iso year widcode: egen has_distribution = max(!inlist(p, "pall", "p0p100") & !missing(p))

preserve
	keep if has_distribution != 1
	keep iso year p widcode value data_quality currency
	label data "Generated by add-researchers-data.do"
	save "$work_data/add-legacy-researchers-data-macro-output.dta", replace
restore

preserve
	keep if has_distribution == 1
	keep iso year p widcode value data_quality currency
	label data "Generated by add-researchers-data.do"
	save "$work_data/add-legacy-researchers-data-distributions-output.dta", replace
restore

// -----------------------------------------------------------------------------
// --------------------------- 5. Import Meta Data  ----------------------------
// -----------------------------------------------------------------------------

generate fivelet = substr(widcode, 2, 5)

keep iso fivelet method source 
duplicates drop

// there are 3 iso-fivelets that have duplicates in method/source. Selecting here:
duplicates tag iso fivelet, gen(dup)
	drop if iso=="KR" & fivelet=="fiinc" & method=="" & dup==1
	drop if iso=="GE" & fivelet=="ptinc" & source=="" & dup==1
	drop if inlist(iso, "ZA", "NO", "NL", "KR", "GB", "DE") & source=="" & dup!=0

	gen source_length = strlen(source)
	bysort iso fivelet (source_length): drop if iso=="GB" & fivelet=="fiinc" & dup!=0 ///
    & source_length < source_length[_N]
	drop source_length dup

duplicates drop
isid iso fivelet
order iso fivelet source method

// metadata for legacy non-updated series 
merge 1:1 iso fivelet using "$wid_dir/Country-Updates/Asia/2026/asia-legacy-distributions-2026-metadata.dta", force update replace nogen

// Add sources for US scainc series only 
replace source = ///
`"Main Papers: "' + ///
 `"[URL][URL_LINK]"' + `"https://wid.world/document/t-piketty-e-saez-g-zucman-distributional-national-accounts-methods-and-estimates-for-the-united-states-2016/"' + `"[/URL_LINK]"' + ///
`"[URL_TEXT]"' + `"Piketty, Thomas; Saez, Emmanuel and Zucman, Gabriel (2016). Distributional National Accounts: Methods and Estimates for the United States; "' + `"[/URL_TEXT][/URL]"' + ///
`"[URL][URL_LINK]"' + `"https://wid.world/document/us-distributional-national-accounts-updates-world-inequality-lab-technical-note-2020-07/"' + `"[/URL_LINK]"' + ///
`"[URL_TEXT]"' + `"Zucman, Gabriel (2020). Technical Note "US Distributional National Accounts: Updates" "' + `"[/URL_TEXT][/URL]"' ///
if fivelet=="cainc" & inlist(iso, "US")

isid iso fivelet
tempfile meta
save "`meta'"

use "$work_data/correct-wtid-metadata-output.dta", clear
gen fivelet = substr(sixlet, 2,5)
drop sixlet
duplicates drop iso fivelet, force 
merge 1:1 iso fivelet using "`meta'", nogenerate update replace

keep iso fivelet source method
order iso fivelet source method
isid iso fivelet

label data "Generated by add-legacy-researchers-data.do"
save "$work_data/add-legacy-researchers-data-metadata.dta", replace

