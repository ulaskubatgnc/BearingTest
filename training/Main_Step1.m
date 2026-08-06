% =========================================================================
% GELİŞMİŞ VE ÇOKLU VERİ SETİ DESTEKLİ KESTİRİMCİ BAKIM PLATFORMU (v3.0)
% =========================================================================
clc; clear; close all;

% Bu script hangi klasorden calistirilirsa calistirilsin,
% resolveDatasetPath.m'e erisebilmek icin repo kokunu kendisi
% bulup MATLAB path'ine ekler.
thisFileFolder = fileparts(mfilename('fullpath')); % .../training
repoRoot = fileparts(thisFileFolder);               % repo koku
if isfolder(repoRoot) && ~contains(path, repoRoot)
    addpath(repoRoot);
end

% --- 3. KISIM: ÇOKLU VERİ SETİ SEÇİM MERKEZİ ---
selectedDataset = '1st_test';   % '1st_test' | '2nd_test' | '4th_test'

% repoRoot/datasets/<selectedDataset> içinde aranır, hardcoded yol yok
datasetPath = resolveDatasetPath(selectedDataset);

windowSize = 50; % LSTM hafıza penceresi
fprintf('=== SEÇİLEN VERİ SETİ: %s İÇİN v3.0 MULTIVARIATE SİSTEM BAŞLATILIYOR ===\n', selectedDataset);

% 1. Adım: Otonom Veri Okuma ve Çoklu Öznitelik Çıkarımı
[HI_smoothed, targetCol, raw_features] = extractFeaturesAdvanced(datasetPath);

% 2. Adım: Çok Değişkenli (Multivariate) Kayan Pencere Matrisleri
% DİKKAT: Artık HI_final yerine raw_features matrisini kullanıyoruz.
[XTrain, YTrain, wSize] = prepareLSTMDataMultivariate(raw_features, windowSize);

% 3. Adım: Çok Boyutlu Normalizasyon ve Derin LSTM Eğitimi
[trainedNet, predictedRUL, min_vals, range_vals] = trainAndPredictLSTM(XTrain, YTrain, raw_features, windowSize);

% --- 4. ADIM: DEPLOYMENT (DAĞITIM) İÇİN MODELİ DİSKE KAYDET ---
% Model her zaman app/ klasorune kaydedilir (Current Folder'dan bagimsiz)
repoRoot = fileparts(mfilename('fullpath'));  % training/ klasoru
repoRoot = fileparts(repoRoot);               % bir ust -> repo koku
deploymentFilename = fullfile(repoRoot, 'app', 'PdM_Deployment_v3.mat');
save(deploymentFilename, 'trainedNet', 'min_vals', 'range_vals', 'windowSize');
fprintf('Canlı simülasyon paketi diske başarıyla kaydedildi: %s\n', deploymentFilename);

fprintf('=== TÜM İYİLEŞTİRME ADIMLARI BAŞARIYLA TAMAMLANDI ===\n');