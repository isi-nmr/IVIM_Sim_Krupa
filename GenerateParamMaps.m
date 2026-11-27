function config = GenerateParamMaps(config, output_folder, filename)
    
    switch config.estimate.algorithm
        case 'OneStep'
            config = OneStep(config);
        case 'TwoStep'
            config = TwoStep(config);
    end

    if config.io.saveMaps
        % stores the estimated maps with labels
        % load back with: maps = load(file); maps.EstimatedParamMaps.D, maps.roiParam.D, ...

        if ~exist(output_folder, 'dir')
            mkdir(output_folder);
        end

        maps.EstimatedParamMaps = config.EstimatedParamMaps;  % D, Dstar, f, S0 (phEncSteps x nSamples)
        maps.estimate           = config.estimate;            % algorithm, threshold, minSI
        maps.acquisition        = config.acquisition;         % bValues, kSampling, noiseSD, seed
        maps.roiParam           = config.roiParam;            % ground truth D, Dstar, f, S0
        maps.trueParamMaps      = config.trueParamMaps;       % ground truth maps (phEncSteps x nSamples)
        maps.created            = char(datetime('now'));

        save(fullfile(output_folder, filename), '-struct', 'maps');
    end
end