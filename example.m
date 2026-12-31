% Run main.m first, it loads the phantom and tissue parameters

% Acquisition
config.acquisition.nS0     = 2;
config.acquisition.bValues = [0 0 10 10 40 90 100 170 210 240 390 530 620 750 970 1000];
config.acquisition.kSampling.phEncSteps = 128;
config.acquisition.kSampling.nSamples   = 128;
config.acquisition.noiseSD = 9.30e-5;
config.acquisition.seed    = 42;

% Estimation, order: [S0, f, D*, D]
config.estimate.algorithm = 'OneStep';   % 'OneStep', 'TwoStep', 'TwoStepIntercept'
config.estimate.threshold = 210;         % two-step algorithms only
config.estimate.minSI     = 0.05;
config.estimate.x0 = [1, 0.10, 0.05,  0.001];
config.estimate.lb = [0, 0,    0.005, 0];
config.estimate.ub = [2, 1,    0.3,   0.005];

% Generate data and estimate maps
config = GenerateIVIMData(config, output_folder_SIMaps, 'example');
config = GenerateParamMaps(config, output_folder_ParamMaps, 'example');

% Show maps
maps = config.EstimatedParamMaps;
figure
subplot(1, 3, 1); imagesc(maps.f,     [0 0.3]);  axis image off; colorbar; title('f');
subplot(1, 3, 2); imagesc(maps.Dstar, [0 0.1]);  axis image off; colorbar; title('D* [mm^2/s]');
subplot(1, 3, 3); imagesc(maps.D,     [0 2e-3]); axis image off; colorbar; title('D [mm^2/s]');
