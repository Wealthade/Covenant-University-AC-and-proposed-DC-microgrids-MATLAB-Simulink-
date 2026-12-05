% =========================================================================
% COMPONENT SIZING - Equations 3.1 to 3.11 of the thesis (Section 3.6.2)
% Re-implemented from the report equations so the numbers can be reproduced.
% =========================================================================
clear; clc;

%% Inputs
E_year_MWh = 7787.88;                  % annual consumption (Table 3.5 sums)
E_load     = E_year_MWh*1e6/365;       % Wh/day  -> 21 336 657.53
P_pv = 450;  H_sun = 5;  eta_sys = 0.85;  k_safety = 1.25;
D_aut = 3;   DOD = 0.8;  eta_batt = 0.9;  E_cabinet = 250e3;   % Wh
Voc = 52.9;  Isc = 10.74; n_series = 8;   TCF = 1.2;
T_chg = 4;                              % h to fully charge/discharge
A_panel = 1.762*1.134;                  % m^2

%% Eq 3.1  DC-bus voltage
V_bus = 415*sqrt(2);                    % 586.9 V -> 600 V chosen

%% Eq 3.2  Number of PV panels
N_pv = ceil(E_load*k_safety/(P_pv*H_sun*eta_sys));          % 13 946

%% Eq 3.3 / 3.4  Battery
E_batt = E_load*D_aut/(DOD*eta_batt);                       % 88.9 MWh
N_batt = ceil(E_batt/E_cabinet);                            % 356 cabinets

%% Eq 3.5 / 3.6  MPPT string limits
Voc_string = Voc*n_series;                                  % 423.2 V
V_mppt_max = Voc_string*TCF;                                % 507.84 V
N_strings  = N_pv/n_series;                                 % ~1 744
I_sc_total = Isc*round(N_strings)*1.25;                     % ~23 413 A

%% Eq 3.7 / 3.8  Inverter and rectifier
P_avg_kW = E_load/(1000*24);
P_inv  = P_avg_kW*1.25;                                     % 1 111.28 kW
P_rect = P_avg_kW*1.2;                                      % 1 066.83 kW

%% Eq 3.9 / 3.10  Bidirectional DC-DC converter
P_bdc = E_batt/T_chg;                                       % 22.2 MW (in W)

%% Eq 3.11  Solar-farm area (5 % buffer)
A_farm = A_panel*N_pv*1.05;                                 % ~29 259 m^2

fprintf('Daily load      : %.2f Wh/day\n', E_load);
fprintf('DC bus (peak)   : %.1f V\n', V_bus);
fprintf('PV panels       : %d\n', N_pv);
fprintf('Battery         : %.1f MWh = %d cabinets\n', E_batt/1e6, N_batt);
fprintf('MPPT string Voc : %.1f V (limit %.2f V)\n', Voc_string, V_mppt_max);
fprintf('Inverter        : %.2f kW\n', P_inv);
fprintf('Rectifier       : %.2f kW\n', P_rect);
fprintf('Bidirectional DC-DC: %.1f MW\n', P_bdc/1e6);
fprintf('Farm area       : %.0f m^2 (%.1f ha)\n', A_farm, A_farm/1e4);
