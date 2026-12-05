% =========================================================================
% BATTERY MANAGEMENT SYSTEM (BMS) - SOC-LIMITED DUTY GATING (Appendix B)
% Used in the BMS MATLAB Function block (Fig. 3.32).
%   duty_battery  : signed duty command from the bidirectional-converter
%                   voltage loop (>0 charge, <0 discharge)
%   enable_Battery: enable flag coming from central_control.m
% =========================================================================
function [duty_charge, duty_discharge] = SOC_Controlled_Duty(SOC, duty_battery, enable_Battery)
  % Initialize
  duty_charge = 0;
  duty_discharge = 0;

  if ~enable_Battery
    return;   % Battery is disabled by central control
  end

  % Charging (only below 95 % SOC)
  if duty_battery > 0 && SOC < 95
    duty_charge = duty_battery;

  % Discharging (only above 20 % SOC)
  elseif duty_battery < 0 && SOC > 20
    duty_discharge = abs(duty_battery);
  end
end
