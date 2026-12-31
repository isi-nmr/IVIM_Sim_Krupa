function config = GenerateCartesianEchoes(config)

    % Samples k-space, adds noise to echoes and reconstructs magnitude images.
    % Without SI_1024 the stored noise-free echoes are reused.

    phEncSteps = config.acquisition.kSampling.phEncSteps;
    nSamples   = config.acquisition.kSampling.nSamples;
    nPoints    = phEncSteps * nSamples;

    if isfield(config.phantom, 'SI_1024')
        SI_map = config.phantom.SI_1024;

        [H, W, nFrames] = size(SI_map);
        if phEncSteps > H || nSamples > W
            error('GenerateCartesianEchoes: kSampling (%d x %d) exceeds phantom size (%d x %d).', ...
                  phEncSteps, nSamples, H, W);
        end

        % central part of k-space
        rows = floor(H/2) + 1 - floor(phEncSteps/2) + (0:phEncSteps-1);
        cols = floor(W/2) + 1 - floor(nSamples/2)   + (0:nSamples-1);

        echoSignals = zeros(phEncSteps, nSamples, nFrames);
        for frame = 1:nFrames
            % image -> k-space
            kspace_full = fftshift(fft2(ifftshift(SI_map(:, :, frame)))) / (H * W);

            % 1 row = 1 echo
            echoSignals(:, :, frame) = kspace_full(rows, cols);
        end
        config.phantom.kSpace = echoSignals;
    else
        echoSignals = config.phantom.kSpace;
    end

    % complex Gaussian noise
    rng(config.acquisition.seed);
    SD = config.acquisition.noiseSD;
    echoSignals = echoSignals + SD * randn(size(echoSignals)) + 1i * SD * randn(size(echoSignals));

    SI = zeros(size(echoSignals));
    for frame = 1:size(echoSignals, 3)
        % k-space -> magnitude image
        img_recon = fftshift(ifft2(ifftshift(echoSignals(:, :, frame)))) * nPoints;
        SI(:, :, frame) = abs(img_recon);
    end
    config.phantom.SI = SI;

end
