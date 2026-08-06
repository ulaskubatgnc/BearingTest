% =========================================================================
% END-TO-END PREDICTIVE MAINTENANCE TRAINING PIPELINE (v3.0)
% =========================================================================
clc; clear; close all;

% Self-locate the repo root and add it to the MATLAB path so
% resolveDatasetPath.m is found regardless of the Current Folder.
thisFileFolder = fileparts(mfilename('fullpath')); % .../training
repoRoot = fileparts(thisFileFolder);
if isfolder(repoRoot) && ~contains(path, repoRoot)
    addpath(repoRoot);
end

% --- Dataset selection ---
selectedDataset = '1st_test';   % '1st_test' | '2nd_test' | '4th_test'
datasetPath = resolveDatasetPath(selectedDataset);

windowSize = 50; % LSTM memory window
fprintf('=== Starting v3.0 multivariate pipeline for dataset: %s ===\n', selectedDataset);

% Step 1: Autonomous feature extraction
[HI_smoothed, targetCol, raw_features] = extractFeaturesAdvanced(datasetPath);

% Step 2: Multivariate sliding-window matrices
[XTrain, YTrain, wSize] = prepareLSTMDataMultivariate(raw_features, windowSize);

% Step 3: Normalization and LSTM training
[trainedNet, predictedRUL, min_vals, range_vals] = trainAndPredictLSTM(XTrain, YTrain, raw_features, windowSize);

% Step 4: Save the deployment package (always to app/, not the Current Folder)
deploymentFilename = fullfile(repoRoot, 'app', 'PdM_Deployment_v3.mat');
save(deploymentFilename, 'trainedNet', 'min_vals', 'range_vals', 'windowSize');
fprintf('Deployment package saved to: %s\n', deploymentFilename);

fprintf('=== Pipeline complete ===\n');
