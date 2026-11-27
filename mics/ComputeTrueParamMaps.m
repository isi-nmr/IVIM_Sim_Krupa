function config = ComputeTrueParamMaps(config)

    % ground truth parameter maps at the output resolution (phEncSteps x nSamples)
    % nearest neighbour keeps ROI indices integer -> every pixel belongs to exactly one ROI
    phEncSteps = config.acquisition.kSampling.phEncSteps;
    nSamples   = config.acquisition.kSampling.nSamples;

    Indexed = double(imresize(config.phantom.Indexed, [phEncSteps, nSamples], 'nearest'));
    config.phantom.Indexed_lowRes = Indexed;

    inROI = Indexed > 0;    % background stays 0
    params = {'D', 'Dstar', 'f', 'S0'};
    for p = 1:numel(params)
        values = config.roiParam.(params{p});
        map = zeros(phEncSteps, nSamples);
        map(inROI) = values(Indexed(inROI));
        config.trueParamMaps.(params{p}) = map;
    end

end
