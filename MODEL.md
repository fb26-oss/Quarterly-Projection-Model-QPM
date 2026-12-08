# Model structure — CEMAC_GLOBAL (version C3)

A multi-country, semi-structural gap model (Quarterly Projection Model family) for the six CEMAC member states, written for the [RISE toolbox](https://github.com/jmaih/RISE_toolbox) in MATLAB. The full source listing is in [`../model/CEMAC_GLOBAL_dsge_listing.pdf`](../model/CEMAC_GLOBAL_dsge_listing.pdf).

All variables are quarterly, in 100 × log or percent. Lower-case Greek/Latin letters with an `ss` subscript are steady-state parameters. Each behavioural equation carries its own shock (written ε).

## Blocks

| Block | Content |
|---|---|
| **Countries** (×6: CMR, CAR, CNG, GAB, GEQ, TCD) | Non-oil output gap and potential, oil GDP and production, Phillips curve, fiscal rule and spending trend, public debt, real exchange rate, risk premium, real interest rates |
| **Central bank** (regional) | GDP-weighted CEMAC aggregates, monetary policy rule (TIAO), international reserves in months of imports |
| **Foreign** | Foreign output gap, inflation and interest rate, oil prices, EUR/USD and XAF/EUR, international food prices |
| **Trade** | Intra-CEMAC foreign demand built from bilateral export weights |

## Country block (country *i*)

**Non-oil output gap (IS curve)**

$$
\hat y_t = a_{10}\hat y_{t-1} + a_{11}\hat y_{t+1} - a_{12}\hat r_t + a_{13}\hat z_{t-1} + a_{14}\Big[(1-\textstyle\sum_j w_{ij})\,\hat y^{*}_t + y^{CEMAC}_{i,t}\Big] + a_{15}\hat g_t + \varepsilon_t
$$

**Potential output**

$$
\bar y_t = \bar y_{t-1} + g^{\bar y}_t + \varepsilon_t,\qquad
g^{\bar y}_t = a_{30}g^{\bar y}_{t-1} + (1-a_{30})\big[(1-a_{31})\,g^{\bar y}_{ss} + a_{31}\Delta\bar g_t\big] + \varepsilon_t
$$

**Oil sector and headline GDP**

$$
y^{oil}_t = y^{oil}_{t-1} + \Delta p^{oil}_t + \varepsilon_t,\qquad
y^{head}_t = s^{oil}_t\,y^{oil}_t + (1-s^{oil}_t)\,y_t
$$

**Phillips curve**

$$
\pi_t = b_{10}\pi_{t-1} + b_{11}\pi_{t+1} + b_{12}\hat y_{t-1} + b_{13}\hat z_{t-1} + b_{14}\pi^{food}_{t-1} + \varepsilon_t
$$

**Fiscal policy rule and structural spending**

$$
\hat g_t = c_{10}\hat g_{t-1} - c_{11}\hat y_{t-1} - c_{12}\Delta d_{t-1} + \varepsilon_t
$$

$$
g^{\bar g}_t = c_{30}g^{\bar g}_{t-1} + (1-\rho^{oil})\,c_{31}\big(g^{\bar y}_{t-1}+\pi_{t-1}\big) + \rho^{oil}c_{32}\big(g^{oil}_{t-1}+\Delta\tilde p^{oil}_{t-1}+\Delta s^{USD}_{t-1}\big) + \varepsilon_t
$$

where $\rho^{oil}$ is the share of oil in fiscal revenue.

**Public debt**

$$
g^{d}_t = cd_{10}\,g^{d}_{t-1} + (1-cd_{10})\Big[g^{G}_t - \rho^{oil}\big(g^{oil}_{t-1}+\Delta\tilde p^{oil}_{t-1}+\Delta s^{USD}_{t-1}\big) - (1-\rho^{oil})\big(g^{y}_{t-1}+\pi_{t-1}\big)\Big] + \varepsilon_t
$$

$$
d_t = d_{t-1} + g^{d}_t + cd_{21}\Delta s^{USD}_t + \varepsilon_t
$$

**Real exchange rate** (euro peg + dollar exposure)

$$
\Delta z_t = d_{30}\big[\Delta s^{EUR}_t + \pi^{*}_t - \pi_t\big] + (1-d_{30})\big[\Delta s^{USD}_t + \pi^{*}_t - \pi_t\big]
$$

**Sovereign risk premium**

$$
prem_t = d_{40}\,prem_{t-1} + (1-d_{40})\big(\bar r_t - (i^{*}_{ss}-\pi^{*}_{ss}) - g^{z}_{ss}\big) - d_{41}(res_t - \overline{res}) + d_{42}\Delta d_t - d_{43}(\bar d - d_t) + \varepsilon_t
$$

**Real interest rates**

$$
r_t = i_t - \pi^{4m}_{t+1},\qquad i^{n}_t = \bar r_t + \bar\pi
$$

$$
\bar r_t = e_{20}\bar r_{t-1} + (1-e_{20})\Big[e_{21}\big(\Delta_4\bar z_{t+1} + i^{*}_t - 4\pi^{*}_t + prem_t\big) + (1-e_{21})\,g^{\bar y,head}_{4,t}\Big] + \varepsilon_t
$$

## Regional block (BEAC)

CEMAC aggregates (output gap, growth, inflation, neutral rate) are GDP-share weighted averages of the six countries; oil aggregates use oil-GDP shares.

**Monetary policy rule (TIAO)**

$$
i_t = e_{10}i_{t-1} + (1-e_{10})\Big[i^{n}_t + e_{11}\big(\pi^{4m}_{t+1}-\bar\pi\big) + e_{12}\hat y_t - e_{13}\big(res_{t+1}-\overline{res}\big)\Big] + \varepsilon_t
$$

The rule reacts to both the internal objective (inflation) and the external objective (reserve coverage), which is specific to a currency board-like arrangement such as the CFA franc peg.

**International reserves (months of imports)**

$$
res_t = res_{t-1} - f_{11}\sum_i sh_i\,(g^{y}_{i,t}+\pi_{i,t}) + f_{12}\Big[\sum_i sh^{oil}_i g^{oil}_{i,t} + \Delta\tilde p^{oil}_t + \Delta s^{USD}_t\Big] + f_{13}\sum_i sh_i\,\Delta d_{i,t} + \varepsilon_t
$$

## Foreign block

$$
\hat y^{*}_t = g_{20}\hat y^{*}_{t-1} + \varepsilon_t,\qquad
\pi^{*}_t = g_{30}\pi^{*}_{t-1} + (1-g_{30})\bar\pi^{*}/4 + \varepsilon_t
$$

$$
p^{oil}_t = p^{oil}_{t-1} + \varepsilon_t,\qquad
s^{USD}_t = s^{EUR}_t + s^{EUR/USD}_t,\qquad
\pi^{food}_t = g_{60}\pi^{food}_{t-1} + \varepsilon_t
$$

## Trade block

$$
y^{CEMAC}_{i,t} = \sum_{j\neq i} w_{ij}\,\hat y_{j,t}
$$

with $w_{ij}$ the weight of partner *j* in the exports of country *i*.

## Observables

Policy rate, reserves (months of imports), and per country: non-oil output gap, potential growth, y-o-y inflation, headline GDP growth, oil share, public spending, public debt. Foreign: output gap, oil price, foreign interest rate, foreign inflation, EUR/USD, food prices.

> **Note.** The simulation script in `simulations/` uses a later model object (`mglobal3`) that also includes an interbank rate (`IINTERBANK`), Treasury-bill rates (`ITBILL_*`) and a bank-lending block (`BLT_*`), which are not in this C3 listing.
