clear all; close all; clc

% single thread
maxNumCompThreads(1);

% Paths and inputs
config.paths.root = fileparts(mfilename('fullpath'));
addpath(genpath(config.paths.root));

config.phantom.Indexed = imread(fullfile(config.paths.root, 'data', 'data_in', 'phantomGBM.png'));
roiParamMatrix = readmatrix(fullfile(config.paths.root, 'data', 'data_in', 'ROI_paramGBM.csv'));
config.roiParam.D = roiParamMatrix(:, 3) * 10^-3;
config.roiParam.Dstar = roiParamMatrix(:, 4) * 10^-3;
config.roiParam.f = roiParamMatrix(:, 5);
config.roiParam.S0 = roiParamMatrix(:, 6);
clear("roiParamMatrix");

config.io.saveData = false;
config.io.saveMaps = false;

output_folder_SIMaps = fullfile(config.paths.root, 'data', 'data_out', 'synthetic');
output_folder_ParamMaps = fullfile(config.paths.root, 'data', 'data_out', 'estimated');
filename = 'test';

%% Settings
%{
config.acquisition.nS0 = 1;
config.acquisition.bValues = [zeros(1, config.acquisition.nS0), 1:1:9, 10:10:190, 200:200:1000];
config.acquisition.kSampling.phEncSteps = 128;
config.acquisition.kSampling.nSamples = 128;
config.acquisition.noiseSD = 0;
config.acquisition.seed = 42;

config.estimate.algorithm = 'OneStep';
config.estimate.threshold = 175;
config.estimate.minSI = 0.05;
config.estimate.x0 = [1, 0.10, 0.05,  0.001];
config.estimate.lb = [0, 0, 0,005, 0];
config.estimate.ub = [2, 1, 0.3, 0.005];

% Make Data
config = GenerateIVIMData(config, output_folder_SIMaps, filename);
config = GenerateParamMaps(config, output_folder_ParamMaps, filename);
%}