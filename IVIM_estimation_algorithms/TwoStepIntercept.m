function config = TwoStepIntercept(config)
SI        = config.phantom.SI;
b         = config.acquisition.bValues;
threshold = config.estimate.threshold;

[nx, ny, ~] = size(SI);

% b = 0 images (first image if there is none)
isS0 = b == 0;
if ~any(isS0)
    isS0(1) = true;
end

% step 1: ln(S) = ln(A) - b*D for b > threshold, f = 1 - A / SI(b=0)
highB = b > threshold;
A = [ones(nnz(highB), 1), -b(highB)'];

% step 2: x = [S0, D*], D and f fixed
% S0 values are multiples of SI(b=0)
x0 = config.estimate.x0([1 3]);
lb = config.estimate.lb([1 3]);
ub = config.estimate.ub([1 3]);
f_lb = config.estimate.lb(2);
f_ub = config.estimate.ub(2);
options = optimoptions('lsqcurvefit', 'Display', 'off');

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
            % step 1: linear fit weighted by S^2
            S_highB = max(SI_vector(highB), realmin);
            w = (S_highB / max(S_highB)).^2;
            coef = lscov(A, log(S_highB)', w');
            D = coef(2);
            S_int = exp(coef(1));

            f = min(max(1 - S_int / SI_b0, f_lb), f_ub);

            % step 2
            x0_px = x0;  x0_px(1) = x0(1) * SI_b0;
            lb_px = lb;  lb_px(1) = lb(1) * SI_b0;
            ub_px = ub;  ub_px(1) = ub(1) * SI_b0;
            ivim_model = @(x, b) x(1) * (f * exp(-x(2) * b) + (1 - f) * exp(-D * b));
            [fitted_params, ~, ~, exitflag] = lsqcurvefit(ivim_model, x0_px, b, SI_vector, lb_px, ub_px, options);

            S0_row(j)    = fitted_params(1);
            f_row(j)     = f;
            Dstar_row(j) = fitted_params(2);
            D_row(j)     = D;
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