function [net, predictedRUL, min_vals, range_vals] = trainAndPredictLSTM(XTrain, YTrain, raw_features, windowSize)
    % v3.0 Gelişmiş Multivariate LSTM Modeli: Derin Ağ ve Çok Boyutlu Normalizasyon
    
    if nargin < 4
        windowSize = 50;
    end
    
    numFeatures = size(raw_features, 2); % Girdi kanal sayısını dinamik olarak al
    
    % --- 1. HEDEF VE GİRİŞ NORMALİZASYONU ---
    max_RUL = max(YTrain);
    YTrain_normalized = YTrain / max_RUL;
    
    % Çok boyutlu girdi pencerelerini (cell array) 0-1 aralığına ölçekle
    % Her bir özniteliğin kendi min ve max değerleri bulunur [numFeatures x 1] vektörü
    min_vals = min(raw_features, [], 1)'; 
    max_vals = max(raw_features, [], 1)'; 
    range_vals = max_vals - min_vals;
    range_vals(range_vals == 0) = 1; % Sıfıra bölme (NaN) hatasını önle
    
    XTrain_normalized = cell(size(XTrain));
    for i = 1:length(XTrain)
        % XTrain{i} boyutu: [numFeatures x windowSize]
        % Sütun bazlı normalizasyon (Broadcasting)
        XTrain_normalized{i} = (XTrain{i} - min_vals) ./ range_vals;
    end
    
    % --- 2. DOĞRULAMA VERİ SETİ (Validation Split) - RASTGELE KARIŞTIRILMIŞ ---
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
    
    % --- 3. LSTM AĞ MİMARİSİ (MULTIVARIATE & DERİNLEŞTİRİLMİŞ) ---
    layers = [ ...
        sequenceInputLayer(numFeatures)         % Giriş kanalı 1'den numFeatures'a çıkarıldı          
        lstmLayer(128, 'OutputMode', 'last')    % Gizli nöron sayısı 64'ten 128'e çıkarıldı 
        dropoutLayer(0.2)                       % Aşırı ezberlemeyi önlemek için %20 Dropout
        fullyConnectedLayer(64)                 % Ara karar katmanı kapasitesi artırıldı
        reluLayer                               
        fullyConnectedLayer(1)                  
        regressionLayer];                       
      
    % --- 4. ÖĞRENME ORANI DÜŞÜŞÜ (DECAY) AYARLARI ---
    initialLearnRate = 0.01;
    learnRateSchedule = 'piecewise';
    learnRateDropPeriod = 20;  
    learnRateDropFactor = 0.5; 
      
    % --- 5. EĞİTİM SEÇENEKLERİ (Kesintisiz 40 Tur Eğitim) ---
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
      
    % --- 6. AĞIN EĞİTİLMESİ ---
    fprintf('Multivariate LSTM Modeli (%d Öznitelik) eğitiliyor...\n', numFeatures);
    net = trainNetwork(X_train_set, Y_train_set, layers, options);
    
    % --- 7. CANLI TAHMİN ---
    % Canlı tahmin penceresini çok boyutlu matris üzerinden çek ve normalize et
    raw_current_window = raw_features(end - windowSize + 1 : end, :)'; % [numFeatures x windowSize]
    current_window_normalized = (raw_current_window - min_vals) ./ range_vals;
    
    predicted_normalized = predict(net, current_window_normalized);
    predictedRUL = predicted_normalized * max_RUL;
    predictedRUL = max(0, predictedRUL); % Eksi ömür değerlerini sıfırla
    
    fprintf('\n--- NİHAİ TAHMİN SONUCU --INH--\n');
    fprintf('Modelin Tahmin Ettiği Kalan Ömür (RUL): %.1f adım\n', predictedRUL);
end

