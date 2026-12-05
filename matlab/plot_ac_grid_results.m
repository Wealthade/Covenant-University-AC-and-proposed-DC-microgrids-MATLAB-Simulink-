% =========================================================================
% POST-PROCESSING OF THE AC GRID SIMULATION (Appendix D, "AC GRID")
% Run after the Simulink AC model; expects the simulation output `out`
% with the logged signal  out.voltage_at_PH  (columns 1:3 = Sports Complex
% phases A-B-C, columns 4:6 = Chapel powerhouse).  Solver step: 1e-4 s.
% Run the script once per scenario (steady state / SLG fault / 3-phase fault)
% and edit the figure titles accordingly.
% =========================================================================
Ts = 1e-4;
time = (0:size(out.voltage_at_PH,1)-1) * Ts;

V_SC   = out.voltage_at_PH(:,1:3);   % Sports Complex (PH1)
V_CHAP = out.voltage_at_PH(:,4:6);   % Chapel Powerhouse (PH2)

% Voltage magnitude (RMS-like approximation)
Vmag_SC   = sqrt(sum(V_SC.^2,2))   / sqrt(3);
Vmag_CHAP = sqrt(sum(V_CHAP.^2,2)) / sqrt(3);

%% 1) Steady state
figure;
subplot(2,1,1); plot(time, Vmag_SC, 'r');
xlabel('Time (s)'); ylabel('Voltage Magnitude (V)');
title('Voltage Stability at SPORTS COMPLEX AT STEADY STATE (PH1)'); grid on;
subplot(2,1,2); plot(time, Vmag_CHAP, 'g');
xlabel('Time (s)'); ylabel('Voltage Magnitude (V)');
title('Voltage Stability at CHAPEL POWERHOUSE A (PH2)'); grid on;

%% 2) Single-line-to-ground fault (phase A), applied 2.0 s - 2.2 s
figure('Name','VOLTAGE STABILITY UNDER S_L FAULT','NumberTitle','off');
subplot(2,1,1); plot(time, Vmag_SC, 'r');
xlabel('Time (s)'); ylabel('|V| (V)');
title('Voltage Stability at SPORTS COMPLEX AT S_L FAULT'); grid on;
subplot(2,1,2); plot(time, Vmag_CHAP, 'g');
xlabel('Time (s)'); ylabel('|V| (V)');
title('Voltage Stability at CHAPEL POWERHOUSE AT S_L FAULT'); grid on;

%% 3) Three-phase fault (A-B-C), applied 2.0 s - 2.2 s
figure('Name','VOLTAGE STABILITY UNDER THREE PHASE FAULT','NumberTitle','off');
subplot(2,1,1); plot(time, Vmag_SC, 'r');
xlabel('Time (s)'); ylabel('|V| (V)');
title('Voltage Stability at SPORTS COMPLEX AT THREE PHASE FAULT'); grid on;
subplot(2,1,2); plot(time, Vmag_CHAP, 'g');
xlabel('Time (s)'); ylabel('|V| (V)');
title('Voltage Stability at CHAPEL POWERHOUSE AT THREE PHASE FAULT'); grid on;
