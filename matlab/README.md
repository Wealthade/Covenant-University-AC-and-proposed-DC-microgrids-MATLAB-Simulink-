# MATLAB code

| File | Where it runs | Thesis ref. | Purpose |
|---|---|---|---|
| `mppt_incremental_conductance.m` | MATLAB Function block in the PV control subsystem | Appendix A, Fig. 3.26/3.28 | Incremental-conductance MPPT, outputs the PV voltage reference |
| `SOC_Controlled_Duty.m` | MATLAB Function block in the BMS | Appendix B, Fig. 3.32 | Gates battery charge/discharge duty by SOC limits (20 %–95 %) |
| `central_control.m` | MATLAB Function block, central control | Appendix C, Fig. 3.38 | PV > Battery > Grid energy-management logic |
| `plot_ac_grid_results.m` | MATLAB script (post-processing) | Appendix D | Voltage plots of the AC grid (steady state, SLG, 3-phase fault) |
| `plot_dc_grid_results.m` | MATLAB script (post-processing) | Appendix D | Voltage plots of the DC grid (steady state, SLG, 3-phase fault) |
| `sizing_calculations.m` | MATLAB script | Eq. 3.1 – 3.11 | Reproduces the component-sizing results |

The first three are **Simulink MATLAB Function blocks** (they only make sense inside the model).
The `plot_*` scripts expect the `out` variable produced by a Simulink run
(`out.voltage_at_PH`, `out.voltage_at_chapel`, `out.voltage_at_sportscomplex`).
`sizing_calculations.m` is standalone: run it to print the panel count, battery size, converter ratings and land area.
