function [HI_fused, targetColumn, raw_features] = extractFeaturesAdvanced(datasetPath)
    % Gelişmiş Otonom Öznitelik Çıkarıcı
    
    files = dir(fullfile(datasetPath, '*.*'));
    files = files(arrayfun(@(x) length(x.name) > 10, files));
    
    if isempty(files)
        error('Klasörde veri bulunamadı. Yolu kontrol edin.');
    end
    
    numFiles = length(files);
    
    % 1. Adım: Otonom Sütun Tespiti (Arızalı Rulmanı Bulma)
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
    fprintf('Otonom Tespit: Arızalı sensör sütunu otomatik olarak %d seçildi.\n', targetColumn);
    
    % 2. Adım: Çoklu Öznitelik Çıkarımı (Multi-Feature Extraction)
    % RMS, Kurtosis, Crest Factor (Tepe Faktörü), Skewness
    rms_vals = zeros(numFiles, 1);
    kurt_vals = zeros(numFiles, 1);
    crest_vals = zeros(numFiles, 1);
    skew_vals = zeros(numFiles, 1);
    
    disp('Zaman alanı öznitelikleri çıkarılıyor...');
    for i = 1:numFiles
        data = load(fullfile(datasetPath, files(i).name));
        sig = data(:, targetColumn);
        
        rms_vals(i) = rms(sig);
        kurt_vals(i) = kurtosis(sig);
        crest_vals(i) = max(abs(sig)) / rms(sig); % Crest Factor
        skew_vals(i) = skewness(sig);            % Skewness
    end
    
    raw_features = [rms_vals, kurt_vals, crest_vals, skew_vals];
    
    % 3. Adım: Özellikleri Birleştirme (Feature Fusion via PCA)
    Normalized_Features = zscore(raw_features);
    [~, score] = pca(Normalized_Features);
    PC1 = score(:, 1);
    
    % Yön kontrolü (Arıza anında düşüş veya artış trendini sabitleme)
    if mean(PC1(end-50:end)) > mean(PC1(1:50))
        PC1 = -PC1;
    end
    
    % 0 ile 1 arasında normalize etme ve pürüzsüzleştirme
    HI_raw = (PC1 - min(PC1)) / (max(PC1) - min(PC1));
    HI_fused = movmean(HI_raw, 15);
    
    fprintf('Öznitelik çıkarımı ve sağlık göstergesi (HI) matrisi başarıyla oluşturuldu.\n');
end