function config = GenerateCartesianEchoes(config)

    SI_map     = config.phantom.SI_1024;
    phEncSteps = config.acquisition.kSampling.phEncSteps;
    nSamples   = config.acquisition.kSampling.nSamples;

    nFrames = size(SI_map, 3);
    echoSignals  = zeros(phEncSteps, nSamples, nFrames);
    SI_map_recon = zeros(phEncSteps, nSamples, nFrames);

    for frame = 1:nFrames
        image = imresize(SI_map(:, :, frame), [phEncSteps, nSamples], 'Method', 'bilinear');

        % forward: image -> k-space
        kspace = fftshift(fft2(fftshift(image))) / numel(image);
        echoSignals(:, :, frame) = kspace;

        % inverse: k-space -> reconstructed image
        kspace_shifted = ifftshift(kspace);
        img_recon = ifft2(kspace_shifted) * numel(kspace_shifted);
        SI_map_recon(:, :, frame) = ifftshift(img_recon);
    end

    config.phantom.kSpace = echoSignals;
    config.phantom.SI_clean = SI_map_recon; % noise-free, noise is added in AddNoise

end