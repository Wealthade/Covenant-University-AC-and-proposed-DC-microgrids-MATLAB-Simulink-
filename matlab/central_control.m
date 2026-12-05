% =========================================================================
% CENTRAL GRID CONTROL ALGORITHM (Appendix C)
% Energy-management logic enforcing the priority  PV > Battery > Grid.
% Used in the "CENTRAL CONTROL - ENABLE LOGIC" MATLAB Function block (Fig. 3.38).
%   Vbus : measured DC-bus voltage (V)
%   SOC  : battery state of charge (%)
%   en_batt / en_grid : enable signals for the battery converter and the
%                       grid-backup circuit breaker
% =========================================================================
function [en_batt, en_grid] = central_control(Vbus, SOC)
  % Thresholds
  Vbus_nominal = 600;
  Vbus_low     = 590;
  soc_min      = 20;   % Minimum SOC to avoid battery over-discharge

  % Initialize outputs
  en_batt = 0;
  en_grid = 0;

  % Priority logic
  if Vbus >= Vbus_nominal
    en_batt = 0;   % PV alone is enough
    en_grid = 0;
  elseif Vbus < Vbus_nominal && SOC > soc_min
    en_batt = 1;   % bus sagging -> battery supports
    en_grid = 0;
  elseif Vbus < Vbus_low && SOC <= soc_min
    en_batt = 0;   % battery depleted -> grid backup
    en_grid = 1;
  else
    en_batt = 0;
    en_grid = 1;
  end
end
