function [net, predictedRUL] = trainAndPredictLSTM(XTrain, YTrain, HI_smoothed, windowSize)
    % Gelişmiş LSTM Modeli: Girdi/Hedef Normalizasyonu, Validasyon ve LR Decay Destekli
    
    if nargin < 4
        windowSize = 50;
    end
    
    % --- 1. HEDEF VE GİRİŞ NORMALİZASYONU ---
    max_RUL = max(YTrain);
    YTrain_normalized = YTrain / max_RUL;
    
    % Girdi pencerelerini (cell array) 0-1 aralığına güvenli bir şekilde ölçekle
    min_val = min(HI_smoothed);
    max_val = max(HI_smoothed);
    
    XTrain_normalized = cell(size(XTrain));
    for i = 1:length(XTrain)
        if (max_val - min_val) ~= 0
            XTrain_normalized{i} = (XTrain{i} - min_val) / (max_val - min_val);
        else
            XTrain_normalized{i} = XTrain{i};
        end
    end
    
    % --- 2. DOĞRULAMA VERİ SETİ (Validation Split) ---
    numSamples = length(YTrain_normalized);
    valRatio = 0.15; 
    splitIdx = round(numSamples * (1 - valRatio));
    
    X_train_set = XTrain_normalized(1:splitIdx);
    Y_train_set = YTrain_normalized(1:splitIdx);
    
    X_val_set = XTrain_normalized(splitIdx+1:end);
    Y_val_set = YTrain_normalized(splitIdx+1:end);
    
    % --- 3. LSTM AĞ MİMARİSİ ---
    layers = [ ...
        sequenceInputLayer(1)                   
        lstmLayer(64, 'OutputMode', 'last')     
        fullyConnectedLayer(32)                 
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
    fprintf('LSTM Modeli kesintisiz 40 epoch boyunca eğitiliyor...\n');
    net = trainNetwork(X_train_set, Y_train_set, layers, options);
    
    % --- 7. CANLI TAHMİN ---
    % Canlı tahmin penceresini de aynı ölçekleme mantığıyla normalize et
    raw_current_window = HI_smoothed(end - windowSize + 1 : end)';
    if (max_val - min_val) ~= 0
        current_window_normalized = (raw_current_window - min_val) / (max_val - min_val);
    else
        current_window_normalized = raw_current_window;
    end
    
    predicted_normalized = predict(net, current_window_normalized);
    predictedRUL = predicted_normalized * max_RUL;
    
    fprintf('\n--- NİHAİ TAHMİN SONUCU --INH--\n');
    fprintf('Modelin Tahmin Ettiği Kalan Ömür (RUL): %.1f adım\n', predictedRUL);
end
