% =========================================================================
% v4.0 LIVE SIMULATION / ONLINE INFERENCE LOOP (superseded by BearingApp)
% =========================================================================
clc; clear; close all;

% Self-locate the repo root and add it to the MATLAB path.
thisFileFolder = fileparts(mfilename('fullpath')); % .../legacy
repoRoot = fileparts(thisFileFolder);
if isfolder(repoRoot) && ~contains(path, repoRoot)
    addpath(repoRoot);
end

% 1. Load the deployment package
deploymentFilename = fullfile(repoRoot, 'app', 'PdM_Deployment_v3.mat');
if ~isfile(deploymentFilename)
    error('Deployment package not found! Run the training pipeline first.');
end
load(deploymentFilename, 'trainedNet', 'min_vals', 'range_vals', 'windowSize');
fprintf('Deployment package loaded. Ready.\n');

% 2. Load test data for simulation
% (In a real deployment this would stream from a sensor via OPC UA / TCP-IP.)
datasetPath = resolveDatasetPath('1st_test');
[~, ~, raw_features] = extractFeaturesAdvanced(datasetPath);

totalSteps = size(raw_features, 1);
max_RUL = totalSteps - windowSize;

fprintf('Starting simulation. %d data points to stream...\n\n', totalSteps);
pause(2);

% 3. Online inference loop
for i = windowSize:totalSteps

    % a. Sliding window of the most recent 'windowSize' steps
    raw_current_window = raw_features(i - windowSize + 1 : i, :)'; % [numFeatures x windowSize]

    % b. Normalize using the training-time coefficients
    current_window_normalized = (raw_current_window - min_vals) ./ range_vals;

    % c. Predict Remaining Useful Life
    predicted_normalized = predict(trainedNet, current_window_normalized);
    predictedRUL = predicted_normalized * max_RUL;
    predictedRUL = max(0, predictedRUL);

    fprintf('Step: %d / %d | Predicted RUL: %.1f steps    \r', i, totalSteps, predictedRUL);

    pause(0.01); % simulate sensor sampling rate
end

fprintf('\n\nMachine stopped or data stream ended.\n');
