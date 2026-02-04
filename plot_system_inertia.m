%% plot_system_inertia.m
% 系統図にバス慣性を可視化（正確な座標使用）

clear; clc; close all;
addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('================================================================\n');
fprintf('  System Topology with Bus Inertia Visualization\n');
fprintf('================================================================\n\n');

%% 全系統をプロット
systems = {'case9', 'case14', 'case30', 'case39', 'case118'};

for sysIdx = 1:length(systems)
    caseName = systems{sysIdx};
    fprintf('Processing %s...\n', caseName);

    % データ取得
    [mpc, coords, H_B, genBusIdx, loadBusIdx] = getSystemData(caseName);

    % 系統図プロット
    plotSystemWithInertia(mpc, coords, H_B, genBusIdx, loadBusIdx, caseName);
end

fprintf('\nDone! All figures saved.\n');

%% ========== データ取得関数 ==========
function [mpc, coords, H_B, genBusIdx, loadBusIdx] = getSystemData(caseName)
    % MPCデータ
    mpc = matpower_data(caseName);
    nBus = size(mpc.bus, 1);

    % 座標データ
    coords = getCoordinates(caseName, nBus);

    % バスインデックス
    busNum = mpc.bus(:, 1);
    genBusNum = mpc.gen(:, 1);
    [~, genBusIdx] = ismember(genBusNum, busNum);
    genBusIdx = unique(genBusIdx(genBusIdx > 0));
    loadBusIdx = setdiff((1:nBus)', genBusIdx);

    % Ybus構築
    Ybus = buildYbusFromMPC(mpc);

    % 電圧
    V = mpc.bus(:, 8) .* exp(1j * deg2rad(mpc.bus(:, 9)));

    % 発電機イナーシャ
    nGen = length(genBusIdx);
    H_G = zeros(nGen, 1);
    for g = 1:nGen
        gBus = genBusIdx(g);
        gensAtBus = find(mpc.gen(:,1) == busNum(gBus));
        Pmax = sum(mpc.gen(gensAtBus, 9));
        H_G(g) = 3 + 5 * min(Pmax / 500, 1);
    end

    % Bus Inertia計算
    Z_g = 1j * 0.2 * ones(nGen, 1);
    [H_B_load, ~, ~] = SimplusGT.Synchron.BusInertiaEstimation(...
        Ybus, V, H_G, genBusIdx, loadBusIdx, Z_g, true);

    % 全バスのH_Bを作成（発電機バスはH_Gを使用）
    H_B = zeros(nBus, 1);
    H_B(loadBusIdx) = H_B_load;
    for g = 1:nGen
        H_B(genBusIdx(g)) = H_G(g);
    end
end

%% ========== 座標データ ==========
function coords = getCoordinates(caseName, nBus)
    switch caseName
        case 'case9'
            % WSCC 9-Bus (正確な配置)
            coords = [
                0.5, 0.9;   % Bus 1 (Gen)
                0.9, 0.5;   % Bus 2 (Gen)
                0.1, 0.5;   % Bus 3 (Gen)
                0.5, 0.7;   % Bus 4
                0.7, 0.5;   % Bus 5
                0.3, 0.5;   % Bus 6
                0.8, 0.3;   % Bus 7
                0.5, 0.3;   % Bus 8
                0.2, 0.3;   % Bus 9
            ];

        case 'case14'
            % IEEE 14-Bus (正確な配置)
            coords = [
                0.1, 0.9;   % 1 (Gen-Slack)
                0.3, 0.9;   % 2 (Gen)
                0.5, 0.9;   % 3 (Gen)
                0.4, 0.7;   % 4
                0.2, 0.7;   % 5
                0.6, 0.6;   % 6 (Gen)
                0.5, 0.5;   % 7
                0.7, 0.5;   % 8 (Gen)
                0.4, 0.4;   % 9
                0.3, 0.3;   % 10
                0.5, 0.3;   % 11
                0.7, 0.3;   % 12
                0.6, 0.15;  % 13
                0.4, 0.15;  % 14
            ];

        case 'case30'
            % IEEE 30-Bus (正確な配置)
            coords = [
                0.05, 0.95;  % 1 (Gen)
                0.15, 0.95;  % 2 (Gen)
                0.05, 0.80;  % 3
                0.15, 0.80;  % 4
                0.30, 0.90;  % 5 (Gen)
                0.30, 0.75;  % 6
                0.45, 0.85;  % 7
                0.45, 0.70;  % 8 (Gen)
                0.55, 0.75;  % 9
                0.55, 0.60;  % 10
                0.65, 0.70;  % 11 (Gen)
                0.75, 0.80;  % 12
                0.85, 0.80;  % 13 (Gen)
                0.80, 0.65;  % 14
                0.70, 0.55;  % 15
                0.60, 0.50;  % 16
                0.50, 0.45;  % 17
                0.60, 0.35;  % 18
                0.50, 0.30;  % 19
                0.40, 0.35;  % 20
                0.35, 0.45;  % 21
                0.30, 0.40;  % 22
                0.55, 0.20;  % 23
                0.45, 0.20;  % 24
                0.35, 0.25;  % 25
                0.25, 0.20;  % 26
                0.25, 0.35;  % 27
                0.15, 0.55;  % 28
                0.15, 0.25;  % 29
                0.05, 0.25;  % 30
            ];

        case 'case39'
            % IEEE 39-Bus New England (正確な配置)
            coords = [
                0.75, 0.35;  % 1
                0.65, 0.45;  % 2
                0.55, 0.35;  % 3
                0.45, 0.30;  % 4
                0.40, 0.40;  % 5
                0.35, 0.50;  % 6
                0.30, 0.40;  % 7
                0.25, 0.45;  % 8
                0.15, 0.40;  % 9
                0.40, 0.60;  % 10
                0.45, 0.55;  % 11
                0.50, 0.60;  % 12
                0.50, 0.50;  % 13
                0.55, 0.45;  % 14
                0.60, 0.50;  % 15
                0.65, 0.55;  % 16
                0.60, 0.40;  % 17
                0.55, 0.30;  % 18
                0.75, 0.65;  % 19
                0.80, 0.60;  % 20
                0.70, 0.60;  % 21
                0.75, 0.75;  % 22
                0.80, 0.80;  % 23
                0.70, 0.50;  % 24
                0.55, 0.55;  % 25
                0.50, 0.70;  % 26
                0.45, 0.75;  % 27
                0.55, 0.85;  % 28
                0.65, 0.85;  % 29
                0.50, 0.45;  % 30 (Gen)
                0.30, 0.55;  % 31 (Gen)
                0.35, 0.65;  % 32 (Gen)
                0.80, 0.70;  % 33 (Gen)
                0.85, 0.55;  % 34 (Gen)
                0.80, 0.80;  % 35 (Gen)
                0.85, 0.85;  % 36 (Gen)
                0.50, 0.65;  % 37 (Gen)
                0.70, 0.90;  % 38 (Gen)
                0.10, 0.35;  % 39 (Gen-Slack)
            ];

        case 'case118'
            % IEEE 118-Bus (グリッド配置)
            n = ceil(sqrt(nBus));
            [X, Y] = meshgrid(linspace(0.05, 0.95, n), linspace(0.95, 0.05, n));
            coords = [X(:), Y(:)];
            coords = coords(1:nBus, :);
            % ランダムに少しずらして自然に
            rng(42);
            coords = coords + 0.02 * randn(nBus, 2);
            coords = max(0.02, min(0.98, coords));

        otherwise
            % デフォルト: 円形配置
            theta = linspace(0, 2*pi, nBus+1)';
            theta = theta(1:end-1);
            coords = [0.5 + 0.4*cos(theta), 0.5 + 0.4*sin(theta)];
    end
end

%% ========== 系統図プロット ==========
function plotSystemWithInertia(mpc, coords, H_B, genBusIdx, loadBusIdx, caseName)
    nBus = size(mpc.bus, 1);

    figure('Position', [50, 50, 1000, 800], 'Color', 'w');
    hold on;

    % カラーマップ（緑=高慣性、赤=低慣性）
    H_min = min(H_B);
    H_max = max(H_B);

    % 送電線を描画
    for k = 1:size(mpc.branch, 1)
        if mpc.branch(k, 11) == 0
            continue;
        end
        fbus = mpc.branch(k, 1);
        tbus = mpc.branch(k, 2);

        x = [coords(fbus, 1), coords(tbus, 1)];
        y = [coords(fbus, 2), coords(tbus, 2)];

        plot(x, y, '-', 'Color', [0.6, 0.6, 0.6], 'LineWidth', 1.5);
    end

    % 負荷バスを描画（円、色は慣性）
    for i = 1:length(loadBusIdx)
        bus = loadBusIdx(i);
        H = H_B(bus);
        color = getInertiaColor(H, H_min, H_max);

        scatter(coords(bus, 1), coords(bus, 2), 200, color, 'filled', ...
            'MarkerEdgeColor', 'k', 'LineWidth', 1);
    end

    % 発電機バスを描画（四角、色は慣性）
    for i = 1:length(genBusIdx)
        bus = genBusIdx(i);
        H = H_B(bus);
        color = getInertiaColor(H, H_min, H_max);

        scatter(coords(bus, 1), coords(bus, 2), 350, color, 's', 'filled', ...
            'MarkerEdgeColor', 'k', 'LineWidth', 2);
    end

    % バス番号ラベル
    for bus = 1:nBus
        text(coords(bus, 1), coords(bus, 2) + 0.03, num2str(bus), ...
            'HorizontalAlignment', 'center', 'FontSize', 8, 'FontWeight', 'bold');
    end

    % 慣性値ラベル（主要バスのみ）
    if nBus <= 50
        for bus = 1:nBus
            text(coords(bus, 1), coords(bus, 2) - 0.035, sprintf('%.1f', H_B(bus)), ...
                'HorizontalAlignment', 'center', 'FontSize', 7, 'Color', [0.3, 0.3, 0.3]);
        end
    end

    % カラーバー
    colormap(customColormap());
    caxis([H_min, H_max]);
    cb = colorbar;
    cb.Label.String = 'Bus Inertia H_B (sec)';
    cb.Label.FontSize = 12;

    % 凡例
    h1 = scatter(nan, nan, 200, [0.5 0.5 0.5], 'filled', 'MarkerEdgeColor', 'k');
    h2 = scatter(nan, nan, 350, [0.5 0.5 0.5], 's', 'filled', 'MarkerEdgeColor', 'k', 'LineWidth', 2);
    legend([h1, h2], {'Load Bus', 'Generator Bus'}, 'Location', 'southwest');

    % タイトルと設定
    title(sprintf('%s System - Bus Inertia Distribution', upper(caseName)), ...
        'FontSize', 14, 'FontWeight', 'bold');
    subtitle(sprintf('Total: %d buses, %d generators | H_B range: [%.2f, %.2f] sec', ...
        nBus, length(genBusIdx), H_min, H_max));

    axis equal;
    axis([0 1 0 1]);
    axis off;

    % 保存
    filename = sprintf('system_%s_inertia.png', caseName);
    saveas(gcf, filename);
    fprintf('  Saved: %s\n', filename);
end

%% ========== 慣性→色変換 ==========
function color = getInertiaColor(H, H_min, H_max)
    % 正規化 (0-1)
    if H_max > H_min
        t = (H - H_min) / (H_max - H_min);
    else
        t = 0.5;
    end

    % 赤(低)→黄→緑(高)
    if t < 0.5
        % 赤→黄
        color = [1, 2*t, 0];
    else
        % 黄→緑
        color = [2*(1-t), 1, 0];
    end
end

%% ========== カスタムカラーマップ ==========
function cmap = customColormap()
    n = 256;
    cmap = zeros(n, 3);
    for i = 1:n
        t = (i-1) / (n-1);
        if t < 0.5
            cmap(i,:) = [1, 2*t, 0];
        else
            cmap(i,:) = [2*(1-t), 1, 0];
        end
    end
end

%% ========== Ybus構築 ==========
function Ybus = buildYbusFromMPC(mpc)
    nBus = size(mpc.bus, 1);
    Ybus = sparse(nBus, nBus);

    Gs = mpc.bus(:, 5);
    Bs = mpc.bus(:, 6);
    for i = 1:nBus
        Ybus(i,i) = Ybus(i,i) + (Gs(i) + 1j*Bs(i)) / mpc.baseMVA;
    end

    for k = 1:size(mpc.branch, 1)
        if mpc.branch(k, 11) == 0
            continue;
        end
        fbus = mpc.branch(k, 1);
        tbus = mpc.branch(k, 2);
        r = mpc.branch(k, 3);
        x = mpc.branch(k, 4);
        b = mpc.branch(k, 5);
        tap = mpc.branch(k, 9);
        if tap == 0, tap = 1; end

        z = r + 1j*x;
        if abs(z) > 1e-10
            y = 1/z;
        else
            y = 0;
        end
        ysh = 1j * b / 2;

        Ybus(fbus, fbus) = Ybus(fbus, fbus) + (y + ysh) / (tap^2);
        Ybus(tbus, tbus) = Ybus(tbus, tbus) + y + ysh;
        Ybus(fbus, tbus) = Ybus(fbus, tbus) - y / tap;
        Ybus(tbus, fbus) = Ybus(tbus, fbus) - y / tap;
    end
end
