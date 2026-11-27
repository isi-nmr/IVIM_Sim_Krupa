function config = GenerateIVIMData(config, output_folder, filename)

    % calculation of signal intensity for each ROI with bi-exp IVIM equation
    % for each ROI outputs a 1D vector containing biexponential signal decay 
    config = ComputeIVIMSi(config);

    % computation of SI for each pixel based ROI that the pixel belongs to
    % outputs a 3D matrix with image for each b-value
    config = ComputeSIMap(config);

    % Reconstruction of MRI signal
    % Takes phantom SI full resolution image generates echoes and reconstructs MRI image for each b-value
    config = GenerateCartesianEchoes(config);

    % full-resolution SI map (~285 MB) is not needed anymore -> do not carry it in config
    config.phantom = rmfield(config.phantom, 'SI_1024');

    % ground truth maps at output resolution (for error analysis)
    config = ComputeTrueParamMaps(config);

    % complex Gaussian noise -> magnitude images config.phantom.SI
    config = AddNoise(config);


    if config.io.saveData
        % stores generated images with labels
        % load back with: data = load(file); data.SI, data.acquisition.bValues

        if ~exist(output_folder, 'dir')
            mkdir(output_folder);
        end

        data.SI          = config.phantom.SI;    % phEncSteps x nSamples x nB
        data.acquisition = config.acquisition;   % bValues, kSampling, noiseSD
        data.roiParam    = config.roiParam;      % ground truth D, Dstar, f, S0 (+ ROI SI curves)
        data.created     = char(datetime('now'));

        save(fullfile(output_folder, filename), '-struct', 'data');
    end

end