% =========================================================================
% GELİŞMİŞ VE ÇOKLU VERİ SETİ DESTEKLİ KESTİRİMCİ BAKIM PLATFORMU (v3.0)
% =========================================================================
clc; clear; close all;

% --- 3. KISIM: ÇOKLU VERİ SETİ SEÇİM MERKEZİ ---
selectedDataset = '4th_test'; 

if strcmp(selectedDataset, '2nd_test')
    datasetPath = 'C:\Users\Ulaş Kubat\Documents\MATLAB\2nd_test';
elseif strcmp(selectedDataset, '1st_test')
    datasetPath = 'C:\Users\Ulaş Kubat\Documents\MATLAB\1st_test';
elseif strcmp(selectedDataset, '4th_test')
    datasetPath = 'C:\Users\Ulaş Kubat\Documents\MATLAB\4th_test\txt';
else
    error('Geçersiz veri seti seçimi!');
end

windowSize = 50; % LSTM hafıza penceresi
fprintf('=== SEÇİLEN VERİ SETİ: %s İÇİN v3.0 MULTIVARIATE SİSTEM BAŞLATILIYOR ===\n', selectedDataset);

% 1. Adım: Otonom Veri Okuma ve Çoklu Öznitelik Çıkarımı
[HI_smoothed, targetCol, raw_features] = extractFeaturesAdvanced(datasetPath);

% 2. Adım: Çok Değişkenli (Multivariate) Kayan Pencere Matrisleri
% DİKKAT: Artık HI_final yerine raw_features matrisini kullanıyoruz.
[XTrain, YTrain, wSize] = prepareLSTMDataMultivariate(raw_features, windowSize);

% 3. Adım: Çok Boyutlu Normalizasyon ve Derin LSTM Eğitimi
[trainedNet, predictedRUL] = trainAndPredictLSTM(XTrain, YTrain, raw_features, windowSize);

fprintf('=== TÜM İYİLEŞTİRME ADIMLARI BAŞARIYLA TAMAMLANDI ===\n');
