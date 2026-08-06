function [XTrain, YTrain, windowSize] = prepareLSTMDataMultivariate(featuresMatrix, windowSize)
    % Çok Değişkenli (Multivariate) LSTM Eğitimi İçin Kayan Pencere Oluşturucu
    
    if nargin < 2
        windowSize = 50; 
    end
    
    % featuresMatrix boyutu: [Toplam Zaman Adımı x Öznitelik Sayısı] olmalıdır.
    totalLength = size(featuresMatrix, 1);
    numFeatures = size(featuresMatrix, 2);
    numSamples = totalLength - windowSize;
    
    XTrain = cell(numSamples, 1);
    YTrain = zeros(numSamples, 1);
    
    for i = 1:numSamples
        % 1. Adım: Matrisin içinden [windowSize x numFeatures] boyutlarında kesit al
        windowBlock = featuresMatrix(i : i + windowSize - 1, :);
        
        % 2. Adım: MATLAB'in beklediği [numFeatures x windowSize] formatına çevir (Devrik matris)
        XTrain{i} = windowBlock';
        
        % 3. Adım: Hedef RUL (Kalan Ömür) - Doğru formül korunmuştur
        YTrain(i) = totalLength - (i + windowSize - 1);
    end
    
    fprintf('Çok Değişkenli LSTM için %d adet eğitim penceresi (Her biri %d öznitelik içerir) oluşturuldu.\n', numSamples, numFeatures);
end
