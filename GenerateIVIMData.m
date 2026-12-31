function config = GenerateIVIMData(config, output_folder, filename)

    % SI of each ROI for all b-values
    config = ComputeIVIMSi(config);

    % SI images at full resolution
    config = ComputeSIMap(config);

    % echo signals, noise and magnitude images
    config = GenerateCartesianEchoes(config);

    config.acquisition.SNR = ComputeSNR(config);

    % free memory
    config.phantom = rmfield(config.phantom, 'SI_1024');

    % true maps at output resolution
    config = ComputeTrueParamMaps(config);


    if config.io.saveData

        if ~exist(output_folder, 'dir')
            mkdir(output_folder);
        end

        data.SI          = config.phantom.SI;
        data.acquisition = config.acquisition;
        data.roiParam    = config.roiParam;      % true values
        data.created     = char(datetime('now'));

        filename = sprintf('%s_SNR_%.0f.mat', filename, config.acquisition.SNR);
        save(fullfile(output_folder, filename), '-struct', 'data');
    end

end