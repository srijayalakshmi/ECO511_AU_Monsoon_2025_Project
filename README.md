# Effects of Fiscal and Monetary Policy on India's GDP

**Understanding the dynamic effects of structural fiscal and monetary policy shocks on aggregate economic output in India, FY 2000 – FY 2025.**

This repository contains the data, Stata code, and write-ups for an empirical study that combines a **Two-Stage Least Squares (2SLS)** IS–LM analysis with a **Vector Autoregression with Exogenous variables (VARX)** to estimate how government expenditure and repo rate shocks affect India's Real GDP growth.

---

## Research Question

> What are the dynamic effects of structural fiscal policy and monetary policy shocks on aggregate economic output (GDP) in India in the 21st century?

**Theoretical priors**

- **Fiscal:** a positive government expenditure shock shifts the IS curve right, raising GDP in the short run (Keynesian multiplier), with possible crowding-out over time.
- **Monetary:** a positive repo rate shock (a leftward shift of the LM curve) should lower GDP after a lag, via higher borrowing costs and lower investment.

---

## Repository Contents

| File | Description |
|---|---|
| `Data_Consolidated.csv` | Raw annual dataset, FY 2000–2025 (26 observations) |
| `Codes.do` | Stata do-file: data transformation, 2SLS (IS and LM), VARX, stability test, impulse response functions |
| `Model.dta` | Stata dataset with all transformed variables and the stored VARX estimates (`varx_policy`) |
| `Report.pdf` | Full project report (methodology, assumptions, results, limitations, appendix with code) |
| `Article_1.docx` | Article version of the study |
| `Equations.jpg` | Rendered equations of the empirical model |

---

## Data

Annual data, FY 2000 to FY 2025.

| Variable | Description | Unit | Source |
|---|---|---|---|
| `REALGDP` | Real Gross Domestic Product (quarterly series summed to Indian financial years) | INR billions | Bloomberg |
| `GOVEXP` | Government expenditure (nominal) | INR crore | Reserve Bank of India |
| `M3` | Broad money supply (nominal) | INR | Reserve Bank of India |
| `REPO` | Repo rate | % | Centre for Monitoring Indian Economy (CMIE) |
| `OPEC` | OPEC price of a barrel (quarterly/monthly series averaged to financial years) | INR | Bloomberg |
| `INFLATIONINDEX` | Consumer price index (annual average), used as deflator | Index | Reserve Bank of India |
| `INFLATIONRATE` | Inflation (GDP deflator, annual %) | % | World Bank |

### Transformations

| Prefix / variable | Definition |
|---|---|
| `REALGOVEXP`, `REALM3`, `REALOPEC` | Nominal value ÷ `INFLATIONINDEX` |
| `REALREPO` | `REPO` − `INFLATIONRATE` |
| `log_` | Natural log of the real variable (not applied to `REALREPO`) |
| `dlog_` | First difference of the log variable |
| `pch_` | Growth rate: `dlog_` × 100 (for `REALREPO`, the first difference of the real rate) |
| `L1_pch_` | First lag of the `pch_` variable |

An ADF test (`dfuller`) is run on the `pch_` variables to check stationarity.

---

## Empirical Model

### Step 1: IS and LM frameworks (2SLS)

Each policy variable is instrumented with its own first lag, to isolate variation driven by past policy decisions rather than contemporaneous output or money demand.

**Equation (1): IS framework**

```math
\text{pch\_REALGDP}_t = \alpha_0 + \alpha_1\,\text{pch\_REALGOVEXP}^{\text{Instrumented}}_t + \alpha_2\,\text{pch\_REALOPEC}_t + \epsilon_{IS}
```

**Equation (2): LM framework**

```math
\text{pch\_REALM3}_t = \beta_0 + \beta_1\,\text{pch\_REALREPO}^{\text{Instrumented}}_t + \beta_2\,\text{pch\_REALOPEC}_t + \epsilon_{LM}
```

### Step 2: VARX

**Equation (3): general form**

```math
\mathbf{Y}_t = \mathbf{C} + \mathbf{A}_1\mathbf{Y}_{t-1} + \mathbf{A}_2\mathbf{Y}_{t-2} + \mathbf{B}_0\mathbf{X}_t + \mathbf{e}_t
```

where

```math
\mathbf{Y}_t = \begin{bmatrix} \text{pch\_REALGDP}_t \\ \text{pch\_REALGOVEXP}_t \\ \text{pch\_REALREPO}_t \end{bmatrix}
\qquad \text{and} \qquad
\mathbf{X}_t = \begin{bmatrix} \text{pch\_REALOPEC}_t \\ \text{L1\_pch\_REALOPEC}_t \end{bmatrix}
```

- **Endogenous (Y):** `pch_REALGDP`, `pch_REALGOVEXP`, `pch_REALREPO`
- **Exogenous (X):** `pch_REALOPEC` and its first lag
- **Lag length:** 2 (selected by AIC)
- **Diagnostics and outputs:** eigenvalue stability check (`varstable`), Granger causality (`vargranger`), and impulse response functions (24-step horizon)

The equations are also rendered in `Equations.jpg`.

---

## Key Results

### 2SLS: IS framework (N = 24)

| Variable | Coefficient | Std. err. | p-value |
|---|---|---|---|
| `pch_REALGOVEXP` (instrumented) | −0.276 | 0.234 | 0.239 |
| `pch_REALOPEC` | 0.037 | 0.017 | 0.035 |

Government expenditure growth has no statistically significant effect on current-year GDP growth. Oil price growth has a small, statistically significant positive coefficient.

### 2SLS: LM framework (N = 24)

| Variable | Coefficient | Std. err. | p-value |
|---|---|---|---|
| `pch_REALREPO` (instrumented) | 0.456 | 2.035 | 0.823 |
| `pch_REALOPEC` | 0.016 | 0.049 | 0.753 |

Neither the real repo rate nor OPEC prices are statistically significant predictors of real M3 growth.

### VARX (N = 23, FY 2003–2025)

- The system is **stable** (all eigenvalues lie inside the unit circle).
- Past GDP growth positively predicts government expenditure growth, which is suggestive of **pro-cyclical fiscal policy**.
- Impulse responses of GDP growth to fiscal and repo rate shocks are short-lived and imprecisely estimated (wide confidence bands). See `Report.pdf`, Figures 6 and 7.

### Conclusion

Conventional fiscal and monetary policy shocks show **weak, statistically limited dynamic effects** on India's GDP growth in the short to medium run at annual frequency. The authors suggest that sustained growth depends more on structural and supply-side reforms: the quality and efficiency of capital expenditure, and a healthier, more formal financial sector that improves monetary transmission.

---

## How to Reproduce

**Requirements:** Stata 19 (the do-file declares `version 19`).

1. Clone the repository.
2. Open `Codes.do` and update the `use` line near the top so it points to `Data_Consolidated.csv` on your machine. The line currently contains an absolute Windows path. Because `use` cannot read a `.csv`, a relative-path version would be:
   ```stata
   import delimited "Data_Consolidated.csv", clear
   ```
3. Run the do-file. It will:
   - build the real, log, differenced, growth-rate, and lagged variables;
   - run ADF stationarity tests;
   - estimate the IS and LM 2SLS regressions and plot the series;
   - select the lag order (`varsoc`), estimate the VARX, run stability and Granger tests, and produce impulse response graphs.

Alternatively, open `Model.dta` to inspect the fully transformed dataset and the stored VARX estimates without re-running the transformations.

---

## Limitations and Future Directions

- **Data frequency:** annual data with only about 25 observations limits statistical power and misses high-frequency policy transmission.
- **Linearity:** the VAR framework is linear and may not capture structural breaks such as demonetisation or the pandemic.
- **Future work:** Threshold VAR or Markov-Switching VAR to allow state-dependent policy effects, and disaggregated fiscal data (capital vs. revenue expenditure).

---

## Authors

Project for **ECO511: Intermediate Macroeconomics** (M.S. Economics 2025–27), Amrut Mody School of Management, **Ahmedabad University**, Monsoon Semester 2025. Course instructor: Prof. Rahul Rao.

- Anagha VB
- S Smriti
- Srijayalakshmi Venkatesh
- Ira Narain

## Data Sources and References

- Bloomberg L.P. (2025). Real GDP of India; OPEC price of a barrel.
- Centre for Monitoring Indian Economy (2025). Repo rate statistics.
- Reserve Bank of India (2025). Consumer price index; major heads of expenditure of the Central Government; reserve money.
- World Bank (2025). Inflation, GDP deflator (annual %), India.
- r-econometrics (2018). [An introduction to vector autoregression (VAR)](https://www.r-econometrics.com/timeseries/varintro/).
