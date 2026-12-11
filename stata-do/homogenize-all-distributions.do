//------------------------------------------------------------------------------
//               Homogenize all distibutions
//------------------------------------------------------------------------------

//------- 0. Definitons --------------------------------------------------------

clear all
// Generate a folder for the output (FOR ALL)
*capture mkdir "$output_dir/$time"


//-------- 1.  Get the aggregates ----------------------------------------------
*use "$work_data/World-and-regional-aggregates-output.dta", clear
*drop if strpos(iso, "-")
*drop if iso=="XX"

use "$work_data/calculate-per-capita-series-output.dta", clear
keep if inlist(widcode, "ahweal992i", "anninc992i", "ahweal999i", "anninc999i")
keep if p == "pall"
keep iso year widcode value

greshape wide value, i(iso year) j(widcode) string
renvars value*, predrop(5)

tempfile aggregates
save "`aggregates'"
 
//-------- 2. Get the distributions --------------------------------------------

use "$work_data/World-and-regional-aggregates-output.dta", clear
merge m:1 iso year using "`aggregates'" , update nogen

// saving data quality to add back at the end of file 
preserve
	drop if inlist(p,"pall","p0p100")
	drop if data_quality==.
	keep iso year widcode data_quality
	duplicates drop
	isid iso year widcode 
	tempfile dataquality
	save `dataquality'
restore
drop data_quality
 
drop currency 

gen     tokeep = 1 if inlist(widcode, "aptinc992j", "sptinc992j", "tptinc992j")
replace tokeep = 1 if inlist(widcode, "adiinc992j", "sdiinc992j", "tdiinc992j")
replace tokeep = 1 if inlist(widcode, "ahweal992j", "shweal992j", "thweal992j")
replace tokeep = 1 if inlist(widcode, "acainc992j", "scainc992j", "tcainc992j")

replace tokeep = 1 if inlist(widcode, "aptinc999j", "sptinc999j", "tptinc999j")
replace tokeep = 1 if inlist(widcode, "adiinc999j", "sdiinc999j", "tdiinc999j")
replace tokeep = 1 if inlist(widcode, "ahweal999j", "shweal999j", "thweal999j")
replace tokeep = 1 if inlist(widcode, "acainc999j", "scainc999j", "tcainc999j")

replace tokeep = 1 if inlist(widcode, "afainc992j", "sfainc992j", "tfainc992j")


keep if tokeep==1
// [NOTE] in clean-up-revised.do we treat all other distributions that are not
// tokeep=1. Therefore, if this group of distributions changes, please also 
// change it accordingly in clean-up-revised.do. 
drop tokeep


preserve
	// Note: Germany's Data before 1980 was collected only for Top shares so when homogenization
	//       process tend to drop them. We will reinsert them before the export
	keep if year<1995
	keep if inlist(iso, "CH","DE","DK","ES","FR","GB","PL","NL","US")
	keep if strpos(widcode,"hweal")
	
	replace value = round(value, 0.1)    if inlist(substr(widcode, 1, 1), "a", "t")
	replace value = round(value, 1)      if inlist(substr(widcode, 1, 1), "m", "n")
    replace value = round(value, 0.0001) if inlist(substr(widcode, 1, 1), "s")

	rename value value_upcsd
	keep iso year p widcode value_upcsd
	order iso year p widcode value_upcsd
	
	tempfile unprocessed
	save "`unprocessed'"
restore

//------ Transformation 1 -----------
// Note: Stata does not manage properly the decimals. By doing this we keep as 
//       posible the share values unchanged
replace value= value*1000 if substr(widcode,1,1)=="s"
//-----------------------------------

*-------------* 2.1 Parsing the percentiles *-------------*  
generate long p_min = round(1000*real(regexs(1))) if regexm(p, "^p([0-9\.]+)p([0-9\.]+)$")
generate long p_max = round(1000*real(regexs(2))) if regexm(p, "^p([0-9\.]+)p([0-9\.]+)$")

replace p_min = round(1000*real(regexs(1))) if regexm(p, "^p([0-9\.]+)$")
replace p_max = 1000*100 if missing(p_max)

replace p_max = p_min + 1000 if missing(p_max) & inrange(p_min, 0, 98000)
replace p_max = p_min + 100  if missing(p_max) & inrange(p_min, 99000, 99800)
replace p_max = p_min + 10   if missing(p_max) & inrange(p_min, 99900, 99980)
replace p_max = p_min + 1    if missing(p_max) & inrange(p_min, 99990, 99999)

replace p = "p" + string(round(p_min/1e3, 0.001)) + "p" + string(round(p_max/1e3, 0.001)) if !missing(p_max)

*-------------* 2.2 Keeping the g-percentiles *-------------*  
generate n = round(p_max - p_min, 1)
keep if inlist(n, 1, 10, 100, 1000)
drop if n == 1000 & p_min >= 99000
drop if n == 100  & p_min >= 99900
drop if n == 10   & p_min >= 99990
drop p p_max 
rename p_min p
gduplicates drop iso year p widcode, force
sort iso year widcode p

reshape wide value, i(iso year p) j(widcode) string
renvars value*, predrop(5)
rename (ahweal992i anninc992i ahweal999i anninc999i) (valueahweal992i valueanninc992i valueahweal999i valueanninc999i)

gsort iso year p
reshape long a s t, i(iso year p) j(widcode) string
replace t = . if missing(a)

* drop missing rows
egen mcount = rowmiss(a s t)
drop if mcount == 3 
drop mcount 

* keep 127 gperc
sort iso year widcode p
bys iso year widcode: generate nb = _N 
gen dash = 1 if strpos(iso, "CN-") > 0 | strpos(iso, "US-") > 0 | strpos(iso, "DE-") > 0 
groups iso widcode nb if dash != 1 & year >= 1980 
drop if nb<100 
drop nb dash


bys iso year widcode : replace n = cond(_N == _n, 100000 - p, p[_n + 1] - p)
tab widcode // wealth & post tax are not fully complete is not complete 
rename (valueahweal992i valueanninc992i valueahweal999i valueanninc999i) (ahweal992i anninc992i ahweal999i anninc999i) 

//------- Checkpoint ---------------//
*save "$work_data/auxh1.dta", replace
*u "$work_data/auxh1.dta", clear
//----------------------------------//

*---------* 2.3 Filling Missing Values & Producing Top and Bottom Groups *---------*  
egen double average = total(a*n/1e5) if !missing(a), by(iso year widcode)
replace average = . if average == 0

*------------ India special case ------------
* Note: Given that IN has only top percentiles in 1950, 1940 & 1930
replace average= anninc992i if iso=="IN" & inlist(year,1930,1940,1950) & widcode=="ptinc992j"
replace average= anninc999i if iso=="IN" & inlist(year,1930,1940,1950) & widcode=="ptinc999j"
*--------------------------------------------

foreach x in 992 999{
	* Pre-Tax Income: 
	replace a = a/average*anninc`x'i        if !missing(a) & inlist(widcode, "ptinc`x'j") & !missing(anninc`x'i)
	replace a = ((s/1000)/n*1e5)*anninc`x'i if missing(a)  & inlist(widcode, "ptinc`x'j") & !missing(anninc`x'i)

	* Post-Tax National Income: 
	replace a = a/average*anninc`x'i        if !missing(a) & inlist(widcode, "diinc`x'j") & !missing(anninc`x'i)
	replace a = ((s/1000)/n*1e5)*anninc`x'i if missing(a)  & inlist(widcode, "diinc`x'j") & !missing(anninc`x'i)
	
	* Post-Tax Disposable Income: 
	replace a = a/average*anninc`x'i        if !missing(a) & inlist(widcode, "cainc`x'j") & !missing(anninc`x'i)
	replace a = ((s/1000)/n*1e5)*anninc`x'i if missing(a)  & inlist(widcode, "cainc`x'j") & !missing(anninc`x'i)

	* Household Wealth: 
	replace a = a/average*ahweal`x'i        if !missing(a) & inlist(widcode, "hweal`x'j") & !missing(ahweal`x'i)
	replace a = ((s/1000)/n*1e5)*ahweal`x'i if missing(a)  & inlist(widcode, "hweal`x'j") & !missing(ahweal`x'i)
}

	* Factor income: 
	replace a = a/average*anninc992i        if !missing(a) & inlist(widcode, "fainc992j") & !missing(anninc992i)
	replace a = ((s/1000)/n*1e5)*anninc992i if missing(a)  & inlist(widcode, "fainc992j") & !missing(anninc992i) 
	


// correcting thresholds for observations where threshold is missing
sort iso year widcode p
by iso year widcode: replace t = (a[_n - 1] + a)/2 if missing(t)
by iso year widcode: replace t = min(0, 2*a)       if missing(t) & p == 0 

//-----------Checkpoint---------------//
*save "$work_data/auxh2.dta", replace
*u "$work_data/auxh2.dta", clear
//----------------------------------//

gsort iso year widcode -p
by iso year widcode: generate double ts = sum(s)
					 replace         ts = 1000               if p==0 // This ensure that ptinc and diinc p0p100 will be equivalent.
by iso year widcode: generate double ta = sum(a*n)/(1e5 - p) if !missing(a) & !missing(anninc992i)  & inlist(widcode, "ptinc992j")
by iso year widcode: replace         ta = sum(a*n)/(1e5 - p) if !missing(a) & !missing(anninc992i)  & inlist(widcode, "diinc992j")
by iso year widcode: replace         ta = sum(a*n)/(1e5 - p) if !missing(a) & !missing(anninc992i)  & inlist(widcode, "fainc992j")
by iso year widcode: replace         ta = sum(a*n)/(1e5 - p) if !missing(a) & !missing(anninc992i)  & inlist(widcode, "cainc992j")
by iso year widcode: replace         ta = sum(a*n)/(1e5 - p) if !missing(a) & !missing(anninc999i)  & inlist(widcode, "ptinc999j")
by iso year widcode: replace         ta = sum(a*n)/(1e5 - p) if !missing(a) & !missing(anninc999i)  & inlist(widcode, "diinc999j")
by iso year widcode: replace         ta = sum(a*n)/(1e5 - p) if !missing(a) & !missing(anninc999i)  & inlist(widcode, "cainc999j") 
 
                     *replace         ta = anninc992i         if !missing(a) & !missing(anninc992i)  & inlist(widcode, "ptinc992j", "diinc992j") & p==0 
by iso year widcode: replace         ta = sum(a*n)/(1e5 - p) if !missing(a) & (!missing(ahweal992i)|!missing(average)) & inlist(widcode, "hweal992j")
by iso year widcode: replace         ta = sum(a*n)/(1e5 - p) if !missing(a ) & (!missing(ahweal999i)|!missing(average)) & inlist(widcode, "hweal999j")

*by iso year widcode: generate double bs = 1 - ts
by iso year widcode: generate double bs = 1000 - ts
					 replace bs = 0 if abs(ts - 1000) < 0.0001
*gsort iso year widcode p
*by iso year widcode: generate double bs = sum(s) - s // constructing bs as sum of shares from the bottom 

// there was a previous mistake in calculating bottom averages. It used to be ba = anninc * bs/(1- p/1e5) 
by iso year widcode: generate double ba = ((bs/1000) / (p / 1e5)) * anninc992i if inlist(widcode, "ptinc992j") & !missing(anninc992i)
by iso year widcode: replace         ba = ((bs/1000) / (p / 1e5)) * anninc992i if inlist(widcode, "diinc992j") & !missing(anninc992i)
by iso year widcode: replace         ba = ((bs/1000) / (p / 1e5)) * anninc992i if inlist(widcode, "cainc992j") & !missing(anninc992i)
by iso year widcode: replace         ba = ((bs/1000) / (p / 1e5)) * anninc992i if inlist(widcode, "fainc992j") & !missing(anninc992i)
by iso year widcode: replace         ba = ((bs/1000) / (p / 1e5)) * ahweal992i if inlist(widcode, "hweal992j") & (!missing(ahweal992i))
by iso year widcode: replace         ba = ((bs/1000) / (p / 1e5)) * average    if inlist(widcode, "hweal992j") & (!missing(average)) & missing(ba) // only if missing ba

by iso year widcode: replace         ba = ((bs/1000) / (p / 1e5)) * anninc999i if inlist(widcode, "ptinc999j") & !missing(anninc999i)
by iso year widcode: replace         ba = ((bs/1000) / (p / 1e5)) * anninc999i if inlist(widcode, "diinc999j") & !missing(anninc999i)
by iso year widcode: replace         ba = ((bs/1000) / (p / 1e5)) * anninc999i if inlist(widcode, "cainc999j") & !missing(anninc999i)
by iso year widcode: replace         ba = ((bs/1000) / (p / 1e5)) * ahweal999i if inlist(widcode, "hweal999j") & (!missing(ahweal999i))
by iso year widcode: replace         ba = ((bs/1000) / (p / 1e5)) * average    if inlist(widcode, "hweal999j") & (!missing(average)) & missing(ba) // only if missing ba

// ---------------------- BOTTOM AVERAGES TEST ---------------------------------
// testing that the calculation of ba is correct by comparing with other formula: 
// ba = sum( average in each percentile * pop share of each percentile) / pop 
// share of bottom group. this becomes [ sum(a*n) - a*n / p ] because for ex. 
//summing up to p=5000 would be actually summing up to p0p6 and we want p0p5 so 
// need to minus a*n 

// this test is introduced because the old way of calculating bottom shares as 
// bs=1000-ts was generating discrepancies in bottom averages depending on the 
//formula used. Now ts=sum(s) from the bottom, so both formulas for ba yield 
//equivalent results. 
sort iso year widcode p
by iso year widcode: generate double ba2 = (sum(a*n) - a*n) / p if !missing(a) & !missing(anninc992i)  & inlist(widcode, "ptinc992j")
by iso year widcode: replace         ba2 = (sum(a*n) - a*n) / p if !missing(a) & !missing(anninc992i)  & inlist(widcode, "diinc992j")
by iso year widcode: replace         ba2 = (sum(a*n) - a*n) / p if !missing(a) & !missing(anninc992i)  & inlist(widcode, "cainc992j")
by iso year widcode: replace         ba2 = (sum(a*n) - a*n) / p if !missing(a) & !missing(anninc992i)  & inlist(widcode, "fainc992j")
by iso year widcode: replace         ba2 = (sum(a*n) - a*n) / p if !missing(a) & !missing(anninc999i)  & inlist(widcode, "ptinc999j")
by iso year widcode: replace         ba2 = (sum(a*n) - a*n) / p if !missing(a) & !missing(anninc999i)  & inlist(widcode, "diinc999j")
by iso year widcode: replace         ba2 = (sum(a*n) - a*n) / p if !missing(a) & (!missing(ahweal992i) | !missing(average) ) & inlist(widcode, "hweal992j")
by iso year widcode: replace         ba2 = (sum(a*n) - a*n) / p if !missing(a) & (!missing(ahweal999i) | !missing(average) ) & inlist(widcode, "hweal999j")

gen badif = (ba - ba2) / ba
gen baflag = abs(badif) > 0.01 if !missing(badif)
drop ba2 baflag badif

// ---------------------------- SHARES TEST ------------------------------------
// reconstructing shares from averages, now that averages have been scaled to macro totals
// to test if this changes shares (they should be the same because they are calibrated)
gen double 	s2 = a*(n/1e5)/ahweal992i if widcode=="hweal992j"
replace   	s2 = a*(n/1e5)/ahweal999i if widcode=="hweal999j"
replace   	s2 = a*(n/1e5)/anninc992i if inlist(widcode, "ptinc992j", "diinc992j", "fainc992j", "cainc992j") 
replace   	s2 = a*(n/1e5)/anninc999i if inlist(widcode, "ptinc999j", "diinc999j") 
replace s2=s2*1000

gen sdif = (s - s2) / s
gen sflag = abs(sdif) > 0.01 if !missing(sdif)
drop s2 sdif sflag

// ---------------------------- BOTTOM SHARES TEST -----------------------------
// calculating bs as sum of shares from bottom to compare with bs as residual of ts
// comparing different approaches to calculate bottom shares. 
gsort iso year widcode p
gen bs2 = sum(s) - s 
gen bsdif = (bs - bs2) / bs
gen bsflag = abs(bsdif) > 0.01 if !missing(bsdif)
drop bs2 bsdif bsflag

//end of tests. 
//------------------------------------------------------------------------------


//------------------- A last cleanning -----------------------------------------
//------ Transformation 2 -----------
replace a = a * 1000
replace t = t * 1000
//-----------------------------------

// Dropping observations not behaving as expected
* Generating a lag
sort iso year widcode p
by iso year widcode (p): gen double for_a = a[_n+1]
by iso year widcode (p): gen double for_t = t[_n+1]

gen double dif1 = a - for_a
gen double dif3 = a - for_t 

* Anticipating possible value drops in more than 1 percentile continouisly
gen double max_a_aux=a
replace    max_a_aux=. if dif1>0.01 

gen double max_a = a 
bysort iso year widcode (p): replace max_a = max(max_a[_n-1], max_a_aux) if _n > 1
gen double max_t = t if _n==1 
bysort iso year widcode (p): replace max_t = max(max_t[_n-1], t) if _n > 1 

gen double dif2 = max_a - a 
gen double dif4 = max_t - t 

* Dropping observations not behaving as expected
gen double  a2=a
replace a2=. if dif1>0.01 & !missing(for_a) & p!=0 & round(a,0.01)!=0  // we need a_t>a_t-1  
replace a2=. if dif2>0.01 & !missing(max_a) & !missing(for_a) & p!=0 // we need a>=Max_a
replace a2= max_a if a2< max_a & p== 99999

gen double t2=t				
replace t2=. if (t > a | dif3 > 0.01) & p!=0  & a!=0    & !missing(for_t)  // we need t<a & t>=lag_a
replace t2=. if dif4>0.02             & !missing(max_t) & !missing(for_a) & p!=0 
replace t2= max_t if t2< max_t & p== 99999

drop a t max_* for_* dif*
rename (a2 t2) (a t)

// Interpolate averages linearly in the gaps
sort iso year widcode p
foreach v of varlist a t {
	by iso year widcode: ipolate `v' p, gen(new)
	replace `v' = new
	drop new
}
// Correcting the tresholds overpassing the avarages
by iso year widcode (p):  replace t=. if (t>=a | t <a[_n-1]) 

// When thresholds totally missing, use midpoints between averages
by iso year widcode: generate double t2 = (a + a[_n - 1])/2
replace t = t2 if missing(t)
replace t = min(0, 2*a) if p == 0 & missing(t) & !missing(a)
drop t2

//------ Transformation 2 -----------
replace a = a / 1000
replace t = t / 1000
//-----------------------------------
//------------------------------------------------------------------------------

//------ Transformation 1 -----------
* Bring back the values of shares to normal scale
replace s  = s  / 1000
replace ts = ts / 1000
replace bs = bs / 1000
//-----------------------------------


generate test_t = missing(t)
egen miss_t = mode(test_t), by(iso year widcode)
replace a = . if miss_t == 1
replace t = . if miss_t == 1
drop test_t miss_t


tempfile final
save `final'

//-----------Checkpoint---------------//
*save "$work_data/auxh3.dta", replace
*u "$work_data/auxh3.dta", clear
//----------------------------------//

// ----------- 3. Reshape Long and prepare for WID format.  --------------------
keep year iso widcode p a s t
replace p = p/1000
bys year iso widcode (p) : gen p2 = p[_n+1]
replace p2 = 100 if p2 == .
gen perc = "p"+string(p)+"p"+string(p2)
drop p p2
rename perc p

reshape wide a s t, i(iso year p) j(widcode) string
renvars adiinc992j sdiinc992j tdiinc992j ahweal992j shweal992j thweal992j aptinc992j sptinc992j tptinc992j, prefix(value)
renvars adiinc999j sdiinc999j tdiinc999j ahweal999j shweal999j thweal999j aptinc999j sptinc999j tptinc999j, prefix(value)
renvars afainc992j sfainc992j tfainc992j, prefix(value)
renvars acainc992j scainc992j tcainc992j acainc999j scainc999j tcainc999j, prefix(value)

greshape long value, i(iso year p) j(widcode) string
drop if missing(value) // we dropping hweal from 1913 to 1962

preserve
	use `final', clear
	keep year iso widcode p ts ta t
	replace p = p/1000
	gen perc = "p"+string(p)+"p100"
	drop p
	rename perc p
	renvars ts ta / s a
	reshape wide a s t, i(iso year p) j(widcode) string
	renvars adiinc992j sdiinc992j tdiinc992j ahweal992j shweal992j thweal992j aptinc992j sptinc992j tptinc992j, prefix(value)
	renvars adiinc999j sdiinc999j tdiinc999j ahweal999j shweal999j thweal999j aptinc999j sptinc999j tptinc999j, prefix(value)
	renvars afainc992j sfainc992j tfainc992j, prefix(value)
	renvars acainc992j scainc992j tcainc992j acainc999j scainc999j tcainc999j, prefix(value)
	greshape long value, i(iso year p) j(widcode) string
	
	tempfile top
	save `top'		
restore

preserve
	use `final', clear
	keep year iso widcode p ba bs t 
	gsort iso year widcode p
	generate double t_p0     = t if p == 0
	egen     double t_bottom = mode(t_p0), by(iso year widcode)
	replace         t        = t_bottom
	drop t_bottom t_p0
	replace p = p/1000
	bys year iso widcode (p) : gen p2 = p[_n+1]
	replace p2 = 100 if p2 == .
	gen perc = "p0p"+string(p)
	drop p p2
	drop if p == "p0p0"
	rename perc    p
	renvars bs ba / s a
	reshape wide a s t, i(iso year p) j(widcode) string
	renvars adiinc992j sdiinc992j tdiinc992j ahweal992j shweal992j thweal992j aptinc992j sptinc992j tptinc992j, prefix(value)
	renvars adiinc999j sdiinc999j tdiinc999j ahweal999j shweal999j thweal999j aptinc999j sptinc999j tptinc999j, prefix(value)
	renvars afainc992j sfainc992j tfainc992j, prefix(value)
	renvars acainc992j scainc992j tcainc992j acainc999j scainc999j tcainc999j, prefix(value)
	greshape long value, i(iso year p) j(widcode) string
	
	tempfile bottom
	save `bottom'		
restore

append using `top'
append using `bottom'

drop if missing(value)
duplicates drop iso year p widcode, force


tempfile full_pretax_posttax_wealth 
save "`full_pretax_posttax_wealth'"
save "$work_data/full_pretax_posttax_wealth.dta", replace

// ------ 4. Generate Deciles --------------------------------------------------
use `final', clear

gsort iso year widcode p

generate decile = 1 if inrange(p, 0, 9000)
replace  decile = 2  if inrange(p, 10000, 19000)
replace  decile = 3  if inrange(p, 20000, 29000)
replace  decile = 4  if inrange(p, 30000, 39000)
replace  decile = 5  if inrange(p, 40000, 49000)
replace  decile = 6  if inrange(p, 50000, 59000)
replace  decile = 7  if inrange(p, 60000, 69000)
replace  decile = 8  if inrange(p, 70000, 79000)
replace  decile = 9  if inrange(p, 80000, 89000)
replace  decile = 10 if inrange(p, 90000, 99999)

collapse (sum) s (min) anninc992i ahweal992i anninc999i ahweal999i  average t p , by(iso year widcode decile) 

generate double a  = s * anninc992i / 0.1 if inlist(widcode, "ptinc992j") & !missing(anninc992i)
replace  a  = s * anninc992i / 0.1 if inlist(widcode, "diinc992j") & !missing(anninc992i)
replace  a  = s * anninc992i / 0.1 if inlist(widcode, "fainc992j") & !missing(anninc992i)
replace  a  = s * anninc992i / 0.1 if inlist(widcode, "cainc992j") & !missing(anninc992i)
replace  a  = s * ahweal992i / 0.1 if inlist(widcode, "hweal992j") & (!missing(ahweal992i))
replace  a  = s * average / 0.1    if inlist(widcode, "hweal992j") & (!missing(average)) & missing(a) // only if missing a

replace  a  = s * anninc999i / 0.1 if inlist(widcode, "ptinc999j") & !missing(anninc999i)
replace  a  = s * anninc999i / 0.1 if inlist(widcode, "diinc999j") & !missing(anninc999i)
replace  a  = s * anninc999i / 0.1 if inlist(widcode, "cainc999j") & !missing(anninc999i)
replace  a  = s * ahweal999i / 0.1 if inlist(widcode, "hweal999j") & (!missing(ahweal999i))
replace  a  = s * average / 0.1    if inlist(widcode, "hweal999j") & (!missing(average)) & missing(a) // only if missing a

generate test_t = missing(t)
egen miss_t = mode(test_t), by(iso year widcode)
replace a = . if miss_t == 1
replace t = . if miss_t == 1
drop test_t miss_t

replace p = p/1000
bys year iso widcode (p) : gen p2 = p[_n+1]
replace p2 = 100 if p2 == .
gen perc = "p"+string(p)+"p"+string(p2)
drop p p2 decile
rename perc p

keep a s t iso year p widcode 
reshape wide a s t, i(iso year p) j(widcode) string
renvars adiinc992j sdiinc992j tdiinc992j ahweal992j shweal992j thweal992j aptinc992j sptinc992j tptinc992j, prefix(value)
renvars adiinc999j sdiinc999j tdiinc999j ahweal999j shweal999j thweal999j aptinc999j sptinc999j tptinc999j, prefix(value)
renvars afainc992j sfainc992j tfainc992j, prefix(value)
renvars acainc992j scainc992j tcainc992j acainc999j scainc999j tcainc999j, prefix(value)
greshape long value, i(iso year p) j(widcode) string
drop if missing(value)


tempfile deciles_pretax_posttax_wealth
save "`deciles_pretax_posttax_wealth'"
save "$work_data/full-deciles-pretax_posttax_wealth.dta", replace

// ----------- 5.  Middle 40 ---------------------------------------------------
use `final', clear

generate mid40 = inrange(p, 50000, 89000)
drop if mid40 == 0
collapse (sum) s (min) anninc992i ahweal992i anninc999i ahweal999i average t p, by(iso year widcode mid40)
generate a = s * anninc992i / 0.4 if inlist(widcode, "ptinc992j") &  !missing(anninc992i)
replace  a = s * anninc992i / 0.4 if inlist(widcode, "diinc992j") &  !missing(anninc992i)
replace  a = s * anninc992i / 0.4 if inlist(widcode, "fainc992j") &  !missing(anninc992i)
replace  a = s * anninc992i / 0.4 if inlist(widcode, "cainc992j") &  !missing(anninc992i)
replace  a = s * ahweal992i / 0.4 if inlist(widcode, "hweal992j") & (!missing(ahweal992i))
replace  a = s * average    / 0.4 if inlist(widcode, "hweal992j") & (!missing(average))

replace  a = s * anninc999i / 0.4 if inlist(widcode, "ptinc999j") &  !missing(anninc999i)
replace  a = s * anninc999i / 0.4 if inlist(widcode, "diinc999j") &  !missing(anninc999i)
replace  a = s * anninc999i / 0.4 if inlist(widcode, "cainc999j") &  !missing(anninc999i)
replace  a = s * ahweal999i / 0.4 if inlist(widcode, "hweal999j") & (!missing(ahweal999i))
replace  a = s * average    / 0.4 if inlist(widcode, "hweal999j") & (!missing(average))


generate test_t = missing(t)
egen miss_t = mode(test_t), by(iso year widcode)
replace a = . if miss_t == 1
replace t = . if miss_t == 1
drop test_t miss_t

generate perc = "p50p90"
drop p mid40
rename perc p

keep a s t iso year p widcode 
reshape wide a s t, i(iso year p) j(widcode) string
renvars adiinc992j sdiinc992j tdiinc992j ahweal992j shweal992j thweal992j aptinc992j sptinc992j tptinc992j, prefix(value)
renvars adiinc999j sdiinc999j tdiinc999j ahweal999j shweal999j thweal999j aptinc999j sptinc999j tptinc999j, prefix(value)
renvars afainc992j sfainc992j tfainc992j, prefix(value)
renvars acainc992j scainc992j tcainc992j acainc999j scainc999j tcainc999j, prefix(value)
greshape long value, i(iso year p) j(widcode) string
drop if missing(value)

tempfile mid40_pretax_posttax_wealth
save "`mid40_pretax_posttax_wealth'"

// ------- 6. Combine all tempfiles in the long shape. -------------------------

use "`full_pretax_posttax_wealth'", clear
merge 1:1 iso year p widcode using "`deciles_pretax_posttax_wealth'", nogen update replace 
merge 1:1 iso year p widcode using "`mid40_pretax_posttax_wealth'", nogen update replace 
duplicates report // no duplicates 


merge 1:1 iso year widcode p  using "`unprocessed'", nogen
replace value=value_upcsd if value==.
drop value_upcsd

drop if value==.
	
tempfile full
save "`full'"
save "$work_data/world-full-distributions-pretax_posttax_wealth.dta", replace

*u "/Users/manuelestebanarias/Documents/GitHub/wid-world/work-data_20JunMacro/world-full-distributions-pretax_posttax_wealth.dta", clear


//----------- 8.5 Save output data 
use "$work_data/World-and-regional-aggregates-output.dta", clear
drop if iso=="XX"

drop if  inlist(widcode, "aptinc992j", "sptinc992j", "tptinc992j", ///
			"ahweal992j", "shweal992j", "thweal992j", /// 
			"adiinc992j", "sdiinc992j", "tdiinc992j") | ///
		 inlist(widcode, "aptinc999j", "sptinc999j", "tptinc999j", ///
			"ahweal999j", "shweal999j", "thweal999j", ///
			"adiinc999j", "sdiinc999j", "tdiinc999j") | ///
		(inlist(widcode, "afainc992j", "sfainc992j", "tfainc992j") & year>=1962) | ///
		inlist(widcode, "acainc992j", "scainc992j", "tcainc992j", ///
			"acainc999j", "scainc999j", "tcainc999j") 

merge 1:1 iso year widcode p using "$work_data/world-full-distributions-pretax_posttax_wealth.dta", nogen //"`full'"
duplicates report 
duplicates drop


// -------------------- Add yearly data quality back ---------------------------
merge m:1 iso year widcode using `dataquality', update
drop if _merge==2
drop _merge

assert data_quality!=. if strpos(widcode, "ptinc") 
assert data_quality!=. if strpos(widcode, "cainc")
assert data_quality!=. if strpos(widcode, "diinc")
assert data_quality!=. if strpos(widcode, "hweal") 

bysort iso year widcode: assert data_quality == data_quality[1] ///
		if !strpos(widcode, "fiinc") & !strpos(widcode, "hweal992i") & !strpos(widcode, "hweal999i")
		
		
//----------- 8.5 Export output data 
compress
label data "Generated by homogenize-all-distributions.do"
save "$work_data/homogenize-all-distributions-output.dta", replace
