% =========================================================================
% POST-PROCESSING OF THE DC GRID SIMULATION (Appendix D, "DC GRID")
% Expects the simulation output `out` with logged signals
%   out.voltage_at_chapel, out.voltage_at_sportscomplex  (columns 1:3 = A,B,C)
% Solver step: 10e-6 s.
% =========================================================================
Ts = 10e-6;
time = (0:size(out.voltage_at_chapel,1)-1) * Ts;

V_CHAP = out.voltage_at_chapel(:,1:3);          % Chapel
V_SC   = out.voltage_at_sportscomplex(:,1:3);   % Sports Complex

%% 1) Steady state - single RMS value per zone
Vmag1_rms = sqrt(mean(sum(V_CHAP.^2,2)) / 3);
Vmag2_rms = sqrt(mean(sum(V_SC.^2,2))   / 3);
Vmag1_line = Vmag1_rms * ones(size(time));
Vmag2_line = Vmag2_rms * ones(size(time));

figure;
subplot(2,1,1);
plot(time, Vmag1_line, 'r', 'LineWidth', 1.5);
xlabel('Time (s)'); ylabel('RMS Voltage (V)');
title('RMS VOLTAGE AT CHAPEL POWERHOUSE (PH1)'); grid on;
text(time(end)*0.7, Vmag1_rms*1.02, sprintf('RMS = %.2f V', Vmag1_rms), ...
     'FontSize', 10, 'Color', 'r', 'FontWeight', 'bold');
subplot(2,1,2);
plot(time, Vmag2_line, 'g', 'LineWidth', 1.5);
xlabel('Time (s)'); ylabel('RMS Voltage (V)');
title('RMS VOLTAGE AT SPORTS COMPLEX POWERHOUSE (PH2)'); grid on;
text(time(end)*0.7, Vmag2_rms*1.02, sprintf('RMS = %.2f V', Vmag2_rms), ...
     'FontSize', 10, 'Color', 'g', 'FontWeight', 'bold');

%% 2) Fault scenarios (run the model with the SLG, then the 3-phase fault)
Vmag_SC   = sqrt(sum(V_SC.^2,2))   / sqrt(3);
Vmag_CHAP = sqrt(sum(V_CHAP.^2,2)) / sqrt(3);
Va_SC   = V_SC(:,1);     % phase A at Sports Complex (for SLG analysis)
Va_CHAP = V_CHAP(:,1);   % phase A at Chapel

figure('Name','Voltage Magnitude Stability under SLG Fault','NumberTitle','off');
subplot(2,1,1); plot(time, Vmag_SC, 'r');
xlabel('Time (s)'); ylabel('|V| (V)');
title('Voltage Magnitude at SPORTS COMPLEX (SLG Fault on Phase A)'); grid on;
subplot(2,1,2); plot(time, Vmag_CHAP, 'g');
xlabel('Time (s)'); ylabel('|V| (V)');
title('Voltage Magnitude at CHAPEL POWERHOUSE (SLG Fault on Phase A)'); grid on;

figure('Name','Voltage Magnitude Stability under Three-Phase Fault','NumberTitle','off');
subplot(2,1,1); plot(time, Vmag_SC, 'r');
xlabel('Time (s)'); ylabel('|V| (V)');
title('Voltage Magnitude at SPORTS COMPLEX (Three-Phase Fault)'); grid on;
subplot(2,1,2); plot(time, Vmag_CHAP, 'g');
xlabel('Time (s)'); ylabel('|V| (V)');
title('Voltage Magnitude at CHAPEL POWERHOUSE (Three-Phase Fault)'); grid on;
