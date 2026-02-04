%% test_all_matpower_cases.m
% MATPOWERの全テストケース（約60ケース）にBus Inertia推定を適用
% 論文式(2)-(3)に基づく発電機インピーダンス考慮版
%
% 必要: MATPOWER (https://matpower.org/)

clear; clc; close all;
addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('================================================================\n');
fprintf('  MATPOWER All Test Cases - Bus Inertia Estimation\n');
fprintf('  論文: Assessment of Bus Inertia (IEEE Trans. PD, 2023)\n');
fprintf('================================================================\n\n');

%% Check MATPOWER installation
if ~exist('loadcase', 'file')
    error(['MATPOWER not found. Please install MATPOWER and add to path.\n' ...
           'Download: https://matpower.org/']);
end

%% Define all MATPOWER test cases
% Standard IEEE/other test cases included in MATPOWER
caseNames = {...
    'case4gs', 'case5', 'case6ww', 'case9', 'case9Q', 'case9target', ...
    'case14', 'case_ieee14', 'case24_ieee_rts', ...
    'case30', 'case_ieee30', 'case30pwl', 'case30Q', ...
    'case33bw', 'case39', 'case57', ...
    'case89pegase', 'case118', 'case_ieee118', 'case145', ...
    'case_RTS_GMLC', 'case300', ...
    'case1354pegase', 'case1888rte', 'case1951rte', ...
    'case2383wp', 'case2736sp', 'case2737sop', 'case2746wop', 'case2746wp', ...
    'case2848rte', 'case2868rte', 'case2869pegase', ...
    'case3012wp', 'case3120sp', 'case3375wp', ...
    'case6468rte', 'case6470rte', 'case6495rte', 'case6515rte', ...
    'case9241pegase', ...
    'case_ACTIVSg200', 'case_ACTIVSg500', 'case_ACTIVSg2000', ...
    'case_ACTIVSg10k', 'case_ACTIVSg25k', 'case_ACTIVSg70k', ...
    'case3', 'case4', 'case12da', 'case16am', 'case16ci', ...
    'case17me', 'case18', 'case22', 'case28da', 'case33mg', ...
    'case34sa', 'case38si', 'case51ga', 'case51he', ...
    'case69', 'case74ds', 'case85', 'case94pi', 'case118zh', ...
    'case136ma', 'case141', 'case_SyntheticUSA'};

%% Filter available cases
availableCases = {};
for i = 1:length(caseNames)
    try
        % Check if case function exists
        if exist(caseNames{i}, 'file') == 2
            availableCases{end+1} = caseNames{i};
        end
    catch
    end
end

fprintf('Found %d available MATPOWER cases.\n\n', length(availableCases));

%% Process all cases
results = struct();
results.caseName = {};
results.nBus = [];
results.nGen = [];
results.nLoad = [];
results.H_G_total = [];
results.H_B_min = [];
results.H_B_max = [];
results.H_B_mean = [];
results.H_B_std = [];
results.Sysstr = [];
results.ratio = [];
results.time = [];
results.status = {};

for i = 1:length(availableCases)
    caseName = availableCases{i};
    fprintf('Processing [%2d/%2d]: %-25s ... ', i, length(availableCases), caseName);

    try
        tic;

        % Load MATPOWER case
        mpc = loadcase(caseName);

        % Extract data
        nBus = size(mpc.bus, 1);

        % Skip very large cases (> 10000 buses) to avoid memory issues
        if nBus > 10000
            fprintf('SKIPPED (too large: %d buses)\n', nBus);
            results.caseName{end+1} = caseName;
            results.nBus(end+1) = nBus;
            results.nGen(end+1) = NaN;
            results.nLoad(end+1) = NaN;
            results.H_G_total(end+1) = NaN;
            results.H_B_min(end+1) = NaN;
            results.H_B_max(end+1) = NaN;
            results.H_B_mean(end+1) = NaN;
            results.H_B_std(end+1) = NaN;
            results.Sysstr(end+1) = NaN;
            results.ratio(end+1) = NaN;
            results.time(end+1) = NaN;
            results.status{end+1} = 'SKIPPED';
            continue;
        end

        % Get bus indices
        busIdx = mpc.bus(:, 1);

        % Generator buses
        genBusOrig = mpc.gen(:, 1);
        [~, genBusIdx] = ismember(genBusOrig, busIdx);
        genBusIdx = unique(genBusIdx);
        genBusIdx = genBusIdx(genBusIdx > 0);

        nGen = length(genBusIdx);

        % Load buses (all non-generator buses)
        loadBusIdx = setdiff(1:nBus, genBusIdx)';
        nLoad = length(loadBusIdx);

        if nLoad == 0
            fprintf('SKIPPED (no load buses)\n');
            results.caseName{end+1} = caseName;
            results.nBus(end+1) = nBus;
            results.nGen(end+1) = nGen;
            results.nLoad(end+1) = 0;
            results.H_G_total(end+1) = NaN;
            results.H_B_min(end+1) = NaN;
            results.H_B_max(end+1) = NaN;
            results.H_B_mean(end+1) = NaN;
            results.H_B_std(end+1) = NaN;
            results.Sysstr(end+1) = NaN;
            results.ratio(end+1) = NaN;
            results.time(end+1) = NaN;
            results.status{end+1} = 'NO_LOAD';
            continue;
        end

        % Build Ybus from MATPOWER
        [Ybus, ~, ~] = makeYbus(mpc);
        Ybus = full(Ybus);

        % Voltage profile
        Vm = mpc.bus(:, 8);  % Voltage magnitude
        Va = mpc.bus(:, 9);  % Voltage angle (degrees)
        V = Vm .* exp(1j * deg2rad(Va));

        % Generator inertia (estimate if not provided)
        % MATPOWER doesn't have H in standard format, estimate from capacity
        Pgen = mpc.gen(:, 2);  % Active power output
        Sbase = mpc.baseMVA;

        % Estimate H based on generator size (typical values)
        % Small: 2-4s, Medium: 4-6s, Large: 6-10s
        H_G = zeros(nGen, 1);
        for g = 1:nGen
            gIdx = genBusIdx(g);
            % Find generators at this bus
            genAtBus = find(mpc.gen(:, 1) == busIdx(gIdx));
            Ptotal = sum(mpc.gen(genAtBus, 9));  % Sum of Pmax

            if Ptotal > 500
                H_G(g) = 6 + 4*rand();  % Large unit: 6-10s
            elseif Ptotal > 100
                H_G(g) = 4 + 2*rand();  % Medium: 4-6s
            else
                H_G(g) = 2 + 2*rand();  % Small: 2-4s
            end
        end

        % Generator impedance (X'd typical range)
        X_d = 0.15 + 0.1*rand(nGen, 1);
        Z_g = 1j * X_d;

        % Run bus inertia estimation (quiet mode for batch processing)
        [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(...
            Ybus, V, H_G, genBusIdx, loadBusIdx, Z_g, true);

        elapsed = toc;

        % Store results
        results.caseName{end+1} = caseName;
        results.nBus(end+1) = nBus;
        results.nGen(end+1) = nGen;
        results.nLoad(end+1) = nLoad;
        results.H_G_total(end+1) = sum(H_G);
        results.H_B_min(end+1) = min(H_B);
        results.H_B_max(end+1) = max(H_B);
        results.H_B_mean(end+1) = mean(H_B);
        results.H_B_std(end+1) = std(H_B);
        results.Sysstr(end+1) = Sysstr;
        results.ratio(end+1) = max(H_B) / max(min(H_B), 1e-10);
        results.time(end+1) = elapsed;
        results.status{end+1} = 'OK';

        fprintf('OK (%d buses, %.2fs)\n', nBus, elapsed);

    catch ME
        fprintf('ERROR: %s\n', ME.message);
        results.caseName{end+1} = caseName;
        results.nBus(end+1) = NaN;
        results.nGen(end+1) = NaN;
        results.nLoad(end+1) = NaN;
        results.H_G_total(end+1) = NaN;
        results.H_B_min(end+1) = NaN;
        results.H_B_max(end+1) = NaN;
        results.H_B_mean(end+1) = NaN;
        results.H_B_std(end+1) = NaN;
        results.Sysstr(end+1) = NaN;
        results.ratio(end+1) = NaN;
        results.time(end+1) = NaN;
        results.status{end+1} = 'ERROR';
    end
end

%% Summary Statistics
fprintf('\n================================================================\n');
fprintf('  SUMMARY - All MATPOWER Cases\n');
fprintf('================================================================\n\n');

okIdx = strcmp(results.status, 'OK');
nOK = sum(okIdx);

fprintf('Successfully processed: %d / %d cases\n\n', nOK, length(availableCases));

% Sort by number of buses
[~, sortIdx] = sort(results.nBus);

fprintf('%-25s | %-6s | %-5s | %-5s | %-10s | %-10s | %-10s | %-8s | %-6s\n', ...
    'Case Name', '#Bus', '#Gen', '#Load', 'H_B min', 'H_B max', 'H_B mean', 'Ratio', 'Time');
fprintf('%s\n', repmat('=', 1, 110));

for i = sortIdx
    if strcmp(results.status{i}, 'OK')
        fprintf('%-25s | %-6d | %-5d | %-5d | %-10.3f | %-10.3f | %-10.3f | %-8.2f | %-6.2f\n', ...
            results.caseName{i}, results.nBus(i), results.nGen(i), results.nLoad(i), ...
            results.H_B_min(i), results.H_B_max(i), results.H_B_mean(i), ...
            results.ratio(i), results.time(i));
    else
        fprintf('%-25s | %-6s | %-5s | %-5s | %-10s | %-10s | %-10s | %-8s | %-6s\n', ...
            results.caseName{i}, num2str(results.nBus(i)), '-', '-', ...
            '-', '-', '-', '-', results.status{i});
    end
end

%% Key Statistics
fprintf('\n================================================================\n');
fprintf('  KEY STATISTICS\n');
fprintf('================================================================\n\n');

okBuses = results.nBus(okIdx);
okMin = results.H_B_min(okIdx);
okMax = results.H_B_max(okIdx);
okMean = results.H_B_mean(okIdx);
okRatio = results.ratio(okIdx);
okTime = results.time(okIdx);

fprintf('System size range: %d - %d buses\n', min(okBuses), max(okBuses));
fprintf('Bus inertia range: %.3f - %.3f sec\n', min(okMin), max(okMax));
fprintf('Mean bus inertia range: %.3f - %.3f sec\n', min(okMean), max(okMean));
fprintf('Inertia ratio (max/min) range: %.2f - %.2f\n', min(okRatio), max(okRatio));
fprintf('Computation time: %.3f - %.2f sec\n', min(okTime), max(okTime));
fprintf('Total computation time: %.2f sec\n', sum(okTime));

% Find extremes
[~, minInertiaIdx] = min(okMin);
[~, maxInertiaIdx] = max(okMax);
[~, maxRatioIdx] = max(okRatio);

okCases = results.caseName(okIdx);
fprintf('\nLowest bus inertia: %s (H_B_min = %.4f sec)\n', okCases{minInertiaIdx}, okMin(minInertiaIdx));
fprintf('Highest bus inertia: %s (H_B_max = %.4f sec)\n', okCases{maxInertiaIdx}, okMax(maxInertiaIdx));
fprintf('Highest inertia spread: %s (ratio = %.2f)\n', okCases{maxRatioIdx}, okRatio(maxRatioIdx));

%% Visualization
fprintf('\nGenerating visualizations...\n');

% Figure 1: Overview
figure('Position', [50, 50, 1600, 900]);

subplot(2,3,1);
bar(okBuses(sortIdx(okIdx(sortIdx))));
xlabel('Case Index (sorted by size)');
ylabel('Number of Buses');
title('System Sizes');
grid on;

subplot(2,3,2);
semilogy(okBuses, okTime, 'bo', 'MarkerFaceColor', 'b');
xlabel('Number of Buses');
ylabel('Computation Time (sec)');
title('Scalability');
grid on;

subplot(2,3,3);
scatter(okBuses, okMean, 50, okRatio, 'filled');
colorbar;
xlabel('Number of Buses');
ylabel('Mean Bus Inertia (sec)');
title('Mean Inertia vs Size (color=ratio)');
grid on;

subplot(2,3,4);
histogram(okMean, 20, 'FaceColor', [0.3 0.6 0.9]);
xlabel('Mean Bus Inertia (sec)');
ylabel('Count');
title('Distribution of Mean Inertia');
grid on;

subplot(2,3,5);
histogram(okRatio, 20, 'FaceColor', [0.9 0.5 0.3]);
xlabel('Inertia Ratio (max/min)');
ylabel('Count');
title('Distribution of Inertia Spread');
grid on;

subplot(2,3,6);
errorbar(1:nOK, okMean, okMean-okMin, okMax-okMean, 'o');
xlabel('Case Index');
ylabel('Bus Inertia (sec)');
title('Inertia Range per Case');
grid on;
xlim([0 nOK+1]);

sgtitle(sprintf('MATPOWER Bus Inertia Analysis - %d Cases', nOK), 'FontSize', 14);
saveas(gcf, 'matpower_all_cases_overview.png');

% Figure 2: Size categories
figure('Position', [100, 100, 1400, 500]);

% Categorize by size
smallIdx = okBuses < 50;
mediumIdx = okBuses >= 50 & okBuses < 200;
largeIdx = okBuses >= 200 & okBuses < 1000;
vlargeIdx = okBuses >= 1000;

categories = {'Small (<50)', 'Medium (50-200)', 'Large (200-1000)', 'Very Large (>1000)'};
catCounts = [sum(smallIdx), sum(mediumIdx), sum(largeIdx), sum(vlargeIdx)];
catMeanH = [mean(okMean(smallIdx)), mean(okMean(mediumIdx)), ...
            mean(okMean(largeIdx)), mean(okMean(vlargeIdx))];
catMeanRatio = [mean(okRatio(smallIdx)), mean(okRatio(mediumIdx)), ...
                mean(okRatio(largeIdx)), mean(okRatio(vlargeIdx))];

% Handle NaN for empty categories
catMeanH(isnan(catMeanH)) = 0;
catMeanRatio(isnan(catMeanRatio)) = 0;

subplot(1,3,1);
bar(catCounts, 'FaceColor', [0.4 0.7 0.4]);
set(gca, 'XTickLabel', categories);
ylabel('Number of Cases');
title('Cases by Size Category');
grid on;

subplot(1,3,2);
bar(catMeanH, 'FaceColor', [0.3 0.6 0.9]);
set(gca, 'XTickLabel', categories);
ylabel('Mean Bus Inertia (sec)');
title('Avg Inertia by Category');
grid on;

subplot(1,3,3);
bar(catMeanRatio, 'FaceColor', [0.9 0.5 0.3]);
set(gca, 'XTickLabel', categories);
ylabel('Avg Inertia Ratio');
title('Avg Spread by Category');
grid on;

sgtitle('MATPOWER Cases - Size Category Analysis', 'FontSize', 14);
saveas(gcf, 'matpower_categories.png');

%% Save results to file
save('matpower_bus_inertia_results.mat', 'results');
fprintf('\n結果を matpower_bus_inertia_results.mat に保存しました。\n');
fprintf('図を matpower_all_cases_overview.png, matpower_categories.png に保存しました。\n');

%% Export to CSV
fprintf('\nExporting to CSV...\n');
T = table(results.caseName', results.nBus', results.nGen', results.nLoad', ...
    results.H_B_min', results.H_B_max', results.H_B_mean', results.H_B_std', ...
    results.Sysstr', results.ratio', results.time', results.status', ...
    'VariableNames', {'CaseName', 'nBus', 'nGen', 'nLoad', ...
    'H_B_min', 'H_B_max', 'H_B_mean', 'H_B_std', 'Sysstr', 'Ratio', 'Time', 'Status'});
writetable(T, 'matpower_bus_inertia_results.csv');
fprintf('CSVを matpower_bus_inertia_results.csv に保存しました。\n');

fprintf('\n================================================================\n');
fprintf('  Analysis Complete!\n');
fprintf('================================================================\n');
