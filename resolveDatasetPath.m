function datasetPath = resolveDatasetPath(testName)
    % REPO KOKUNE GORE TASINABILIR VERI SETI YOLU COZUCU
    %
    % Bu fonksiyon, cagiran .m dosyasinin kendi konumunu (mfilename) baz
    % alarak repo kokunu bulur ve oradan 'datasets/<testName>' klasorune
    % gider. Boylece hicbir yerde sabit (hardcoded) kullanici/diskyolu
    % kalmaz; repo hangi bilgisayarda, hangi klasorde olursa olsun calisir.
    %
    % Beklenen repo yapisi:
    %   repo-kok/
    %       app/          (BearingApp.m, extractFeaturesAdvanced.m, ...)
    %       training/     (Main_Step1.m, ...)
    %       legacy/       (Live_Simulation_v4.m, ...)
    %       datasets/     (1st_test/, 2nd_test/, 4th_test/  -- .gitignore'da)
    %
    % Kullanim:
    %   datasetPath = resolveDatasetPath('1st_test');

    % Bu fonksiyonun bulundugu klasor = repo koku (dosyayi repo-kok/ altina koy)
    repoRoot = fileparts(mfilename('fullpath'));

    datasetPath = fullfile(repoRoot, 'datasets', testName);

    if ~isfolder(datasetPath)
        error(['Veri seti klasoru bulunamadi: %s\n' ...
               'Cozum: IMS Bearing verisini indirip su klasore koyun:\n' ...
               '  %s\n' ...
               '(README.md dosyasindaki "Getting Started" bolumune bakin.)'], ...
               datasetPath, fullfile(repoRoot, 'datasets', testName));
    end
end
