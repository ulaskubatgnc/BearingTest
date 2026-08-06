classdef BearingApp < matlab.apps.AppBase
    properties (Access = public)
        UIFigure      matlab.ui.Figure
        DurumLabel    matlab.ui.control.Label
        DurdurButton  matlab.ui.control.Button
        BalatButton   matlab.ui.control.Button
        TestDropDown  matlab.ui.control.DropDown
        UIAxes        matlab.ui.control.UIAxes
        UIAxes2       matlab.ui.control.UIAxes
    end
    
    properties (Access = private)
        SimTimer        
        TrainedNet      
        MinVals         
        RangeVals       
        WindowSize      
        RawFeatures     
        CurrentStep     
        TotalSteps      
        MaxRUL
        RULHistory
    end
    
    methods (Access = private)
        
        function startupFcn(app)
            % Bu App hangi klasorden calistirilirsa calistirilsin,
            % resolveDatasetPath.m'e erisebilmek icin repo kokunu
            % kendisi bulup MATLAB path'ine ekler (startup.m'in daha
            % once calismis olmasina bagimli degildir).
            thisFileFolder = fileparts(mfilename('fullpath')); % .../app
            repoRoot = fileparts(thisFileFolder);               % repo koku
            if isfolder(repoRoot) && ~contains(path, repoRoot)
                addpath(repoRoot);
            end

            % Eğer timer çalışıyorsa önce durdur ve temizle
            if ~isempty(app.SimTimer) && isvalid(app.SimTimer)
                stop(app.SimTimer);
                delete(app.SimTimer);
            end
            
            deploymentFile = 'PdM_Deployment_v3.mat';
            if ~isfile(deploymentFile)
                uialert(app.UIFigure, 'Deployment paketi bulunamadı!', 'Hata');
                return;
            end
            
            load(deploymentFile, 'trainedNet', 'min_vals', 'range_vals', 'windowSize');
            app.TrainedNet = trainedNet;
            app.MinVals = min_vals;
            app.RangeVals = range_vals;
            app.WindowSize = windowSize;
            
            % Dropdown üzerinden seçilen test klasörünü dinamik al
            % (repoRoot/datasets/<selectedTest> içinde aranır, hardcoded yol yok)
            selectedTest = app.TestDropDown.Value;
            try
                datasetPath = resolveDatasetPath(selectedTest);
            catch ME
                uialert(app.UIFigure, ME.message, 'Hata');
                return;
            end

            app.DurumLabel.Text = sprintf('%s yükleniyor...', selectedTest);
            drawnow;
            
            [~, ~, raw_features] = extractFeaturesAdvanced(datasetPath);
            app.RawFeatures = raw_features;
            app.TotalSteps = size(raw_features, 1);
            app.MaxRUL = app.TotalSteps - app.WindowSize;
            app.CurrentStep = app.WindowSize;
            app.RULHistory = [];
            
            app.SimTimer = timer('ExecutionMode', 'fixedRate', ...
                                 'Period', 0.05, ...
                                 'TimerFcn', @(~,~) localUpdateStep(app));
                         
            app.DurumLabel.Text = 'Hazır';
        end
        
        function localUpdateStep(app)
            if app.CurrentStep > app.TotalSteps
                stop(app.SimTimer);
                app.DurumLabel.Text = 'BİTTİ (0.0)';
                return;
            end
            
            raw_window = app.RawFeatures(app.CurrentStep - app.WindowSize + 1 : app.CurrentStep, :);
            
            min_v = app.MinVals(:)';
            range_v = app.RangeVals(:)';
            
            norm_window = (raw_window - min_v) ./ range_v;
            if size(norm_window, 2) > 4
                norm_window = norm_window(:, 1:4);
            end
            
            pred_norm = predict(app.TrainedNet, norm_window', 'ExecutionEnvironment', 'cpu');
            predRUL = max(0, pred_norm * app.MaxRUL);
            
            app.RULHistory(end+1) = predRUL;
            
            % 1. Grafik: Sensör Verisi
            plot(app.UIAxes, 1:app.CurrentStep, app.RawFeatures(1:app.CurrentStep, 1), 'LineWidth', 1.2);
            grid(app.UIAxes, 'on');
            title(app.UIAxes, sprintf('%s | Adım: %d / %d', app.TestDropDown.Value, app.CurrentStep, app.TotalSteps));
            ylabel(app.UIAxes, 'Genlik');
            
            % 2. Grafik: Kalan Faydalı Ömür (RUL) Tahmini
            plot(app.UIAxes2, app.WindowSize : app.CurrentStep, app.RULHistory, 'r-', 'LineWidth', 1.5);
            grid(app.UIAxes2, 'on');
            title(app.UIAxes2, 'Kalan Faydalı Ömür (RUL) Tahmini');
            ylabel(app.UIAxes2, 'RUL');
            
            app.DurumLabel.Text = sprintf('RUL: %.1f', predRUL);
            app.CurrentStep = app.CurrentStep + 1;
        end
        
        function BalatButtonPushed(app, event)
            if isempty(app.TrainedNet) || (isempty(app.SimTimer) || ~isvalid(app.SimTimer))
                startupFcn(app);
            end
            if ~isempty(app.SimTimer) && strcmp(app.SimTimer.Running, 'off')
                start(app.SimTimer);
            end
        end
        
        function DurdurButtonPushed(app, event)
            if ~isempty(app.SimTimer) && strcmp(app.SimTimer.Running, 'on')
                stop(app.SimTimer);
            end
        end
        
        function TestDropDownValueChanged(app, event)
            startupFcn(app);
        end
        
        function createComponents(app)
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 640 540];
            app.UIFigure.Name = 'Bearing Predictive Maintenance';
            
            % Üst Grafik (Sensör Verisi)
            app.UIAxes = uiaxes(app.UIFigure);
            title(app.UIAxes, 'Sensör Verisi')
            app.UIAxes.Position = [42 300 550 200];
            
            % Alt Grafik (RUL Tahmini)
            app.UIAxes2 = uiaxes(app.UIFigure);
            title(app.UIAxes2, 'Kalan Faydalı Ömür (RUL)')
            app.UIAxes2.Position = [42 140 550 130];
            
            % Test Seçim Dropdown Menüsü
            app.TestDropDown = uidropdown(app.UIFigure);
            app.TestDropDown.Items = {'1st_test', '2nd_test','4th_test'};
            app.TestDropDown.Position = [42 90 100 22];
            app.TestDropDown.Value = '1st_test';
            app.TestDropDown.ValueChangedFcn = @(btn,event) TestDropDownValueChanged(app,event);
            
            app.BalatButton = uibutton(app.UIFigure, 'push');
            app.BalatButton.ButtonPushedFcn = @(btn,event) BalatButtonPushed(app,event);
            app.BalatButton.Position = [152 85 90 30];
            app.BalatButton.Text = 'Başlat';
            
            app.DurdurButton = uibutton(app.UIFigure, 'push');
            app.DurdurButton.ButtonPushedFcn = @(btn,event) DurdurButtonPushed(app,event);
            app.DurdurButton.Position = [252 85 90 30];
            app.DurdurButton.Text = 'Durdur';
            
            app.DurumLabel = uilabel(app.UIFigure);
            app.DurumLabel.Position = [362 90 200 22];
            app.DurumLabel.Text = 'Durum: Bekleniyor';
            
            app.UIFigure.Visible = 'on';
        end
    end
    
    methods (Access = public)
        function app = BearingApp
            createComponents(app)
            startupFcn(app);
            if nargout == 0
                clear app
            end
        end
        
        function delete(app)
            if ~isempty(app.SimTimer) && isvalid(app.SimTimer)
                stop(app.SimTimer);
                delete(app.SimTimer);
            end
            delete(app.UIFigure)
        end
    end
end