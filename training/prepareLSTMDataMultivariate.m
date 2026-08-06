function [XTrain, YTrain, windowSize] = prepareLSTMDataMultivariate(featuresMatrix, windowSize)
    % Sliding-window generator for multivariate LSTM training.

    if nargin < 2
        windowSize = 50;
    end

    % featuresMatrix must be [totalTimeSteps x numFeatures].
    totalLength = size(featuresMatrix, 1);
    numFeatures = size(featuresMatrix, 2);
    numSamples = totalLength - windowSize;

    XTrain = cell(numSamples, 1);
    YTrain = zeros(numSamples, 1);

    for i = 1:numSamples
        % Slice a [windowSize x numFeatures] block
        windowBlock = featuresMatrix(i : i + windowSize - 1, :);

        % Transpose to MATLAB's expected [numFeatures x windowSize] format
        XTrain{i} = windowBlock';

        % Target RUL: remaining steps until end of sequence
        YTrain(i) = totalLength - (i + windowSize - 1);
    end

    fprintf('Generated %d training windows (%d features each) for multivariate LSTM.\n', numSamples, numFeatures);
end
