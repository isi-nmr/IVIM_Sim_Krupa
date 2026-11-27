function config = TwoStep(config)
SI        = config.phantom.SI;
b         = config.acquisition.bValues;
threshold = config.estimate.threshold;

[nx, ny, ~] = size(SI);

% b = 0 images (can be repeated), their mean per pixel = SI(b=0)
isS0 = b == 0;
if ~any(isS0)
    error('TwoStep: bValues must contain at least one b = 0.');
end

% step 1: ln(S) = ln(A) - b*D for b > threshold (perfusion part has decayed), weighted by S^2, no bounds
% solved for ln(A) and D, then A is discarded and only D goes to step 2
highB = b > threshold;
A = [ones(nnz(highB), 1), -b(highB)'];

% step 2: x = [S0, f, D*] for b <= threshold, D fixed per pixel
lowB = ~highB;
b_low = b(lowB);
% x0 / lb / ub are shared with OneStep ([S0, f, D*, D]) -> only the S0, f and D* entries are used
% S0 entries are multiples of SI(b=0) of each pixel (same convention as OneStep)
x0 = config.estimate.x0(1:3);
lb = config.estimate.lb(1:3);
ub = config.estimate.ub(1:3);
options = optimoptions('lsqcurvefit', 'Display', 'off');

S0_fit_rows    = cell(nx, 1);
f_fit_rows     = cell(nx, 1);
Dstar_fit_rows = cell(nx, 1);
D_fit_rows     = cell(nx, 1);

for i = 1:nx
    S0_row    = zeros(1, ny);
    f_row     = zeros(1, ny);
    Dstar_row = zeros(1, ny);
    D_row     = zeros(1, ny);

    for j = 1:ny
        SI_vector = squeeze(SI(i, j, :))';       % 1 x nb

        SI_b0 = mean(SI_vector(isS0));

        if SI_b0 > config.estimate.minSI
            % step 1: ln(A) and D from the weighted log-linear fit of the high b-values, A is discarded
            % floor at realmin: noiseless pixels with fully decayed signal (vessels) would give log(0) = -Inf
            % weights ~ S^2 compensate var(log S) ~ sigma^2 / S^2; normalised by max to avoid underflow
            % (all-floored pixels get uniform weights -> plain unweighted fit)
            S_highB = max(SI_vector(highB), realmin);
            w = (S_highB / max(S_highB)).^2;
            coef = lscov(A, log(S_highB)', w');
            D = coef(2);

            % step 2: S0, f and D* from the low b-values with D fixed
            % S0 is fitted (not taken from the single noisy b = 0 sample); SI(b=0) only scales x0 / lb / ub
            x0_px = x0;  x0_px(1) = x0(1) * SI_b0;
            lb_px = lb;  lb_px(1) = lb(1) * SI_b0;
            ub_px = ub;  ub_px(1) = ub(1) * SI_b0;
            ivim_model = @(x, b) x(1) * (x(2) * exp(-x(3) * b) + (1 - x(2)) * exp(-D * b));
            fitted_params = lsqcurvefit(ivim_model, x0_px, b_low, SI_vector(lowB), lb_px, ub_px, options);

            S0_row(j)    = fitted_params(1);
            f_row(j)     = fitted_params(2);
            Dstar_row(j) = fitted_params(3);
            D_row(j)     = D;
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
end

% Reassemble rows into full 2D maps
S0_fit    = cell2mat(S0_fit_rows);
f_fit     = cell2mat(f_fit_rows);
Dstar_fit = cell2mat(Dstar_fit_rows);
D_fit     = cell2mat(D_fit_rows);

config.EstimatedParamMaps.D = D_fit;
config.EstimatedParamMaps.Dstar = Dstar_fit;
config.EstimatedParamMaps.f = f_fit;
config.EstimatedParamMaps.S0 = S0_fit;

end