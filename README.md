# Quarterly-Projection-Model-QPM
# CEMAC-QPM — A Multi-Country Semi-Structural Model for Monetary Policy in Central Africa

![MATLAB](https://img.shields.io/badge/MATLAB-R2019%2B-orange)
![RISE toolbox](https://img.shields.io/badge/solver-RISE%20toolbox-blue)
![Region](https://img.shields.io/badge/region-CEMAC-green)
![Status](https://img.shields.io/badge/status-research%20archive-lightgrey)

A Quarterly Projection Model (QPM) for the six member states of the **Central African Economic and Monetary Community (CEMAC)**: Cameroon, Central African Republic, Congo, Gabon, Equatorial Guinea and Chad. It links country-level oil and non-oil economies, fiscal policy and public debt to a single regional monetary policy, under a fixed euro peg, and is used to simulate policy-rate (TIAO) scenarios and counterfactuals.

📐 **Full equation list:** [`docs/MODEL.md`](docs/MODEL.md)

---

## Why this model

Standard QPMs are built for single-country inflation-targeting central banks. The CEMAC needs something different:

- **One central bank, six fiscal authorities.** The regional rate reacts to GDP-weighted aggregates, while each country keeps its own fiscal rule, debt dynamics and risk premium.
- **Two objectives.** The policy rule responds to inflation *and* to the reserve coverage of the currency (months of imports), the external anchor of the CFA franc peg.
- **Oil dependence.** Headline GDP splits into oil and non-oil sectors; oil prices and the XAF/USD rate drive fiscal revenue, spending trends, debt and reserves.
- **Regional spillovers.** A trade block transmits output gaps across member states through bilateral export weights.

## Model at a glance

```
            ┌──────────────────── FOREIGN ─────────────────────┐
            │ foreign output gap · inflation · interest rate   │
            │ oil price · EUR/USD · XAF/EUR · food prices      │
            └──────────────┬───────────────────────────────────┘
                           ▼
 ┌─────────── COUNTRY BLOCK (×6: CMR CAR CNG GAB GEQ TCD) ───────────┐
 │ IS curve (non-oil gap) · potential growth · oil GDP & production  │
 │ Phillips curve · fiscal rule · spending trend · public debt       │
 │ real exchange rate · sovereign risk premium · real rates          │
 └──────────────┬──────────────────────────────▲─────────────────────┘
                ▼                              │
 ┌──────── CENTRAL BANK (BEAC) ────────┐   ┌───┴──── TRADE ─────────┐
 │ CEMAC aggregates (GDP weights)      │   │ intra-CEMAC demand via │
 │ policy rule: inflation + reserves   │   │ bilateral export shares│
 │ reserves in months of imports       │   └────────────────────────┘
 └─────────────────────────────────────┘
```

## Repository structure

```
cemac-qpm/
├── README.md
├── docs/
│   └── MODEL.md                              # equations, block by block
├── model/
│   └── CEMAC_GLOBAL_dsge_listing.pdf         # full RISE model file (version C3)
├── simulations/
│   ├── TUT23_COUNTERFACTUAL.m                # counterfactual scenarios script
│   └── TUT23_COUNTERFACTUAL_listing.pdf      # original printed listing
├── notes/
│   ├── policy_rate_hike_simulations_FR.docx  # TIAO hike scenarios (French)
│   └── counterfactual_policy_rate_analysis_FR.docx
├── figures/
├── CITATION.cff
└── .gitignore
```

## Applications

### 1. Policy-rate hike scenarios (2022Q3)

Three tightening paths were compared with an unchanged-policy baseline (TIAO at 4%): +25 bp, +50 bp and +75 bp.

| Annual average inflation (%) | 2023Q2 | 2023Q4 |
|---|---:|---:|
| S0 — Status quo | 5.5 | 3.6 |
| S1 — +25 bp | 4.6 | 2.9 |
| S2 — +50 bp | 4.7 | 2.8 |
| S3 — +75 bp | 4.2 | 2.5 |

Tightening starts to bite on inflation about three quarters after the hike, with a larger effect for larger moves, while the growth cost stays small. A central-bank loss function weighting inflation and external stability was used to rank the scenarios, and +50 bp was recommended as the balance between effectiveness and aggressiveness.

<p align="center"><img src="figures/rate_hike_scenarios_table.png" width="650" alt="Central values of the TIAO scenarios"></p>
<p align="center"><img src="figures/loss_function_rate_hikes.png" width="850" alt="Inverse cumulative loss functions under three weightings"></p>

### 2. Counterfactual analysis

`simulations/TUT23_COUNTERFACTUAL.m` replays the Kalman-smoothed shocks and re-simulates history under alternative policies:

| Scenario | Condition imposed |
|---|---|
| `neutral_policy` | TIAO frozen at its pre-tightening level |
| `fiscal_cons` | Observed TIAO, public-spending growth 1 pp lower in every country |
| `fiscal_credibility` | Observed TIAO, sovereign risk premia 0.5–1 pp lower |

Outputs include the interbank rate, Treasury-bill rates by country, output gaps, debt and the inflation gap between neutral and actual policy.

<p align="center"><img src="figures/tbill_rates_counterfactual.png" width="750" alt="T-bill rates by country, observed vs counterfactual"></p>

## How to run

1. Install MATLAB and the [RISE toolbox](https://github.com/jmaih/RISE_toolbox), then run `rise_startup()`.
2. Place the model file `CEMAC_GLOBAL.dsge` and the data/filter files (`TUT14_CEMAC_GLOBAL_DATA.mat`, `TUT22_FILTER.mat`) in the working folder.
3. Run `simulations/TUT23_COUNTERFACTUAL.m` section by section.

> The data and estimated filter files are **not** included in this repository. The model code is provided as a PDF listing for reference.

## Résumé (français)

Modèle semi-structurel multi-pays (type QPM) pour les six pays de la CEMAC, développé sous MATLAB avec la boîte à outils RISE. Il relie les secteurs pétrolier et non pétrolier, la politique budgétaire et la dette publique de chaque pays à une politique monétaire commune dont la règle réagit à l'inflation et au taux de couverture extérieure (réserves en mois d'importations). Il sert à simuler des trajectoires du TIAO et des analyses contrefactuelles. Les notes d'analyse en français se trouvent dans `notes/`.

## Author

**Frédéric Bomba Mbida** — Financial economist, MA in International Political Economy and Development (Fordham University).

## Disclaimer

This repository is shared for research and educational purposes. The views and results are those of the author and do not necessarily represent the views of any institution. Data are not distributed.

## Citation

See [`CITATION.cff`](CITATION.cff), or use GitHub's **"Cite this repository"** button.
