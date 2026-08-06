function [HI_fused, targetColumn, raw_features] = extractFeaturesAdvanced(datasetPath)
    % Autonomous feature extractor for bearing vibration data.

    files = dir(fullfile(datasetPath, '*.*'));
    files = files(arrayfun(@(x) length(x.name) > 10, files));

    if isempty(files)
        error('No data found in folder. Check the path.');
    end

    numFiles = length(files);

    % Step 1: Autonomous column detection (find the faulty bearing channel)
    sample_idx = round(numFiles * 0.95);
    sample_data = load(fullfile(datasetPath, files(sample_idx).name));
    numCols = size(sample_data, 2);
    kurtosis_scores = zeros(numCols, 1);

    for c = 1:numCols
        col_sig = sample_data(:, c);
        if ~all(isnan(col_sig)) && ~all(col_sig == 0) && length(col_sig) > 1000
            kurtosis_scores(c) = kurtosis(col_sig);
        end
    end

    [~, targetColumn] = max(kurtosis_scores);
    fprintf('Autonomous detection: faulty sensor column %d selected.\n', targetColumn);

    % Step 2: Multi-feature extraction (RMS, Kurtosis, Crest Factor, Skewness)
    rms_vals = zeros(numFiles, 1);
    kurt_vals = zeros(numFiles, 1);
    crest_vals = zeros(numFiles, 1);
    skew_vals = zeros(numFiles, 1);

    disp('Extracting time-domain features...');
    for i = 1:numFiles
        data = load(fullfile(datasetPath, files(i).name));
        sig = data(:, targetColumn);

        rms_vals(i) = rms(sig);
        kurt_vals(i) = kurtosis(sig);
        crest_vals(i) = max(abs(sig)) / rms(sig); % Crest Factor
        skew_vals(i) = skewness(sig);
    end

    raw_features = [rms_vals, kurt_vals, crest_vals, skew_vals];

    % Step 3: Feature fusion via PCA
    Normalized_Features = zscore(raw_features);
    [~, score] = pca(Normalized_Features);
    PC1 = score(:, 1);

    % Sign check: lock the degradation trend to be consistently rising/falling
    if mean(PC1(end-50:end)) > mean(PC1(1:50))
        PC1 = -PC1;
    end

    % Normalize to [0, 1] and smooth
    HI_raw = (PC1 - min(PC1)) / (max(PC1) - min(PC1));
    HI_fused = movmean(HI_raw, 15);

    fprintf('Feature extraction and health indicator (HI) fusion complete.\n');
end
