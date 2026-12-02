* competion law paper
* logit/probit ordered probit



global paper "competition"
global outtype "booktabs"
*global outtype "rtf "



**********************************
clear
set more 1
global root: env research_home // set on every computer
global home "$root/Papers/$paper"
cd "$home"
pwd

if "`c(mode)'" == "batch" {
    set graphics off	// this allows for graph export to work in batch mode in linux
		      	// not necessary unless running file from command line	
}

global x=subinstr("$S_DATE $S_TIME",":", " ", 3)
global x = subinstr("$x", " ", "_", 5)
di "$x"


**************************************************************


use "./data/coded/coded.dta", clear


global indvar " mkt_total"
global dummies "i.risk_c i.bte i.cbp i.prevcas i.compnos i.after" // this syntax for marginal effects
global people "chair_* mem_* d_*"


probit detinv $indvar $dummies $people ,robust
testparm chair_*
estadd scalar p_chair = r(p)
testparm mem_*
estadd scalar p_mem = r(p)
testparm d_*
estadd scalar p_dir = r(p)
estimates store detinv

local pc  = e(p_chair)
local pm  = e(p_mem)
local pd  = e(p_dir)
local r2p = e(r2_p)

margins, dydx($indvar $dummies) post
estadd scalar p_chair = `pc'
estadd scalar p_mem   = `pm'
estadd scalar p_dir   = `pd'
estadd scalar r2_p    = `r2p'

estimates store mdetinv


probit rempro $indvar $dummies $people  ,robust
testparm chair_*
estadd scalar p_chair = r(p)
testparm mem_*
estadd scalar p_mem = r(p)
testparm d_*
estadd scalar p_dir = r(p)
estimates store rempro

local pc  = e(p_chair)
local pm  = e(p_mem)
local pd  = e(p_dir)
local r2p = e(r2_p)

margins, dydx($indvar $dummies) post
estadd scalar p_chair = `pc'
estadd scalar p_mem   = `pm'
estadd scalar p_dir   = `pd'
estadd scalar r2_p    = `r2p'

estimates store mrempro



oprobit outcome mkt_total i.(risk_c bte cbp prevcas compnos after) $people,robust
testparm chair_*
estadd scalar p_chair = r(p)
testparm mem_*
estadd scalar p_mem = r(p)
testparm d_*
estadd scalar p_dir = r(p)
estimates store oprob

forvalues k = 0/2 {
    estimates restore oprob
    margins, dydx(mkt_total risk_c bte cbp prevcas compnos after) predict(outcome(`k')) post
    estimates store me`k'
}


#delimit ;
global options "replace $outtype compress nogaps label nonumbers nonotes b(3) se(3)
	star(* 0.10 ** 0.05 *** 0.01) eqlabels(none) 
	keep($indvar 1.risk_c 1.bte 1.cbp 1.prevcas 1.compnos 1.after)
	stats(p_chair p_mem p_dir N r2_p ,
		labels("p-value: Chair FE" 
			"p-value: Member FE" "p-value: Director FE" "Obs." "Pseudo R2")
		fmt(3 3 3 0 3))
	addn(" Robust standard errors in parentheses" 
	     "* p\textless0.10, ** p\textless0.05, *** p\textless0.01.")" ;		
#delimit cr

global mlabels `" "\shortstack{Detailed\\Invest.}" "\shortstack{Remedied or\\Prohibited}" "\shortstack{Log\\Duration}" "'

esttab  detinv rempro using "./output/probit" , $options mlabels($mlabels) ///
			title(Probit Outcomes\label{probit}) 
			
			
esttab  mdetinv mrempro using "./output/mprobit" , $options mlabels($mlabels) ///
			title(Probit Marginal effects \label{mprobit}) 

			
esttab oprob me0 me1 me2 using "./output/oprobit", $options coeflabels(`cl') ///
    mlabels("Coef." "\shortstack{Cleared\\prelim.}" ///
            "\shortstack{Cleared after\\invest.}" "\shortstack{Remedied/\\prohibited}") ///
    mgroups("Ordered probit" "Average marginal effects", pattern(1 1 0 0) ///
            prefix(\multicolumn{@span}{c}{) suffix(}) span erepeat(\cmidrule(lr){@span})) ///
    title(Ordered probit on Outcomes \label{oprobit})
