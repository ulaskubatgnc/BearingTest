% =========================================================================
% GELİŞMİŞ VE ÇOKLU VERİ SETİ DESTEKLİ KESTİRİMCİ BAKIM PLATFORMU
% =========================================================================

clc; clear; close all;

% --- 3. KISIM: ÇOKLU VERİ SETİ SEÇİM MERKEZİ ---
% İleride buraya '1st_test' veya farklı bir klasör yolu yazarak 
% aynı algoritmayı başka test setleri üzerinde de koşturabilirsin.
selectedDataset = '1st_test'; 

if strcmp(selectedDataset, '2nd_test')
    datasetPath = 'C:\Users\Ulaş Kubat\Documents\MATLAB\2nd_test';
elseif strcmp(selectedDataset, '1st_test')
    datasetPath = 'C:\Users\Ulaş Kubat\Documents\MATLAB\1st_test';
else
    error('Geçersiz veri seti seçimi!');
end

windowSize = 50; % LSTM hafıza penceresi

fprintf('=== SEÇİLEN VERİ SETİ: %s İÇİN SİSTEM BAŞLATILIYOR ===\n', selectedDataset);

% 1. Adım: Otonom Veri Okuma ve Çoklu Öznitelik Çıkarımı
[HI_smoothed, targetCol, raw_features] = extractFeaturesAdvanced(datasetPath);

% 2. Adım: LSTM Ağı İçin Kayan Pencere (Sliding Window) Matrisleri
[XTrain, YTrain, wSize] = prepareLSTMData(HI_smoothed, windowSize);

% 3. Adım: Hedef Normalizasyonu ve Validasyon Destekli LSTM Eğitimi & Tahmin
[trainedNet, predictedRUL] = trainAndPredictLSTM(XTrain, YTrain, HI_smoothed, windowSize);

fprintf('=== TÜM İYİLEŞTİRME ADIMLARI BAŞARIYLA TAMAMLANDI ===\n');