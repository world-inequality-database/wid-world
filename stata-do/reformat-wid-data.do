// -------------------------------------------------------------------------- //
// Import NA data that already exists in the WID
// -------------------------------------------------------------------------- //

use "$work_data/add-legacy-researchers-data-macro-output.dta", clear

// For the macro part, lets call data_quality just q_
rename data_quality q_
// Keep relevant macro income variables
generate to_keep = 0
replace to_keep = 1 if inlist(widcode, "mhsavi999i", "mhsgro999i", "mhsdep999i") // Personal sector
replace to_keep = 1 if inlist(widcode, "misavi999i", "misgro999i", "misdep999i") // NPISH
replace to_keep = 1 if inlist(widcode, "mcsavi999i", "mcsgro999i", "mcsdep999i") // Corporate sector
replace to_keep = 1 if inlist(widcode, "mgsavi999i", "mgsgro999i", "mgsdep999i") // Government sector
replace to_keep = 1 if inlist(widcode, "mnsavi999i", "mnsgro999i", "mnsdep999i", "mnvatp999i") // National economy
replace to_keep = 1 if inlist(widcode, "mnninc999i", "mgdpro999i", "mconfc999i", "mnnfin999i") // National income
keep if to_keep
drop to_keep p currency

greshape wide value q_, i(iso year) j(widcode) string
renvars value*, predrop(5)

* we loose India CFC because we have here only NNI and not GDP 
gen  double mconfc999i_IN = mconfc999i/ (mnninc999i + mconfc999i) if iso == "IN" & year <= 1950

/*
Option 2 for compleating the mconfc
gsort iso -year
gen double mconfc999i_estimated = mconfc999i if year==1951
forvalues y = 1950(-1)1860 {
        replace mconfc999i_estimated =  mconfc999i_estimated[_n-1]*(mnninc999i / mnninc999i[_n-1]) ///
            if iso == "IN" & & year == `y'

        *replace mconfc999i = mconfc999i_estimated if year == `y' & iso == "IN" & missing(mconfc999i)
    }
drop  mconfc999i_estimated
sort iso year
*/
ds iso year mgdpro999i mconfc999i_IN, not
foreach v of varlist `r(varlist)' {
	replace `v' = `v'/mgdpro999i
}

replace mconfc999i= mconfc999i_IN if iso=="IN" & year<=1950

// Adapt widcodes
rename *mconfc999i *confc
rename *mcsavi999i *secco
rename *mcsdep999i *cfcco
rename *mcsgro999i *segco
rename *mgsavi999i *savgo
rename *mgsdep999i *cfcgo
rename *mgsgro999i *saggo
rename *mhsavi999i *savho
rename *mhsdep999i *cfcho
rename *mhsgro999i *sagho
rename *misavi999i *savnp
rename *misdep999i *cfcnp
rename *misgro999i *sagnp
rename *mnnfin999i *nnfin
rename *mnninc999i *nninc
rename *mnsavi999i *savin
rename *mnsgro999i *savig
rename *mnvatp999i *ptxgo

drop *999i
cap dropmiss confc-ptxgo, obs force
cap dropmiss confc-ptxgo, obs

// Ensure consistency
generate gdpro = 1
foreach v in cfchn  savhn  saghn {
	gen    `v' = .
	gen  q_`v' = .
}

ds iso year gdpro mconfc999i_IN q_*, not
foreach v of varlist `r(varlist)' {
	gen      s_`v' = "WID" if !missing(`v')
	replace q_`v' = .     if  missing(`v')
}

enforce /// National income
        (nninc = gdpro - confc + nnfin) ///
		/// Consumption of fixed capital
        (confc = cfcco + cfchn + cfcgo) ///
		(cfchn = cfcnp + cfcho) ///
		/// National savings
		(savig = savin + confc) ///
		(savin = savhn + savgo + secco) ///
		/// Savings by sector
		(saghn = savhn + cfchn) ///
		(sagho = savho + cfcho) ///
		(sagnp = savnp + cfcnp) ///
		(saggo = savgo + cfcgo) ///
		(segco = secco + cfcco), fixed(gdpro) prefix(new) replace

// Drop main aggregates for now (to be recalculated later)
drop *gdpro *nninc 

foreach v of varlist new* {
    local base = subinstr("`v'", "new", "", .)

    replace q_`base' = 3 if missing(`base') & !missing(`v')
    replace `base' = `v'
}
drop new* 

generate series = 200000



label data "reformat-wid-data.do"
save "$work_data/sna-wid.dta", replace

// -------------------------------------------------------------------------- //
// Export metadata
// -------------------------------------------------------------------------- //

use "$work_data/add-legacy-researchers-data-metadata.dta", clear

keep if fivelet == "nninc"

collapse (firstnm) source, by(iso)

save "$work_data/sna-wid-metadata.dta", replace
