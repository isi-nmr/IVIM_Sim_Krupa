function config = ComputeSIMap(config)

    phantom_img = config.phantom.Indexed;
    roiSI = config.roiParam.SI;
    nB = length(config.acquisition.bValues);

    [H, W] = size(phantom_img);

    % lookup table, first row = background
    idx = double(phantom_img);
    idx(idx < 0 | idx > size(roiSI, 1)) = 0;
    lut = [zeros(1, nB); roiSI];
    SI_map = reshape(lut(idx(:) + 1, :), H, W, nB);

    config.phantom.SI_1024 = SI_map;

end