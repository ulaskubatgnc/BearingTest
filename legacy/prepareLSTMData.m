function [XTrain, YTrain, windowSize] = prepareLSTMData(HI_smoothed, windowSize)
    % Sliding-window generator for univariate LSTM training.
    % Superseded by prepareLSTMDataMultivariate.m; kept for reference only,
    % not called anywhere in the current pipeline.

    if nargin < 2
        windowSize = 50;
    end

    totalLength = length(HI_smoothed);
    numSamples = totalLength - windowSize;

    XTrain = cell(numSamples, 1);
    YTrain = zeros(numSamples, 1);

    for i = 1:numSamples
        XTrain{i} = HI_smoothed(i : i + windowSize - 1)';
        YTrain(i) = totalLength - (i + windowSize - 1);
    end

    fprintf('Generated %d training windows for LSTM.\n', numSamples);
end
