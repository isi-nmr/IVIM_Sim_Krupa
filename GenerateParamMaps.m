function config = GenerateParamMaps(config, output_folder, filename)
    
    switch config.estimate.algorithm
        case 'OneStep'
            config = OneStep(config);
        case 'TwoStep'
            config = TwoStep(config);
        case 'TwoStepIntercept'
            config = TwoStepIntercept(config);
        otherwise
            error('Unknown estimation algorithm: %s', config.estimate.algorithm);
    end

    if config.io.saveMaps

        if ~exist(output_folder, 'dir')
            mkdir(output_folder);
        end

        maps.EstimatedParamMaps = config.EstimatedParamMaps;
        maps.estimate           = config.estimate;
        maps.acquisition        = config.acquisition;
        maps.roiParam           = config.roiParam;            % true values
        maps.trueParamMaps      = config.trueParamMaps;
        maps.created            = char(datetime('now'));

        filename = sprintf('%s_SNR_%.0f.mat', filename, config.acquisition.SNR);
        save(fullfile(output_folder, filename), '-struct', 'maps');
    end
end