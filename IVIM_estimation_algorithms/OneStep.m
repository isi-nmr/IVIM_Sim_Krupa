function config = OneStep(config)
SI     = config.phantom.SI;
b      = config.acquisition.bValues;

[nx, ny, nb] = size(SI);

% b = 0 images (first image if there is none)
isS0 = b == 0;
if ~any(isS0)
    isS0(1) = true;
end

% x = [S0, f, D*, D]
ivim_model = @(x, b) x(1) * (x(2) * exp(-x(3) * b) + (1 - x(2)) * exp(-x(4) * b));
options = optimoptions('lsqcurvefit', 'Display', 'off');

% S0 values are multiples of SI(b=0)
x0 = config.estimate.x0;
lb = config.estimate.lb;
ub = config.estimate.ub;

S0_fit_rows    = cell(nx, 1);
f_fit_rows     = cell(nx, 1);
Dstar_fit_rows = cell(nx, 1);
D_fit_rows     = cell(nx, 1);
flag_rows      = cell(nx, 1);   % exit flag of lsqcurvefit, NaN = not fitted

for i = 1:nx
    S0_row    = zeros(1, ny);
    f_row     = zeros(1, ny);
    Dstar_row = zeros(1, ny);
    D_row     = zeros(1, ny);
    flag_row  = nan(1, ny);

    for j = 1:ny
        SI_vector = squeeze(SI(i, j, :))';

        SI_b0 = mean(SI_vector(isS0));

        if SI_b0 > config.estimate.minSI
            x0_px = x0;  x0_px(1) = x0(1) * SI_b0;
            lb_px = lb;  lb_px(1) = lb(1) * SI_b0;
            ub_px = ub;  ub_px(1) = ub(1) * SI_b0;
            [fitted_params, ~, ~, exitflag] = lsqcurvefit(ivim_model, x0_px, b, SI_vector, lb_px, ub_px, options);

            S0_row(j)    = fitted_params(1);
            f_row(j)     = fitted_params(2);
            Dstar_row(j) = fitted_params(3);
            D_row(j)     = fitted_params(4);
            flag_row(j)  = exitflag;
        else
            S0_row(j)    = 0;
            f_row(j)     = 0;
            Dstar_row(j) = 0;
            D_row(j)     = 0;
        end
    end

    S0_fit_rows{i}    = S0_row;
    f_fit_rows{i}     = f_row;
    Dstar_fit_rows{i} = Dstar_row;
    D_fit_rows{i}     = D_row;
    flag_rows{i}      = flag_row;
end

% rows -> maps
S0_fit    = cell2mat(S0_fit_rows);
f_fit     = cell2mat(f_fit_rows);
Dstar_fit = cell2mat(Dstar_fit_rows);
D_fit     = cell2mat(D_fit_rows);

config.EstimatedParamMaps.D = D_fit;
config.EstimatedParamMaps.Dstar = Dstar_fit;
config.EstimatedParamMaps.f = f_fit;
config.EstimatedParamMaps.S0 = S0_fit;
config.EstimatedParamMaps.exitflag = cell2mat(flag_rows);

end