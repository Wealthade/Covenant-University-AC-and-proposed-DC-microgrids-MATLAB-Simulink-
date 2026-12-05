% =========================================================================
% INCREMENTAL CONDUCTANCE MPPT  (Appendix A of the thesis)
% Used inside the "MPPT CONTROLLER" MATLAB Function block of the PV control
% subsystem (Fig. 3.28).  Output V_ref is the PV voltage reference that is
% fed to a PI controller -> PWM generator -> IGBT gate of the boost converter.
% =========================================================================
function V_ref = mppt_incremental_conductance(V_pv, I_pv)
  persistent V_prev I_prev V_ref_prev first_run
  if isempty(first_run)
    V_prev = V_pv;
    I_prev = I_pv;
    V_ref_prev = V_pv;
    first_run = true;
  end

  % Skip if irradiance is near zero (night / no PV current)
  if I_pv < 1e-2
    V_ref = 0;
    V_prev = V_pv;
    I_prev = I_pv;
    V_ref_prev = V_pv;
    return;
  end

  % Derivatives
  deltaV = V_pv - V_prev;
  deltaI = I_pv - I_prev;
  if abs(deltaV) < 1e-3
    if abs(deltaI) < 1e-3
      dI_dV = 0;
    else
      dI_dV = sign(deltaI) * 1e6;
    end
  else
    dI_dV = deltaI / deltaV;
  end
  neg_I_over_V = -I_pv / V_pv;

  V_step = 0.5;   % perturbation step (V)
  if abs(dI_dV - neg_I_over_V) < 1e-3
    V_ref = V_ref_prev;              % At MPP  (dI/dV = -I/V)
  elseif dI_dV > neg_I_over_V
    V_ref = V_ref_prev + V_step;     % Left of MPP -> raise voltage
  else
    V_ref = V_ref_prev - V_step;     % Right of MPP -> lower voltage
  end

  % Clamp to panel voltage range
  V_ref = max(min(V_ref, 600), 0);

  % Save state
  V_prev = V_pv;
  I_prev = I_pv;
  V_ref_prev = V_ref;
end
