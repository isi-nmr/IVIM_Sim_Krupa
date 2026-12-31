function config = ComputeTrueParamMaps(config)

    % true parameter maps at output resolution
    phEncSteps = config.acquisition.kSampling.phEncSteps;
    nSamples   = config.acquisition.kSampling.nSamples;

    Indexed = double(imresize(config.phantom.Indexed, [phEncSteps, nSamples], 'nearest'));
    config.phantom.Indexed_lowRes = Indexed;

    inROI = Indexed > 0;
    params = {'D', 'Dstar', 'f', 'S0'};
    for p = 1:numel(params)
        values = config.roiParam.(params{p});
        map = zeros(phEncSteps, nSamples);
        map(inROI) = values(Indexed(inROI));
        config.trueParamMaps.(params{p}) = map;
    end

end
