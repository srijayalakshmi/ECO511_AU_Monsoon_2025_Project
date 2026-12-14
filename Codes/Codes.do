*Setting the version and the time period
version 19
tsset FY, yearly

*Generating Real Values of the Variables
gen REALGOVEXP = GOVEXP/INFLATIONINDEX
gen REALREPO = REPO - INFLATIONRATE
gen REALM3 = M3/INFLATIONINDEX
gen REALOPEC = OPEC/INFLATIONINDEX

*Generating Log Values of the Variables
gen log_REALGDP = log(REALGDP)
gen log_REALGOVEXP = log(REALGOVEXP)
gen log_REALM3 = log(REALM3)
gen log_REALOPEC = log(REALOPEC)

*Generating Differentiation of the Variables
gen dlog_REALGDP = D.log_REALGDP
gen dlog_REALGOVEXP = D.log_REALGOVEXP
gen dlog_REALM3 = D.log_REALM3
gen dlog_REALOPEC = D.log_REALOPEC

*Generating the % change Values of the Variables
gen pch_REALGDP = (dlog_REALGDP) * 100
gen pch_REALGOVEXP = (dlog_REALGOVEXP) * 100
gen pch_REALREPO = (D.REALREPO)
gen pch_REALM3 = (dlog_REALM3) * 100
gen pch_REALOPEC = (dlog_REALOPEC) * 100

*Generating Lags
gen L1_pch_REALGDP = L.pch_REALGDP
gen L1_pch_REALGOVEXP = L.pch_REALGOVEXP
gen L1_pch_REALREPO = L.pch_REALREPO
gen L1_pch_REALM3 = L.pch_REALM3
gen L1_pch_REALOPEC = L.pch_REALOPEC

*Ordering the variables
order FY INFLATIONINDEX INFLATIONRATE REALGDP log_REALGDP dlog_REALGDP pch_REALGDP L1_pch_REALGDP GOVEXP REALGOVEXP log_REALGOVEXP dlog_REALGOVEXP pch_REALGOVEXP L1_pch_REALGOVEXP REPO REALREPO pch_REALREPO L1_pch_REALREPO M3 REALM3 log_REALM3 dlog_REALM3 pch_REALM3 L1_pch_REALM3 OPEC REALOPEC log_REALOPEC dlog_REALOPEC pch_REALOPEC L1_pch_REALOPEC, first


*ADF Test for checking the stationarity of the pch variables
dfuller pch_REALGDP
dfuller pch_REALGOVEXP
dfuller pch_REALREPO
dfuller pch_REALOPEC

*IS Framework - Two-Stage Least Squares (2SLS)
ivregress 2sls pch_REALGDP (pch_REALGOVEXP = L1_pch_REALGOVEXP) pch_REALOPEC if FY >= 2000 & FY <= 2025
twoway (tsline pch_REALGDP, yaxis(1) lcolor(blue) lpattern(solid)) (tsline pch_REALGOVEXP, yaxis(2) lcolor(maroon) lpattern(solid)) (tsline pch_REALOPEC, yaxis(2) lcolor(green) lpattern(dash)), title("Fiscal Policy and OPEC Price") ytitle("GDP Growth (%)", axis(1)) ytitle("Government Expenditure & OPEC Price Growth (%)", axis(2)) ylabel(, angle(0) axis(1)) ylabel(, angle(0) axis(2)) xlabel(2000(1)2025, labsize(small) angle(45)) legend(position(6) label(1 "GDP Growth (%)") label(2 "Government Expenditure Growth (%)") label(3 "Real OPEC Price Growth (%)"))

*LM Framework - Two-Stage Least Squares (2SLS)
ivregress 2sls pch_REALM3 (pch_REALREPO = L1_pch_REALREPO) pch_REALOPEC if FY >= 2000 & FY <= 2025
twoway (tsline pch_REALM3, yaxis(1) lcolor(blue) lpattern(solid)) (tsline pch_REALREPO, yaxis(2) lcolor(maroon) lpattern(solid)) (tsline pch_REALOPEC, yaxis(2) lcolor(green) lpattern(dash)), title("Fiscal Policy and OPEC Price") ytitle("GDP Growth (%)", axis(1)) ytitle("Government Expenditure & OPEC Price Growth (%)", axis(2)) ylabel(, angle(0) axis(1)) ylabel(, angle(0) axis(2)) xlabel(2000(1)2025, labsize(small) angle(45)) legend(position(6) label(1 "GDP Growth (%)") label(2 "Government Expenditure Growth (%)") label(3 "Real OPEC Price Growth (%)"))


*VARX Model
varsoc pch_REALGDP pch_REALGOVEXP pch_REALREPO, maxlag(2) exog(pch_REALOPEC L1.pch_REALOPEC)
var pch_REALGDP pch_REALGOVEXP pch_REALREPO, lags(1/2) exog(pch_REALOPEC L1.pch_REALOPEC)
estimates store varx_policy
vargranger
varstable
local num_steps = 24
irf create varx_analysis, set(varx_policy)
irf graph irf, impulse(pch_REALGOVEXP) response(pch_REALGDP) title(Response of GDP Growth to Fiscal Shock) yline(0) xlabel(0(2)`num_steps', valuelabel labsize(small) format(%ty))
irf graph irf, impulse(pch_REALREPO) response(pch_REALGDP) title(Response of GDP Growth to Monetary Shock) yline(0) xlabel(0(2)`num_steps', valuelabel labsize(small) format(%ty))