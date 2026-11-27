function config = ComputeIVIMSi(config)
    
    f = config.roiParam.f;
    D = config.roiParam.D;
    Dstar = config.roiParam.Dstar;
    S0 = config.roiParam.S0;
    b = config.acquisition.bValues(:)';  %1 x nB
    
    % bi-exponential IVIM equation
    config.roiParam.SI = S0 .* (f .* exp(-Dstar .* b) + (1 - f) .* exp(-D .* b));
    
end