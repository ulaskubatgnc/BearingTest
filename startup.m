% Bu script, MATLAB Current Folder bu repo kokune ayarlandiginda
% MATLAB tarafindan OTOMATIK calistirilir (MATLAB'in standart davranisi).
%
% Amac: app/, training/, legacy/ alt klasorlerini ve resolveDatasetPath.m'i
% otomatik olarak MATLAB path'ine eklemek. Boylece kullanici hangi
% alt klasordeki script'i calistirirsa calistirsin, digerlerine erisim olur.

repoRoot = fileparts(mfilename('fullpath'));

addpath(repoRoot);
addpath(fullfile(repoRoot, 'app'));
addpath(fullfile(repoRoot, 'training'));
addpath(fullfile(repoRoot, 'legacy'));

fprintf('[startup] Proje klasorleri MATLAB path''ine eklendi.\n');
