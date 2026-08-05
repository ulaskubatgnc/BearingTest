function [XTrain, YTrain, windowSize] = prepareLSTMData(HI_smoothed, windowSize)
    % LSTM Eğitimi İçin Kayan Pencere (Sliding Window) Oluşturucu
    
    if nargin < 2
        windowSize = 50; % Varsayılan pencere boyutu (son 50 zaman adımı)
    end
    
    totalLength = length(HI_smoothed);
    numSamples = totalLength - windowSize;
    
    XTrain = cell(numSamples, 1);
    YTrain = zeros(numSamples, 1);
    
    for i = 1:numSamples
        % Kayan pencere: i. adımdan i + windowSize - 1'inci adıma kadar olan kesit
        XTrain{i} = HI_smoothed(i : i + windowSize - 1)';
        
        % Hedef RUL: O andan veri setinin sonuna (arıza anına) kadar kalan adım sayısı
        YTrain(i) = totalLength - (i + windowSize - 1);
    end
    
    fprintf('LSTM için %d adet eğitim örneği (pencere) oluşturuldu.\n', numSamples);
end