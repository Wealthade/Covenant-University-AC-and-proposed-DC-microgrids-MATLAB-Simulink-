# Comparative Modelling and Analysis of Covenant University's AC and Proposed DC Microgrids using MATLAB/Simulink

![MATLAB](https://img.shields.io/badge/MATLAB-Simulink-orange)
![Simscape](https://img.shields.io/badge/Simscape-Electrical-blue)
![Topic](https://img.shields.io/badge/topic-DC%20microgrid%20%7C%20solar%20PV%20%7C%20BESS-green)

> **B.Eng. final-year project** – Electrical & Electronics Engineering, Covenant University, Ota, Nigeria (June 2025)
> **Author:** Adesola Deborah Adebowale  |  **Supervisor:** Prof. Ayoade F. Agbetuyi

The project models the **existing AC power network of Covenant University**, then designs, sizes and simulates a **solar-PV + battery, 600 V DC microgrid** (with utility-grid backup) for the same campus, and compares the two under **normal operation and fault conditions**. A small 12 V hardware prototype demonstrates the DC-microgrid concept.

---

## At a glance

| | AC microgrid (existing) | DC microgrid (proposed) |
|---|---|---|
| Steady-state voltage, Sports Complex | 404.36 V | 413.05 V |
| Steady-state voltage, Chapel | 402.85 V | 411.21 V |
| Deviation from 415 V nominal | ≈ −2.6 % to −2.9 %\* | −0.48 % to −0.91 % |
| Single-line-to-ground fault (phase A) | sag to ≈ 350 V, ≈ 0.3 s recovery, overshoot | sag to < 250 V, < 0.3 s recovery, no overshoot |
| Three-phase fault | collapse to ≈ 0 V, ≈ 0.4 s recovery with overshoot | collapse to ≈ 0 V, 0.2–0.3 s recovery, practically no overshoot |
| Renewable integration | none in the model (gas turbine source) | PV + Li-ion storage + grid backup |

\*The thesis table lists −2.46 % to −2.96 %; recomputing from the measured voltages gives −2.56 % and −2.93 %.

**Take-away:** the DC design regulates voltage more tightly and recovers faster and cleaner after faults, but its inverter-fed output sags *deeper* during an unbalanced (SLG) fault – an honest trade-off discussed in [Results](#7-results-and-discussion).

---

## Table of contents

1. [Motivation and problem statement](#1-motivation-and-problem-statement)
2. [Aim, objectives and methodology](#2-aim-objectives-and-methodology)
3. [Background and literature gap](#3-background-and-literature-gap)
4. [Case study and input data](#4-case-study-and-input-data)
5. [Step 1 – Modelling the existing AC microgrid](#5-step-1--modelling-the-existing-ac-microgrid)
6. [Step 2 – Designing the proposed DC microgrid](#6-step-2--designing-the-proposed-dc-microgrid)
   - [6.1 Architecture](#61-architecture) · [6.2 Component selection](#62-component-selection) · [6.3 Sizing](#63-sizing-the-system) · [6.4 Simulink model](#64-simulink-model-of-the-dc-microgrid-chapel-zone)
   - [6.5 **Control strategies (primary / secondary / supervisory)**](#65-control-strategies)
7. [Results and discussion](#7-results-and-discussion)
8. [Step 3 – Hardware prototype](#8-step-3--hardware-prototype)
9. [Conclusions, limitations and future work](#9-conclusions-limitations-and-future-work)
10. [Repository structure and how to use it](#10-repository-structure-and-how-to-use-it)
11. [Skills demonstrated](#11-skills-demonstrated)

---

## 1. Motivation and problem statement

*(Thesis Chapter 1)*

- Covenant University relies on a **6 MW gas turbine and ~18 diesel generators**, which means high fuel cost, emissions and synchronisation problems between dissimilar generators.
- The AC infrastructure suffers from distribution losses, reactive-power effects and **difficulty integrating solar PV**.
- Nigeria has a large solar resource (≈ 5.5 kWh/m²/day nationally; **4.60 kWh/m²/day** measured for the campus site), but grid supply is unreliable and transmission losses are high.
- DC systems remove reactive-power losses, need no frequency synchronisation and connect PV and batteries (both natively DC) with fewer conversion stages.

The project supports **SDG 7 (Affordable and Clean Energy)** and **SDG 13 (Climate Action)**.

## 2. Aim, objectives and methodology

**Aim:** model, simulate and analyse Covenant University's current AC grid and a proposed DC grid for enhanced energy efficiency.

| # | Objective | How it was achieved |
|---|---|---|
| i | Model the existing AC grid | Collected layout, feeder, cable and load data; built the network in Simulink/Simscape Electrical |
| ii | Analyse the AC grid | Voltage stability + SLG and three-phase fault simulations |
| iii | Design a DC grid with renewables | Analytical sizing + Simulink model (PV, boost converter, BESS, grid backup, inverter) |
| iv | Compare AC and DC | Same test scenarios and metrics on both grids |
| v | Build a small prototype | 12 V solar + battery + inverter demonstrator |

<p align="center"><img src="images/fig_1_1_methodology_flowchart.png" width="260" alt="Methodology flowchart"><br><em>Fig. 1.1 – Methodology flowchart</em></p>

**Scope:** performance is judged on **voltage stability** and **fault-condition resilience**. Cost/economic analysis was deliberately out of scope.

## 3. Background and literature gap

*(Thesis Chapter 2)*

- **AC vs DC microgrids** – AC is compatible with existing loads and transformers but brings synchronisation, reactive power and harmonics; DC suits PV, batteries, LED lighting, data centres and EV charging but lacks protection standards.
- **Key DC-microgrid components reviewed:** mono-/poly-crystalline and thin-film PV panels; Li-ion vs lead-acid vs flow batteries; buck, boost and **bidirectional buck-boost** converters; MPPT charge controllers.
- **MPPT choice – Incremental Conductance over Perturb & Observe** (Table 2.1): it decides from the change in conductance rather than power, copes with fast irradiance changes, and oscillates less around the maximum power point.

**Gap addressed.** Previous studies on this campus (HOMER-based hybrid studies) still depended on diesel/gas generation and **did not simulate fault conditions**. Other DC-microgrid papers were off-grid only, ignored faults, or were simulation-only. This project combines a **grid-backed, solar-first DC design**, **fault simulation**, a **campus-specific case study** and a **hardware prototype**.

## 4. Case study and input data

*(Thesis Section 3.3)*

**Site:** Covenant University, Ota, Ogun State (6.6712° N, 3.1576° E) – 10 hostels, 4 colleges, library, chapel, etc.; total peak demand recorded at the substations: **3 165.5 kW** across 7 powerhouses.

### Solar resource
NASA POWER data averaged over 15 years: annual clearness index **0.46**, mean daily radiation **4.60 kWh/m²/day**.

<p align="center"><img src="images/fig_3_2_monthly_ghi_clearness_index.png" width="560"><br><em>Fig. 3.2 – Monthly GHI and clearness index</em></p>

### Wind resource – rejected
Annual mean wind speed is only **3.0 m/s** at 10 m (below the ~3.5 m/s cut-in of typical turbines for most months), so **wind was excluded** and the design is solar-centred.

<p align="center"><img src="images/fig_3_3_monthly_wind_speed.png" width="520"><br><em>Fig. 3.3 – Average monthly wind speed</em></p>

### Load profile
Peak load per powerhouse (kW): CST ≈ 1 100, Hostel ≈ 800, Library ≈ 500, Chapel 380, plus Sports Complex (120), PG School and New Estate. Meter data gave an annual consumption of **7 787.88 MWh** (highest in September, lowest in December during the semester break).

<p align="center">
<img src="images/fig_3_4_load_by_powerhouse.png" width="48%">
<img src="images/fig_3_5_monthly_energy_consumption.png" width="48%"><br>
<em>Fig. 3.4 – Peak load by powerhouse &nbsp;|&nbsp; Fig. 3.5 – Monthly energy consumption (MWh)</em></p>

## 5. Step 1 – Modelling the existing AC microgrid

*(Thesis Section 3.5)* Built with **Simscape Electrical / Specialized Power Systems**, discrete solver, **time step 0.0001 s**.

**Network chain:** 6 MW, 11 kV gas-turbine source → 7.5 MVA 11/33 kV step-up transformer → 33 kV PI-section line → three-phase breakers → 33 kV/415 V step-down transformers → RLC load per powerhouse. Feeder cable lengths and R/L/C parameters came from substation documents (Tables 3.6–3.7). RMS measurement blocks feed a bus creator and scopes.

<p align="center"><img src="images/fig_3_7_generation_transmission_model.png" width="700"><br><em>Fig. 3.7 – Generation and transmission model</em></p>

### Block parameters used (as entered in Simulink)

| Block | Key settings | Figure |
|---|---|---|
| Gas turbine (three-phase source) | 11 kV, 50 Hz, 6 MVA short-circuit level, X/R = 10 | [3.8](images/fig_3_8_gas_turbine_block.png) |
| Step-up transformer | 7.5 MVA, 11 kV / 33 kV | [3.9](images/fig_3_9_stepup_transformer_block.png) |
| 33 kV line (PI section) | R₁ = 0.115, R₀ = 0.580 Ω/km; L₁ = 1.05, L₀ = 2.60 mH/km | [3.10](images/fig_3_10_transmission_line_block.png) |
| Circuit breaker | initially closed, Ron = 0.0001 Ω | [3.11](images/fig_3_11_circuit_breaker_block.png) |
| Step-down transformer | 500 kVA, 33 kV / 415 V | [3.12](images/fig_3_12_stepdown_transformer_block.png) |
| RLC load (Sports Complex) | 415 V, 50 Hz, P = 120 kW | [3.13](images/fig_3_13_rlc_load_block.png) |
| SLG fault | phase A–ground, on at 2 s, off at 2.2 s | [3.14](images/fig_3_14_slg_fault_block.png) |
| Three-phase fault | A–B–C, on at 2 s, off at 2.2 s | [3.15](images/fig_3_15_three_phase_fault_block.png) |

<p align="center"><img src="images/fig_3_16_ac_microgrid_simulink.png" width="780"><br><em>Fig. 3.16 – Covenant University AC microgrid in Simulink</em></p>
<p align="center"><img src="images/fig_3_17_ac_microgrid_fault_scenarios.png" width="780"><br><em>Fig. 3.17 – The same model with fault blocks for the transient scenarios</em></p>

Two powerhouses were monitored – the **Sports Complex** (shortest feeder, 0.284 km, 120 kW) and the **Chapel** (0.117 km feeder, 380 kW) – both at peak load for 5 s.

## 6. Step 2 – Designing the proposed DC microgrid

*(Thesis Section 3.6)*

### 6.1 Architecture

One 600 V DC bus per **zone** (powerhouse). Each zone replicates the same block; a central controller enforces the priority **PV → Battery → Grid**.

<p align="center"><img src="images/fig_3_18_dc_microgrid_architecture.png" width="620"><br><em>Fig. 3.18 – Proposed DC microgrid architecture (one zone)</em></p>

```mermaid
flowchart LR
  PV[Solar PV array] --> BOOST[DC-DC boost + MPPT]
  BOOST --> BUS((600 V DC bus))
  BESS[(Li-ion BESS)] <--> BDC[Bidirectional DC-DC] <--> BUS
  GRID[415 V utility grid] --> RECT[Rectifier + boost] --> BUS
  BUS --> INV[3-phase inverter + LC filter] --> LOAD[415 V AC loads]
```

**Why 600 V?** For a 415 V three-phase AC interface the bus must exceed the peak line-to-line voltage: **415 × √2 = 586.9 V** (Eq. 3.1), so 600 V was chosen.

### 6.2 Component selection

| Component | Selected product | Why |
|---|---|---|
| Solar panel | Trina Solar Vertex S+ 450 W bifacial (22.5 % eff., Vmp 44.6 V, Imp 10.09 A, Voc 52.9 V, Isc 10.74 A) | High efficiency for limited roof area |
| Battery | CATL Ener One LiFePO₄ outdoor BESS, 250 kWh/cabinet | 600 V nominal, modular, bidirectional, copes with tropical heat |
| PV tilt | 11° | Optimal angle for the site (from literature) |
| MPPT charge controller | Victron SmartSolar MPPT RS 450/100 | 450 V input, 100 A, ≈ 99 % efficiency |
| Inverter | Victron Quattro (3-phase hybrid) | 600 V DC in, 415 V three-phase out |
| Rectifier | ABB TLE series | 415 V AC → regulated 600 V DC, 96–98 % efficient |
| Bidirectional DC-DC | Sungrow PCS100 | 500–850 V, suited to PV + BESS + grid |

### 6.3 Sizing the system

Campus-wide analytical sizing (Eq. 3.2–3.11). Reproduce with [`matlab/sizing_calculations.m`](matlab/sizing_calculations.m).

Daily load = 7 787.88 MWh / 365 = **21.34 MWh/day**.

| Quantity | Formula | Result |
|---|---|---|
| PV panels | N = E·1.25 / (P_pv · H_sun · η) with 450 W, 5 h, 0.85 | **13 946 panels** |
| Battery energy | E = E_load · 3 days / (0.8 DoD · 0.9 η) | **88.9 MWh** → **356 cabinets** |
| MPPT string | 8 panels in series → Voc = 423.2 V (< 450 V; ×1.2 = 507.8 V) | 1 744 parallel strings |
| Inverter | P ≥ (E/24 h) · 1.25 | **1 111 kW** |
| Rectifier | P ≥ (E/24 h) · 1.2 | **1 067 kW** |
| Bidirectional DC-DC | P = E_batt / 4 h | **22.2 MW** |
| PV farm area | panel area 1.998 m² × N × 1.05 | **≈ 29 259 m² (2.9 ha)** |

The campus totals are then split **zone by zone**. For the simulation, each zone's PV array was sized to **peak load + 10 %**: **420 kWp for the Chapel (380 kW)** and **150 kWp for the Sports Complex (120 kW)**.

Boost-converter passives follow L = V_in·D / (f_s·ΔI_L) and C = I_out·D / (f_s·ΔV_out) at **f_s = 10 kHz** (Eq. 3.12–3.13).

### 6.4 Simulink model of the DC microgrid (Chapel zone)

#### A. PV array
Chapel array: **85 parallel strings × 11 series modules** of the 450 W panel (Fig. 3.19).

<p align="center"><img src="images/fig_3_19_pv_array_parameters.png" width="560"><br><em>Fig. 3.19 – PV array block parameters (Chapel)</em></p>

A 24-point irradiance/temperature day profile (Table 3.10; 24 s of simulation ≙ 24 h; peak 800 W/m², 33 °C) drives the array.

<p align="center"><img src="images/fig_3_20_irradiance_profile.png" width="520"><br><em>Fig. 3.20 – Irradiance profile</em></p>

**Temperature and irradiance behave differently**: at 1 000 W/m² the array delivers 410.8 kW at 33 °C but ≈ 420 kW at 25 °C – temperature mainly changes **voltage**, irradiance mainly changes **current**.

<p align="center">
<img src="images/fig_3_21_mpp_1000w_33c.png" width="48%">
<img src="images/fig_3_22_mpp_1000w_25c.png" width="48%"><br>
<em>Fig. 3.21 – MPP at 1000 W/m², 33 °C (410.8 kW, 479 V) &nbsp;|&nbsp; Fig. 3.22 – MPP at 1000 W/m², 25 °C (≈ 420 kW)</em></p>

Because the PV array peaks near **479 V** and the bus is **600 V**, a boost converter is required. Over the day, the PV output follows the irradiance profile:

<p align="center">
<img src="images/fig_3_23_pv_voltage.png" width="32%">
<img src="images/fig_3_24_pv_current.png" width="32%">
<img src="images/fig_3_25_pv_power.png" width="32%"><br>
<em>Fig. 3.23 – V_PV (≈ 478 V peak) · Fig. 3.24 – I_PV (≈ 690 A peak) · Fig. 3.25 – P_PV (≈ 330 kW peak)</em></p>

> Key insight: at 800 W/m² the array tops out around **330 kW, below the Chapel's 380 kW peak**, so PV alone cannot carry the load – hence the battery and grid backup.

#### B. PV converter and MPPT control
<p align="center"><img src="images/fig_3_27_pv_boost_converter_model.png" width="700"><br><em>Fig. 3.27 – PV array and DC-DC boost converter (sets up the DC bus)</em></p>
<p align="center"><img src="images/fig_3_28_pv_control_block.png" width="700"><br><em>Fig. 3.28 – PV control block</em></p>

#### C. Battery energy storage system (BESS) and BMS
Li-ion battery, **600 V nominal, 3-day autonomy, 80 % DoD**, initial SOC 100 % (Fig. 3.29). It connects to the bus through a **bidirectional DC-DC converter** made of two IGBTs driven by duty signals `S_P` (charge) and `S_N` (discharge) from two PWM generators (Fig. 3.31). In the 24 s run the SOC falls slowly from 100 % because the PV cannot supply the load alone (Fig. 3.30).

<p align="center">
<img src="images/fig_3_29_battery_parameters.png" width="30%">
<img src="images/fig_3_30_battery_soc.png" width="30%">
<img src="images/fig_3_31_bess_model.png" width="30%"><br>
<em>Fig. 3.29 – Battery parameters · Fig. 3.30 – SOC · Fig. 3.31 – BESS model</em></p>
<p align="center"><img src="images/fig_3_32_bms_model.png" width="640"><br><em>Fig. 3.32 – Battery management system (BMS) model</em></p>

#### D. Grid backup
The 415 V utility supply is rectified by a thyristor full-bridge (≈ **569 V** DC), then **boosted to 600 V** with a closed-loop boost stage in the simulation. (With the recommended ABB rectifier this extra boost would not be needed – it is a simulation convenience.) A circuit breaker connects it to the bus when commanded by the central controller.

<p align="center">
<img src="images/fig_3_33_grid_backup_block.png" width="48%">
<img src="images/fig_3_34_rectifier_circuit.png" width="48%"><br>
<img src="images/fig_3_35_boost_circuit_grid_backup.png" width="48%">
<img src="images/fig_3_36_grid_backup_control.png" width="48%"><br>
<em>Fig. 3.33 – Grid-backup block · 3.34 – Rectifier · 3.35 – Boost stage · 3.36 – Control circuit</em></p>
<p align="center"><img src="images/fig_3_37_rectified_vs_boosted_voltage.png" width="520"><br><em>Fig. 3.37 – Rectified (≈ 569 V) vs boosted (600 V) grid voltage</em></p>

#### E. Central control logic and the DC bus
A MATLAB Function block monitors **bus voltage and battery SOC** and enables the battery or the grid backup (details in [6.5](#65-control-strategies)). The bus holds **≈ 600 V** after the start-up transient.

<p align="center">
<img src="images/fig_3_38_central_control_model.png" width="60%"><br>
<img src="images/fig_3_39_dc_bus_voltage.png" width="45%"><br>
<em>Fig. 3.38 – Central control model · Fig. 3.39 – DC-bus voltage over the 24 s (24 h) run</em></p>

#### F. Inverter
A **three-phase voltage-source inverter** (six IGBTs in a bridge) converts 600 V DC to **415 V, 50 Hz** three-phase AC using **sine-triangle PWM** (three sine references vs a sawtooth carrier, six gate signals) and an **LC output filter**.

<p align="center">
<img src="images/fig_3_40_inverter_on_dc_bus.png" width="30%">
<img src="images/fig_3_41_inverter_to_load.png" width="30%">
<img src="images/fig_3_42_pwm_signal_generation.png" width="30%"><br>
<em>Fig. 3.40 – Inverter on DC bus · 3.41 – Inverter to load · 3.42 – PWM signal generation</em></p>

#### G. Complete zone model
<p align="center"><img src="images/fig_3_43_full_dc_grid_chapel_zone.png" width="780"><br><em>Fig. 3.43 – Entire DC grid for the Chapel zone (the same structure is replicated for other zones, e.g. the Sports Complex)</em></p>

### 6.5 Control strategies

The thesis describes the controllers individually. Organised in the usual **hierarchical microgrid-control** vocabulary, the design has the layers below. *(The primary/secondary labels are an interpretation of the implemented controllers, not wording taken from the thesis.)*

| Level | What it does | Implemented as | Code / figure |
|---|---|---|---|
| **Primary (local, fast)** – PV converter | Extracts max power from the PV array (**Incremental Conductance MPPT**) and regulates the PV voltage | MATLAB Function → voltage reference → **PI controller** → **PWM** → IGBT of boost converter (10 kHz) | [`mppt_incremental_conductance.m`](matlab/mppt_incremental_conductance.m) · Fig. 3.26/3.28 |
| **Primary** – battery converter | Charges/discharges the BESS through the bidirectional DC-DC converter | Two PWM generators → duty signals `S_P` / `S_N` | Fig. 3.31 |
| **Primary** – grid-backup converter | Lifts the rectified ≈ 569 V to the 600 V bus | Closed-loop boost converter with PWM | Fig. 3.35/3.36 |
| **Primary** – inverter | Produces 415 V / 50 Hz AC from the bus | **Sine-triangle PWM** + LC filter | Fig. 3.40–3.42 |
| **Secondary (local protection/supervision)** – BMS | Keeps the battery in a safe SOC window: **no charging above 95 %, no discharging below 20 %**; only acts when enabled by central control | MATLAB Function | [`SOC_Controlled_Duty.m`](matlab/SOC_Controlled_Duty.m) · Fig. 3.32 |
| **Central / energy-management layer** | Chooses the power source by priority **PV > Battery > Grid** from bus voltage and SOC | MATLAB Function enabling battery and grid-backup breaker | [`central_control.m`](matlab/central_control.m) · Fig. 3.38 |
| **Tertiary / advanced EMS** | AI-based load prediction, fault anticipation, priority dispatch | **Not implemented** – listed as future work | Thesis §5.3 |

#### Incremental-conductance MPPT (primary control)

At the maximum power point **dP/dV = 0**, which is equivalent to **dI/dV = −I/V**. The algorithm compares the measured incremental conductance with the instantaneous conductance every step:

```mermaid
flowchart TD
  A[Read V_pv, I_pv] --> B{I_pv < 0.01 A?}
  B -- yes night --> C[V_ref = 0, reset state]
  B -- no --> D[dI/dV from last sample]
  D --> E{dI/dV = -I/V ?}
  E -- yes --> F[Hold V_ref: at MPP]
  E -- "dI/dV > -I/V" --> G[V_ref + 0.5 V: left of MPP]
  E -- "dI/dV < -I/V" --> H[V_ref - 0.5 V: right of MPP]
  F --> I[Clamp 0 to 600 V]
  G --> I
  H --> I
  I --> J[PI controller -> PWM -> boost IGBT]
```

Design details from the code: step size **0.5 V**, tolerance 1e-3, reference clamped to **0–600 V**, and a guard for the near-zero `ΔV` case. The thesis flowchart (Fig. 3.26, adapted from literature) expresses the same decision as a duty-cycle increase/decrease; the implemented code works on a **voltage reference** that the PI loop then tracks.

#### Central energy-management logic (supervisory)

| Condition | Battery enabled | Grid backup enabled | Meaning |
|---|---|---|---|
| V_bus ≥ 600 V | 0 | 0 | PV is sufficient |
| V_bus < 600 V **and** SOC > 20 % | 1 | 0 | Battery supports the bus |
| V_bus < 600 V **and** SOC ≤ 20 % | 0 | 1 | Battery depleted → grid takes over (`V_low = 590 V` is the threshold named in the code) |

```mermaid
flowchart TD
  S[Measure V_bus and SOC] --> Q1{V_bus >= 600 V?}
  Q1 -- yes --> PV[PV only: battery off, grid off]
  Q1 -- no --> Q2{SOC > 20 %?}
  Q2 -- yes --> BAT[Battery on, grid off]
  Q2 -- no --> GR[Battery off, grid on]
```

Effect: **solar first, battery second, grid last**, which minimises grid dependence and electricity cost.

#### Battery management (secondary)

```matlab
if ~enable_Battery            -> both duties = 0
if duty_battery > 0 && SOC < 95   -> charge  = duty_battery
if duty_battery < 0 && SOC > 20   -> discharge = |duty_battery|
```

Full code: [`matlab/`](matlab/).

## 7. Results and discussion

*(Thesis Chapter 4)* Both grids were tested at **peak load for 5 s**, at the **Sports Complex** and **Chapel**. Faults were applied at **t = 2.0 s** and cleared at **t = 2.2 s**. Post-processing scripts: [`plot_ac_grid_results.m`](matlab/plot_ac_grid_results.m) and [`plot_dc_grid_results.m`](matlab/plot_dc_grid_results.m).

### 7.1 Steady state

**AC grid** – after a start-up transient: **404.36 V** (Sports Complex), **402.85 V** (Chapel); within ±3 % of 415 V, symmetric 120° phases. The drop is due to feeder impedance at maximum load.

<p align="center">
<img src="images/fig_4_1a_ac_steady_sports_waveform.png" width="48%">
<img src="images/fig_4_1b_ac_steady_chapel_waveform.png" width="48%"><br>
<img src="images/fig_4_1c_ac_steady_rms.png" width="60%"><br>
<em>Fig. 4.1 – AC steady-state voltages (top: Sports Complex and Chapel waveforms; bottom: RMS magnitude)</em></p>

**DC grid** (voltage after the inverter) – **413.05 V** (Sports Complex), **411.21 V** (Chapel): within ±1 % of nominal with minimal start-up transient. The small deviation is attributed to the output filter and inverter regulation tolerance.

<p align="center">
<img src="images/fig_4_4a_dc_steady_chapel_waveform.png" width="48%">
<img src="images/fig_4_4b_dc_steady_sports_waveform.png" width="48%"><br>
<img src="images/fig_4_4c_dc_steady_rms.png" width="60%"><br>
<em>Fig. 4.4 – DC-grid steady-state voltages (Chapel and Sports Complex waveforms; RMS values)</em></p>

### 7.2 Single-line-to-ground fault (phase A)

- **AC:** phase-A voltage dips to ≈ **390 V (Sports Complex)** and ≈ **350 V (Chapel)**; recovery in ≈ **0.3 s**, minor damped oscillations.
- **DC:** phase-A voltage falls **below 250 V** at both zones with high-frequency ripple typical of inverter-fed systems; recovery in **just under 0.3 s** with **no overshoot**.

<p align="center">
<img src="images/fig_4_2c_ac_slg_magnitude.png" width="48%">
<img src="images/fig_4_5c_dc_slg_magnitude.png" width="48%"><br>
<em>Fig. 4.2 (AC) vs Fig. 4.5 (DC) – voltage magnitude during the SLG fault</em></p>

<details><summary>Show the phase-voltage waveforms</summary>
<p align="center">
<img src="images/fig_4_2a_ac_slg_waveform_1.png" width="48%">
<img src="images/fig_4_2b_ac_slg_waveform_2.png" width="48%"><br>
<img src="images/fig_4_5a_dc_slg_waveform_1.png" width="48%">
<img src="images/fig_4_5b_dc_slg_waveform_2.png" width="48%"><br>
<em>Top: AC waveforms at the two powerhouses · Bottom: DC-grid waveforms at the two zones</em></p>
</details>

### 7.3 Three-phase fault (A-B-C)

- **AC:** voltage collapses to ≈ 0 V; after clearing, a sharp **overshoot** is followed by settling to ≈ 404 V / 403 V in **0.3–0.4 s**.
- **DC:** voltage also collapses to ≈ 0 V; it returns to ≈ 411–413 V in **0.2–0.3 s** with practically no overshoot.

<p align="center">
<img src="images/fig_4_3c_ac_3ph_magnitude.png" width="48%">
<img src="images/fig_4_6c_dc_3ph_magnitude.png" width="48%"><br>
<em>Fig. 4.3 (AC) vs Fig. 4.6 (DC) – voltage magnitude during the three-phase fault</em></p>

<details><summary>Show the phase-voltage waveforms</summary>
<p align="center">
<img src="images/fig_4_3a_ac_3ph_waveform_1.png" width="48%">
<img src="images/fig_4_3b_ac_3ph_waveform_2.png" width="48%"><br>
<img src="images/fig_4_6a_dc_3ph_waveform_1.png" width="48%">
<img src="images/fig_4_6b_dc_3ph_waveform_2.png" width="48%"></p>
</details>

### 7.4 Comparison (Table 4.1)

| Metric | AC microgrid | DC microgrid |
|---|---|---|
| Steady-state voltage – Sports Complex | 404.36 V | 413.05 V |
| Steady-state voltage – Chapel | 402.85 V | 411.21 V |
| Deviation from 415 V | ≈ −2.6 % to −2.9 % | −0.48 % to −0.91 % |
| SLG fault depth | ≈ 350 V | < 250 V (worse) |
| SLG recovery | ≈ 0.3 s, overshoot | < 0.3 s, no overshoot |
| Three-phase recovery | ≈ 0.4 s, overshoot | 0.2–0.3 s, practically no overshoot |
| Zoning / modularity | not implemented | zone-by-zone, independent |
| Voltage regulation mechanism | reactive-power compensation | inverter PWM + PI control |
| Renewable integration | none | PV + battery + grid backup |

**Reading the results fairly:** the DC microgrid wins on **steady-state regulation, recovery speed and damping**, and it is the only design with renewable integration and zoning. It is **worse on fault depth** (deeper SLG sag), which the thesis attributes to limited fault-ride-through control in the inverter and proposes to improve with deeper control levels. The DC bus also acts through an inverter, so fault current is limited by the converter rather than a stiff source.

## 8. Step 3 – Hardware prototype

*(Thesis Section 3.7)* A **12 V DC-bus** bench model of the same architecture; all parts run at 12 V so no DC-DC converters are needed.

<p align="center">
<img src="images/fig_3_44_prototype_circuit.png" width="48%">
<img src="images/fig_3_45_prototype_photo.png" width="38%"><br>
<em>Fig. 3.44 – Prototype circuit · Fig. 3.45 – Built prototype</em></p>

| Part | Rating | Sizing logic |
|---|---|---|
| Solar panel | 20 W mono-Si, 12 V | load 3 W DC + 10 W AC = 13 W → 2 × 13 = 26 W ideal; 20 W used for cost |
| Charge controller | 20 A PWM | 20 W / 12 V = 1.67 A, oversized for safety/expansion (PWM instead of MPPT at this scale) |
| Battery | 12 V, 7 Ah lead-acid (84 Wh) | ≈ 1 day of PV (20 W × 4 h = 80 Wh); 50 % DoD → 42 Wh → ≈ 3.2 h at 13 W |
| Inverter | 100 W, 12 V DC → 230 V AC | covers 10 W AC load with margin |
| Grid backup | smart battery charger (230 V AC → 12 V) | stands in for the rectifier backup |
| Loads | 3 W DC LED, 10 W AC bulb | represent DC and AC lighting |

**Bill of materials: ₦108 500** (panel ₦20 000, battery ₦20 000, controller ₦25 000, inverter ₦20 000, charger ₦8 000, frame ₦10 000, small parts/cabling).

The prototype validates the **concept and feasibility** (solar → controller → battery → DC and AC loads, with grid-charger backup); it does not reproduce the 600 V MPPT/central-control behaviour.

## 9. Conclusions, limitations and future work

**Achievements:** an AC baseline built from real campus data; a fully sized and simulated DC microgrid with PV, MPPT, Li-ion storage, bidirectional converters, grid backup, zoning and a central PV > Battery > Grid controller; a quantitative AC-vs-DC comparison; and a working prototype.

**Limitations (stated in the thesis):**
- Results are simulation-based; no real-world PV behaviour under fluctuating conditions.
- Only **two zones** (Chapel, Sports Complex) were simulated; the 24-hour day is compressed into **24 s** with an assumed irradiance/temperature profile.
- **No economic analysis**; campus-wide sizing (≈ 14 000 panels, 89 MWh storage, ≈ 2.9 ha) is analytical, not simulated.
- The prototype is 12 V, 20 W, uses lead-acid and PWM control, so it cannot represent large-scale dynamics.
- The DC grid's **SLG fault sag is deeper** than the AC grid's.

**Recommendations / future work:** cost-benefit study and phased deployment; rooftop bifacial PV; N+1 redundancy for batteries and inverters; **smart EMS with AI load prediction and fault anticipation**; improved fault-ride-through control; adding other sources (biomass, fuel cells).

## 10. Repository structure and how to use it

```
.
├── README.md                  <- this file
├── images/                    <- all figures used above (named by thesis figure number)
├── matlab/
│   ├── README.md
│   ├── mppt_incremental_conductance.m   (Appendix A)
│   ├── SOC_Controlled_Duty.m            (Appendix B)
│   ├── central_control.m                (Appendix C)
│   ├── plot_ac_grid_results.m           (Appendix D – AC)
│   ├── plot_dc_grid_results.m           (Appendix D – DC)
│   └── sizing_calculations.m            (Eq. 3.1–3.11)
```

**Using the code:** `sizing_calculations.m` is standalone: run it in MATLAB to print the component sizes. The three controller files (`mppt_incremental_conductance.m`, `SOC_Controlled_Duty.m`, `central_control.m`) are the contents of the Simulink MATLAB Function blocks described in Section 6.5, and the `plot_*` scripts reproduce the voltage plots from a simulation output variable `out`. The Simulink models themselves are not included in this repository.

## 11. Skills demonstrated

Power-system modelling (transformers, PI-section lines, RLC loads, fault analysis) · power electronics (boost, bidirectional buck-boost, rectifier, three-phase inverter, sine-PWM) · control (incremental-conductance MPPT, PI loops, SOC-based BMS, rule-based energy management) · renewable-energy system sizing · MATLAB/Simulink/Simscape · data analysis (NASA POWER solar/wind data, meter statistics) · hardware prototyping · technical writing.

## Citation

> A. D. Adebowale, "Comparative Modelling and Analysis of Covenant University's AC and Proposed DC Microgrids Using MATLAB/Simulink," B.Eng. project report, Dept. of Electrical & Information Engineering, Covenant University, Ota, Nigeria, June 2025. Supervisor: Prof. A. F. Agbetuyi.

*Literature figures (typical AC/DC microgrids, panel structures, converter circuits, satellite map, adapted flowchart) and the Canaanland single-line diagram from the thesis are intentionally not reproduced here; see the full report for those.*
