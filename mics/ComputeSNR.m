function SNR = ComputeSNR(config, noiseSD, seed)

    % empirical SNR of the noisy S0 (b = 0) image for a given noise SD
    % -> used to find the noiseSD that matches the SNR of real data
    % needs config.paths.root, config.phantom.Indexed, config.roiParam, config.acquisition.kSampling
    % SNR = mean(signal ROI) / sigma, sigma estimated from the background ROIs (noise_1, noise_2)
    if nargin < 3
        seed = 42;
    end

    % only b = 0 is simulated -> S0 image
    config.acquisition.bValues = 0;
    config.acquisition.noiseSD = noiseSD;
    config.acquisition.seed = seed;
    config = ComputeIVIMSi(config);
    config = ComputeSIMap(config);
    config = GenerateCartesianEchoes(config);
    config = AddNoise(config);
    S0_noisy = config.phantom.SI;

    masksFolder = fullfile(config.paths.root, 'data', 'data_in', 'ROI_masks');
    s = load(fullfile(masksFolder, 'signal.mat'));   signalMask = s.mask_signal;
    s = load(fullfile(masksFolder, 'noise_1.mat'));  noiseMask  = s.mask_noise_1;
    s = load(fullfile(masksFolder, 'noise_2.mat'));  noiseMask  = noiseMask | s.mask_noise_2;

    % background of magnitude data is Rayleigh distributed: SD = sigma * sqrt(2 - pi/2) (~0.655 sigma)
    sigma = std(S0_noisy(noiseMask)) / sqrt(2 - pi/2);

    SNR = mean(S0_noisy(signalMask)) / sigma;

end
