classdef BearingApp < matlab.apps.AppBase
    properties (Access = public)
        UIFigure      matlab.ui.Figure
        StatusLabel   matlab.ui.control.Label
        StopButton    matlab.ui.control.Button
        StartButton   matlab.ui.control.Button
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
            % Self-locate the repo root and add it to the MATLAB path so
            % resolveDatasetPath.m is found regardless of how MATLAB was
            % launched (independent of startup.m having run already).
            thisFileFolder = fileparts(mfilename('fullpath')); % .../app
            repoRoot = fileparts(thisFileFolder);
            if isfolder(repoRoot) && ~contains(path, repoRoot)
                addpath(repoRoot);
            end

            if ~isempty(app.SimTimer) && isvalid(app.SimTimer)
                stop(app.SimTimer);
                delete(app.SimTimer);
            end

            deploymentFile = fullfile(thisFileFolder, 'PdM_Deployment_v3.mat');
            if ~isfile(deploymentFile)
                uialert(app.UIFigure, 'Deployment package not found!', 'Error');
                return;
            end

            load(deploymentFile, 'trainedNet', 'min_vals', 'range_vals', 'windowSize');
            app.TrainedNet = trainedNet;
            app.MinVals = min_vals;
            app.RangeVals = range_vals;
            app.WindowSize = windowSize;

            selectedTest = app.TestDropDown.Value;
            try
                datasetPath = resolveDatasetPath(selectedTest);
            catch ME
                uialert(app.UIFigure, ME.message, 'Error');
                return;
            end

            app.StatusLabel.Text = sprintf('Loading %s...', selectedTest);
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

            app.StatusLabel.Text = 'Ready';
        end

        function localUpdateStep(app)
            if app.CurrentStep > app.TotalSteps
                stop(app.SimTimer);
                app.StatusLabel.Text = 'DONE (0.0)';
                return;
            end

            raw_window = app.RawFeatures(app.CurrentStep - app.WindowSize + 1 : app.CurrentStep, :);

            min_v = app.MinVals(:)';
            range_v = app.RangeVals(:)';

            norm_window = (raw_window - min_v) ./ range_v;
            if size(norm_window, 2) > 4
                norm_window = norm_window(:, 1:4);
            end

            % predict() expects [numFeatures x windowSize] -> transpose
            pred_norm = predict(app.TrainedNet, norm_window', 'ExecutionEnvironment', 'cpu');
            predRUL = max(0, pred_norm * app.MaxRUL);

            app.RULHistory(end+1) = predRUL;

            % Top chart: raw sensor signal
            plot(app.UIAxes, 1:app.CurrentStep, app.RawFeatures(1:app.CurrentStep, 1), 'LineWidth', 1.2);
            grid(app.UIAxes, 'on');
            title(app.UIAxes, sprintf('%s | Step: %d / %d', app.TestDropDown.Value, app.CurrentStep, app.TotalSteps));
            ylabel(app.UIAxes, 'Amplitude');

            % Bottom chart: predicted Remaining Useful Life (RUL)
            plot(app.UIAxes2, app.WindowSize : app.CurrentStep, app.RULHistory, 'r-', 'LineWidth', 1.5);
            grid(app.UIAxes2, 'on');
            title(app.UIAxes2, 'Remaining Useful Life (RUL) Prediction');
            ylabel(app.UIAxes2, 'RUL');

            app.StatusLabel.Text = sprintf('RUL: %.1f', predRUL);
            app.CurrentStep = app.CurrentStep + 1;
        end

        function StartButtonPushed(app, event)
            if isempty(app.TrainedNet) || (isempty(app.SimTimer) || ~isvalid(app.SimTimer))
                startupFcn(app);
            end
            if ~isempty(app.SimTimer) && strcmp(app.SimTimer.Running, 'off')
                start(app.SimTimer);
            end
        end

        function StopButtonPushed(app, event)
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

            % Top chart: sensor data
            app.UIAxes = uiaxes(app.UIFigure);
            title(app.UIAxes, 'Sensor Data')
            app.UIAxes.Position = [42 300 550 200];

            % Bottom chart: RUL prediction
            app.UIAxes2 = uiaxes(app.UIFigure);
            title(app.UIAxes2, 'Remaining Useful Life (RUL)')
            app.UIAxes2.Position = [42 140 550 130];

            % Dataset selector
            app.TestDropDown = uidropdown(app.UIFigure);
            app.TestDropDown.Items = {'1st_test', '2nd_test', '4th_test'};
            app.TestDropDown.Position = [42 90 100 22];
            app.TestDropDown.Value = '1st_test';
            app.TestDropDown.ValueChangedFcn = @(btn,event) TestDropDownValueChanged(app,event);

            app.StartButton = uibutton(app.UIFigure, 'push');
            app.StartButton.ButtonPushedFcn = @(btn,event) StartButtonPushed(app,event);
            app.StartButton.Position = [152 85 90 30];
            app.StartButton.Text = 'Start';

            app.StopButton = uibutton(app.UIFigure, 'push');
            app.StopButton.ButtonPushedFcn = @(btn,event) StopButtonPushed(app,event);
            app.StopButton.Position = [252 85 90 30];
            app.StopButton.Text = 'Stop';

            app.StatusLabel = uilabel(app.UIFigure);
            app.StatusLabel.Position = [362 90 200 22];
            app.StatusLabel.Text = 'Status: Waiting';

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
