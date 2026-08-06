function datasetPath = resolveDatasetPath(testName)
    % Resolves the path to a dataset folder relative to the repo root,
    % regardless of where the repo is cloned or what MATLAB's Current
    % Folder is set to.
    %
    % Expected repo structure:
    %   repo-root/
    %       app/        (BearingApp.m, extractFeaturesAdvanced.m, ...)
    %       training/   (Main_Step1.m, ...)
    %       legacy/     (Live_Simulation_v4.m, ...)
    %       datasets/   (1st_test/, 2nd_test/, 4th_test/  -- gitignored)
    %
    % Usage:
    %   datasetPath = resolveDatasetPath('1st_test');

    repoRoot = fileparts(mfilename('fullpath')); % this file lives at repo root
    datasetPath = fullfile(repoRoot, 'datasets', testName);

    if ~isfolder(datasetPath)
        error(['Dataset folder not found: %s\n' ...
               'Download the IMS Bearing dataset and place it here:\n' ...
               '  %s\n' ...
               '(See "Getting Started" in README.md.)'], ...
               datasetPath, datasetPath);
    end
end
