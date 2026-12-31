function SNR = ComputeSNR(config)

    % SNR = mean(signal ROI) / SD(background) of the first image
    if config.acquisition.noiseSD == 0
        SNR = Inf;
        return
    end

    S0_noisy = config.phantom.SI(:, :, 1);

    masksFolder = fullfile(config.paths.root, 'data', 'data_in', 'ROI_masks');
    s = load(fullfile(masksFolder, 'signal.mat'));   signalMask = s.mask_signal;
    s = load(fullfile(masksFolder, 'noise_1.mat'));  noiseMask  = s.mask_noise_1;
    s = load(fullfile(masksFolder, 'noise_2.mat'));  noiseMask  = noiseMask | s.mask_noise_2;

    % masks are 128 x 128
    signalMask = imresize(logical(signalMask), size(S0_noisy), 'nearest');
    noiseMask  = imresize(logical(noiseMask),  size(S0_noisy), 'nearest');

    % no Rayleigh correction
    sigma = std(S0_noisy(noiseMask));

    SNR = mean(S0_noisy(signalMask)) / sigma;

end
