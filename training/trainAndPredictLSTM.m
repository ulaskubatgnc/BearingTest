function [net, predictedRUL, min_vals, range_vals] = trainAndPredictLSTM(XTrain, YTrain, raw_features, windowSize)
    % v3.0 Multivariate LSTM model: deep network with multi-channel normalization.

    if nargin < 4
        windowSize = 50;
    end

    numFeatures = size(raw_features, 2); % dynamic input channel count

    % --- Target and input normalization ---
    max_RUL = max(YTrain);
    YTrain_normalized = YTrain / max_RUL;

    % Per-feature min/max scaling to [0, 1]
    min_vals = min(raw_features, [], 1)';
    max_vals = max(raw_features, [], 1)';
    range_vals = max_vals - min_vals;
    range_vals(range_vals == 0) = 1; % avoid divide-by-zero

    XTrain_normalized = cell(size(XTrain));
    for i = 1:length(XTrain)
        % XTrain{i} is [numFeatures x windowSize]; normalize by column (broadcast)
        XTrain_normalized{i} = (XTrain{i} - min_vals) ./ range_vals;
    end

    % --- Validation split (shuffled) ---
    numSamples = length(YTrain_normalized);
    valRatio = 0.15;
    splitIdx = round(numSamples * (1 - valRatio));

    rng(42);
    shuffled_indices = randperm(numSamples);

    train_idx = shuffled_indices(1:splitIdx);
    val_idx = shuffled_indices(splitIdx+1:end);

    X_train_set = XTrain_normalized(train_idx);
    Y_train_set = YTrain_normalized(train_idx);

    X_val_set = XTrain_normalized(val_idx);
    Y_val_set = YTrain_normalized(val_idx);

    % --- LSTM architecture (multivariate) ---
    layers = [ ...
        sequenceInputLayer(numFeatures)
        lstmLayer(128, 'OutputMode', 'last')
        dropoutLayer(0.2)
        fullyConnectedLayer(64)
        reluLayer
        fullyConnectedLayer(1)
        regressionLayer];

    % --- Learning rate decay ---
    initialLearnRate = 0.01;
    learnRateSchedule = 'piecewise';
    learnRateDropPeriod = 20;
    learnRateDropFactor = 0.5;

    % --- Training options (40 epochs) ---
    options = trainingOptions('adam', ...
        'MaxEpochs', 40, ...
        'MiniBatchSize', 32, ...
        'InitialLearnRate', initialLearnRate, ...
        'LearnRateSchedule', learnRateSchedule, ...
        'LearnRateDropPeriod', learnRateDropPeriod, ...
        'LearnRateDropFactor', learnRateDropFactor, ...
        'GradientThreshold', 1, ...
        'ValidationData', {X_val_set, Y_val_set}, ...
        'ValidationFrequency', 30, ...
        'Verbose', true, ...
        'Plots', 'training-progress');

    fprintf('Training multivariate LSTM model (%d features)...\n', numFeatures);
    net = trainNetwork(X_train_set, Y_train_set, layers, options);

    % --- Live prediction on the most recent window ---
    raw_current_window = raw_features(end - windowSize + 1 : end, :)'; % [numFeatures x windowSize]
    current_window_normalized = (raw_current_window - min_vals) ./ range_vals;

    predicted_normalized = predict(net, current_window_normalized);
    predictedRUL = predicted_normalized * max_RUL;
    predictedRUL = max(0, predictedRUL);

    fprintf('\n--- FINAL PREDICTION ---\n');
    fprintf('Predicted Remaining Useful Life (RUL): %.1f steps\n', predictedRUL);
end
