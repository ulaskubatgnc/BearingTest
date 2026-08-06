% Runs automatically when MATLAB starts with this folder as the
% Current Folder. Adds the project subfolders to the MATLAB path so
% scripts in app/, training/, and legacy/ can find each other.

repoRoot = fileparts(mfilename('fullpath'));

addpath(repoRoot);
addpath(fullfile(repoRoot, 'app'));
addpath(fullfile(repoRoot, 'training'));
addpath(fullfile(repoRoot, 'legacy'));

fprintf('[startup] Project folders added to MATLAB path.\n');
