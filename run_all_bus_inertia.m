%% run_all_bus_inertia.m
% Bus Inertia推定 - 全ケース一括実行
% 計算 + 系統図可視化 + サマリー

clear; clc; close all;
addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('================================================================\n');
fprintf('  Bus Inertia Analysis - All Cases\n');
fprintf('================================================================\n\n');

%% 設定
caseList = {'case9', 'case14', 'case30', 'case39', 'case57', ...
            'case118', 'case300', 'case2383', 'case2869'};

% 出力フォルダ
outputDir = 'results';
if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

%% 結果格納
results = [];

%% 全ケース処理
for i = 1:length(caseList)
    caseName = caseList{i};
    fprintf('[%d/%d] %s: ', i, length(caseList), caseName);

    try
        tic;

        % データ取得・計算
        [mpc, coords, H_B, H_G, genBusIdx, loadBusIdx, W_c, Sysstr] = ...
            computeBusInertia(caseName);

        nBus = size(mpc.bus, 1);
        nGen = length(genBusIdx);
        nLoad = length(loadBusIdx);
        H_B_load = H_B(loadBusIdx);

        elapsed = toc;

        fprintf('%d buses, %d gens -> H_B=[%.2f, %.2f] (%.2fs)\n', ...
            nBus, nGen, min(H_B_load), max(H_B_load), elapsed);

        % 結果保存
        r.name = caseName;
        r.nBus = nBus;
        r.nGen = nGen;
        r.nLoad = nLoad;
        r.H_G = H_G;
        r.H_B = H_B;
        r.H_B_load = H_B_load;
        r.W_c = W_c;
        r.Sysstr = Sysstr;
        r.H_min = min(H_B_load);
        r.H_max = max(H_B_load);
        r.H_mean = mean(H_B_load);
        r.time = elapsed;
        r.genBusIdx = genBusIdx;
        r.loadBusIdx = loadBusIdx;
        r.coords = coords;
        r.mpc = mpc;
        results = [results, r];

        % 系統図プロット（300バス以下）
        if nBus <= 300
            plotSystem(mpc, coords, H_B, genBusIdx, loadBusIdx, caseName, outputDir);
        end

    catch ME
        fprintf('ERROR: %s\n', ME.message);
    end
end

%% サマリーテーブル
fprintf('\n================================================================\n');
fprintf('  SUMMARY\n');
fprintf('================================================================\n\n');

fprintf('%-10s | %5s | %4s | %8s | %8s | %8s | %8s | %6s\n', ...
    'Case', '#Bus', '#Gen', 'H_min', 'H_max', 'H_mean', 'Sysstr', 'Time');
fprintf('%s\n', repmat('-', 1, 75));

for i = 1:length(results)
    r = results(i);
    fprintf('%-10s | %5d | %4d | %8.3f | %8.3f | %8.3f | %8.1f | %6.2f\n', ...
        r.name, r.nBus, r.nGen, r.H_min, r.H_max, r.H_mean, r.Sysstr, r.time);
end

%% 比較図
fprintf('\nGenerating comparison plots...\n');

figure('Position', [50, 50, 1600, 900], 'Color', 'w');

% 1. バス数とイナーシャレンジ
subplot(2,3,1);
nBuses = [results.nBus];
H_mins = [results.H_min];
H_maxs = [results.H_max];
H_means = [results.H_mean];
errorbar(1:length(results), H_means, H_means-H_mins, H_maxs-H_means, 'o-', ...
    'LineWidth', 1.5, 'MarkerSize', 8, 'MarkerFaceColor', 'b');
set(gca, 'XTick', 1:length(results), 'XTickLabel', {results.name}, 'XTickLabelRotation', 45);
ylabel('Bus Inertia H_B (sec)');
title('Inertia Range by System');
grid on;

% 2. スケーラビリティ
subplot(2,3,2);
times = [results.time];
loglog(nBuses, times, 'ro-', 'LineWidth', 2, 'MarkerSize', 10, 'MarkerFaceColor', 'r');
xlabel('Number of Buses');
ylabel('Computation Time (sec)');
title('Scalability');
grid on;

% 3. 平均イナーシャ
subplot(2,3,3);
bar(H_means, 'FaceColor', [0.3 0.7 0.4]);
set(gca, 'XTick', 1:length(results), 'XTickLabel', {results.name}, 'XTickLabelRotation', 45);
ylabel('Mean H_B (sec)');
title('Mean Bus Inertia');
grid on;

% 4. System Strength
subplot(2,3,4);
Sysstrs = [results.Sysstr];
bar(Sysstrs, 'FaceColor', [0.4 0.5 0.8]);
set(gca, 'XTick', 1:length(results), 'XTickLabel', {results.name}, 'XTickLabelRotation', 45);
ylabel('System Strength (sec)');
title('Total System Inertia');
grid on;

% 5. イナーシャ分布（ヒストグラム）
subplot(2,3,5);
hold on;
colors = lines(min(5, length(results)));
for i = 1:min(5, length(results))
    histogram(results(i).H_B_load, 20, 'FaceAlpha', 0.5, 'FaceColor', colors(i,:), ...
        'DisplayName', results(i).name);
end
xlabel('Bus Inertia H_B (sec)');
ylabel('Count');
title('Inertia Distribution');
legend('Location', 'best');
grid on;

% 6. Max/Min比率
subplot(2,3,6);
ratios = H_maxs ./ max(H_mins, 0.01);
bar(ratios, 'FaceColor', [0.8 0.4 0.3]);
set(gca, 'XTick', 1:length(results), 'XTickLabel', {results.name}, 'XTickLabelRotation', 45);
ylabel('Max/Min Ratio');
title('Inertia Spread');
grid on;

sgtitle('Bus Inertia Analysis - All Systems Comparison', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile(outputDir, 'comparison_all.png'));
fprintf('  Saved: %s\n', fullfile(outputDir, 'comparison_all.png'));

%% 結果保存
save(fullfile(outputDir, 'bus_inertia_results.mat'), 'results');
fprintf('  Saved: %s\n', fullfile(outputDir, 'bus_inertia_results.mat'));

%% CSVエクスポート
T = table({results.name}', [results.nBus]', [results.nGen]', [results.nLoad]', ...
    [results.H_min]', [results.H_max]', [results.H_mean]', [results.Sysstr]', [results.time]', ...
    'VariableNames', {'Case', 'nBus', 'nGen', 'nLoad', 'H_min', 'H_max', 'H_mean', 'Sysstr', 'Time'});
writetable(T, fullfile(outputDir, 'bus_inertia_results.csv'));
fprintf('  Saved: %s\n', fullfile(outputDir, 'bus_inertia_results.csv'));

fprintf('\n================================================================\n');
fprintf('  Complete! Results in: %s/\n', outputDir);
fprintf('================================================================\n');

%% ========== 計算関数 ==========
function [mpc, coords, H_B, H_G, genBusIdx, loadBusIdx, W_c, Sysstr] = computeBusInertia(caseName)
    mpc = matpower_data(caseName);
    nBus = size(mpc.bus, 1);
    coords = getCoordinates(caseName, nBus);

    busNum = mpc.bus(:, 1);
    genBusNum = mpc.gen(:, 1);
    [~, genBusIdx] = ismember(genBusNum, busNum);
    genBusIdx = unique(genBusIdx(genBusIdx > 0));
    loadBusIdx = setdiff((1:nBus)', genBusIdx);

    Ybus = buildYbus(mpc);
    V = mpc.bus(:, 8) .* exp(1j * deg2rad(mpc.bus(:, 9)));

    nGen = length(genBusIdx);
    H_G = zeros(nGen, 1);
    for g = 1:nGen
        gBus = genBusIdx(g);
        gensAtBus = find(mpc.gen(:,1) == busNum(gBus));
        Pmax = sum(mpc.gen(gensAtBus, 9));
        H_G(g) = 3 + 5 * min(Pmax / 500, 1);
    end

    Z_g = 1j * 0.2 * ones(nGen, 1);
    [H_B_load, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(...
        Ybus, V, H_G, genBusIdx, loadBusIdx, Z_g, true);

    H_B = zeros(nBus, 1);
    H_B(loadBusIdx) = H_B_load;
    for g = 1:nGen
        H_B(genBusIdx(g)) = H_G(g);
    end
end

%% ========== 座標取得 ==========
function coords = getCoordinates(caseName, nBus)
    switch caseName
        case 'case9'
            coords = [0.5,0.9; 0.9,0.5; 0.1,0.5; 0.5,0.7; 0.7,0.5; 0.3,0.5; 0.8,0.3; 0.5,0.3; 0.2,0.3];
        case 'case14'
            coords = [0.1,0.9; 0.3,0.9; 0.5,0.9; 0.4,0.7; 0.2,0.7; 0.6,0.6; 0.5,0.5; 0.7,0.5; 0.4,0.4; 0.3,0.3; 0.5,0.3; 0.7,0.3; 0.6,0.15; 0.4,0.15];
        case 'case30'
            coords = [0.05,0.95; 0.15,0.95; 0.05,0.8; 0.15,0.8; 0.3,0.9; 0.3,0.75; 0.45,0.85; 0.45,0.7; 0.55,0.75; 0.55,0.6; 0.65,0.7; 0.75,0.8; 0.85,0.8; 0.8,0.65; 0.7,0.55; 0.6,0.5; 0.5,0.45; 0.6,0.35; 0.5,0.3; 0.4,0.35; 0.35,0.45; 0.3,0.4; 0.55,0.2; 0.45,0.2; 0.35,0.25; 0.25,0.2; 0.25,0.35; 0.15,0.55; 0.15,0.25; 0.05,0.25];
        case 'case39'
            coords = [0.75,0.35; 0.65,0.45; 0.55,0.35; 0.45,0.3; 0.4,0.4; 0.35,0.5; 0.3,0.4; 0.25,0.45; 0.15,0.4; 0.4,0.6; 0.45,0.55; 0.5,0.6; 0.5,0.5; 0.55,0.45; 0.6,0.5; 0.65,0.55; 0.6,0.4; 0.55,0.3; 0.75,0.65; 0.8,0.6; 0.7,0.6; 0.75,0.75; 0.8,0.8; 0.7,0.5; 0.55,0.55; 0.5,0.7; 0.45,0.75; 0.55,0.85; 0.65,0.85; 0.5,0.45; 0.3,0.55; 0.35,0.65; 0.8,0.7; 0.85,0.55; 0.8,0.8; 0.85,0.85; 0.5,0.65; 0.7,0.9; 0.1,0.35];
        otherwise
            n = ceil(sqrt(nBus));
            [X, Y] = meshgrid(linspace(0.05, 0.95, n), linspace(0.95, 0.05, n));
            coords = [X(:), Y(:)];
            coords = coords(1:nBus, :);
            rng(42);
            coords = coords + 0.015 * randn(nBus, 2);
            coords = max(0.02, min(0.98, coords));
    end
end

%% ========== 系統図プロット ==========
function plotSystem(mpc, coords, H_B, genBusIdx, loadBusIdx, caseName, outputDir)
    nBus = size(mpc.bus, 1);
    H_min = min(H_B);
    H_max = max(H_B);

    fig = figure('Position', [100, 100, 900, 700], 'Color', 'w');
    hold on;

    % 送電線
    for k = 1:size(mpc.branch, 1)
        if mpc.branch(k, 11) == 0, continue; end
        fbus = mpc.branch(k, 1);
        tbus = mpc.branch(k, 2);
        plot([coords(fbus,1), coords(tbus,1)], [coords(fbus,2), coords(tbus,2)], ...
            '-', 'Color', [0.6 0.6 0.6], 'LineWidth', 1.2);
    end

    % 負荷バス
    for i = 1:length(loadBusIdx)
        bus = loadBusIdx(i);
        color = inertiaColor(H_B(bus), H_min, H_max);
        scatter(coords(bus,1), coords(bus,2), 180, color, 'filled', 'MarkerEdgeColor', 'k');
    end

    % 発電機バス
    for i = 1:length(genBusIdx)
        bus = genBusIdx(i);
        color = inertiaColor(H_B(bus), H_min, H_max);
        scatter(coords(bus,1), coords(bus,2), 300, color, 's', 'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 2);
    end

    % バス番号
    for bus = 1:nBus
        text(coords(bus,1), coords(bus,2)+0.025, num2str(bus), 'HorizontalAlignment', 'center', 'FontSize', 7);
    end

    % 慣性値（小規模系統のみ）
    if nBus <= 40
        for bus = 1:nBus
            text(coords(bus,1), coords(bus,2)-0.03, sprintf('%.1f', H_B(bus)), ...
                'HorizontalAlignment', 'center', 'FontSize', 6, 'Color', [0.4 0.4 0.4]);
        end
    end

    colormap(inertiaColormap());
    caxis([H_min, H_max]);
    cb = colorbar;
    cb.Label.String = 'Bus Inertia H_B (sec)';

    h1 = scatter(nan,nan,180,[0.5 0.5 0.5],'filled','MarkerEdgeColor','k');
    h2 = scatter(nan,nan,300,[0.5 0.5 0.5],'s','filled','MarkerEdgeColor','k','LineWidth',2);
    legend([h1,h2], {'Load', 'Generator'}, 'Location', 'southwest');

    title(sprintf('%s - Bus Inertia', upper(caseName)), 'FontSize', 13);
    subtitle(sprintf('%d buses, %d gens | H_B: [%.2f, %.2f] sec', nBus, length(genBusIdx), H_min, H_max));
    axis equal; axis([0 1 0 1]); axis off;

    filename = fullfile(outputDir, sprintf('system_%s.png', caseName));
    saveas(fig, filename);
    fprintf('    -> %s\n', filename);
    drawnow;  % 画面に表示
end

%% ========== カラー関数 ==========
function c = inertiaColor(H, H_min, H_max)
    t = (H - H_min) / max(H_max - H_min, 0.01);
    if t < 0.5
        c = [1, 2*t, 0];
    else
        c = [2*(1-t), 1, 0];
    end
end

function cmap = inertiaColormap()
    n = 256;
    cmap = zeros(n, 3);
    for i = 1:n
        t = (i-1)/(n-1);
        if t < 0.5
            cmap(i,:) = [1, 2*t, 0];
        else
            cmap(i,:) = [2*(1-t), 1, 0];
        end
    end
end

%% ========== Ybus構築 ==========
function Ybus = buildYbus(mpc)
    nBus = size(mpc.bus, 1);
    Ybus = sparse(nBus, nBus);

    for i = 1:nBus
        Ybus(i,i) = (mpc.bus(i,5) + 1j*mpc.bus(i,6)) / mpc.baseMVA;
    end

    for k = 1:size(mpc.branch, 1)
        if mpc.branch(k, 11) == 0, continue; end
        f = mpc.branch(k,1); t = mpc.branch(k,2);
        r = mpc.branch(k,3); x = mpc.branch(k,4); b = mpc.branch(k,5);
        tap = mpc.branch(k,9); if tap == 0, tap = 1; end

        z = r + 1j*x;
        y = 0; if abs(z) > 1e-10, y = 1/z; end
        ysh = 1j * b / 2;

        Ybus(f,f) = Ybus(f,f) + (y + ysh)/(tap^2);
        Ybus(t,t) = Ybus(t,t) + y + ysh;
        Ybus(f,t) = Ybus(f,t) - y/tap;
        Ybus(t,f) = Ybus(t,f) - y/tap;
    end
end
