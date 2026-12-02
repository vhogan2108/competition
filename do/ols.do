* competion law paper
* adpated from FL Attendance paper
* Read in the data and deal with date issues
* In excel manually format the date column to be a consistent format: best is custom "DD/MM/YYYY"
* In excel save as "CSV UTF-8 (Comma delimited)" rather than plain "CSV (Comma delimited)".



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


global indvar "risk_c bte cbp prevcas compnos mkt_total"
global people "chair_* mem_* d_*"


regress detinv $indvar after $people ,robust
testparm chair_*
estadd scalar p_chair = r(p)
testparm mem_*
estadd scalar p_mem = r(p)
testparm d_*
estadd scalar p_dir = r(p)
estimates store detinv


regress rempro $indvar after $people ,robust
testparm chair_*
estadd scalar p_chair = r(p)
testparm mem_*
estadd scalar p_mem = r(p)
testparm d_*
estadd scalar p_dir = r(p)
estimates store rempro

regress ld $indvar after $people ,robust
testparm chair_*
estadd scalar p_chair = r(p)
testparm mem_*
estadd scalar p_mem = r(p)
testparm d_*
estadd scalar p_dir = r(p)
estimates store ld



#delimit ;
global options "replace $outtype compress nogaps label nonumbers nonotes b(3) se(3)
	star(* 0.10 ** 0.05 *** 0.01) keep($indvar after)
	   mlabels("\shortstack{Detailed\\Invest.}" 
            "\shortstack{Remidied or\\Prohibited}" 
            "\shortstack{Log\\Duration}") 
	
	stats(p_chair p_mem p_dir N r2,
		labels("p-value: Chair FE" 
			"p-value: Member FE" "p-value: Director FE" "Obs." "R2")
		fmt(3 3 3 0 3))
	addn(" Robust standard errors in parentheses" 
	     "* p\textless0.10, ** p\textless0.05, *** p\textless0.01.")" ;		
#delimit cr

esttab  detinv rempro ld  using "./output/ols" , $options ///
			title(OLS Outcomes\label{ols}) 
			

