function config = AddNoise(config)

    % adds noise to the noise-free reconstructed images (config.phantom.SI_clean)
    SI = config.phantom.SI_clean;
    noiseSD = config.acquisition.noiseSD;
    rng(config.acquisition.seed); % reproducible noise realization
    % complex Gaussian noise is added and absolute value is taken (Rician noise)
    config.phantom.SI = abs(SI + noiseSD * randn(size(SI)) + 1i * noiseSD * randn(size(SI)));

end
