% =========================================================================
% v4.0 CANLI SİMÜLASYON VE AKIŞ MOTORU (ONLINE INFERENCE LOOP)
% =========================================================================
clc; clear; close all;

% Bu script hangi klasorden calistirilirsa calistirilsin,
% resolveDatasetPath.m'e erisebilmek icin repo kokunu kendisi
% bulup MATLAB path'ine ekler.
thisFileFolder = fileparts(mfilename('fullpath')); % .../legacy
repoRoot = fileparts(thisFileFolder);               % repo koku
if isfolder(repoRoot) && ~contains(path, repoRoot)
    addpath(repoRoot);
end

% 1. DAĞITIM PAKETİNİ (MODELİ) YÜKLE
deploymentFilename = 'PdM_Deployment_v3.mat';
if ~isfile(deploymentFilename)
    error('Deployment paketi bulunamadı! Önce v3 eğitimini tamamlayıp modeli kaydedin.');
end
load(deploymentFilename, 'trainedNet', 'min_vals', 'range_vals', 'windowSize');
fprintf('Canlı simülasyon paketi yüklendi. Modül hazır.\n');

% 2. TEST VERİSİNİ YÜKLE (Simülasyon için)
% Gerçek sahada bu veri OPC UA veya TCP/IP üzerinden sensörden anlık gelir.
% repoRoot/datasets/1st_test içinde aranır, hardcoded yol yok
datasetPath = resolveDatasetPath('1st_test');
[~, ~, raw_features] = extractFeaturesAdvanced(datasetPath);

totalSteps = size(raw_features, 1);
max_RUL = totalSteps - windowSize; % RUL geri dönüşüm katsayısı

fprintf('Simülasyon başlatılıyor. Toplam %d veri noktası akacak...\n\n', totalSteps);
pause(2); % Başlamadan önce kısa bir duraklama

% 3. CANLI AKIŞ DÖNGÜSÜ (ONLINE INFERENCE LOOP)
for i = windowSize:totalSteps
    
    % a. Sensörden akan son 'windowSize' kadar veriyi al (Kayan pencere)
    % raw_current_window boyutu: [numFeatures x windowSize]
    raw_current_window = raw_features(i - windowSize + 1 : i, :)'; 
    
    % b. Modeli eğitirken kullandığımız katsayılarla normalizasyon
    current_window_normalized = (raw_current_window - min_vals) ./ range_vals;
    
    % c. LSTM ile Kalan Ömür Tahmini
    predicted_normalized = predict(trainedNet, current_window_normalized);
    predictedRUL = predicted_normalized * max_RUL; 
    
    % d. Mantıksal Güvenlik Kilidi (Negatif ömrü sıfırla)
    predictedRUL = max(0, predictedRUL);
    
    % e. Konsol Arayüzüne Canlı Yazdırma (Eski satırı silerek üstüne yazar)
    fprintf('Zaman Adımı: %d / %d | Tahmini Kalan Ömür (RUL): %.1f adım    \r', i, totalSteps, predictedRUL);
    
    % f. Sensör frekansını taklit eden gecikme (Örn: 100 Hz = 0.01 sn)
    pause(0.01); 
end

fprintf('\n\nMakine durdu veya veri akışı kesildi.\n');