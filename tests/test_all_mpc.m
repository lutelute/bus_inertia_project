%% test_all_mpc.m
% 全MPCケースでBus Inertia推定（MATPOWER不要、内蔵データ使用）

clear; clc;
addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('================================================================\n');
fprintf('  Bus Inertia Estimation - All MPC Cases\n');
fprintf('  (MATPOWER format, built-in data)\n');
fprintf('================================================================\n\n');

%% ケースリスト
caseList = {'case9', 'case14', 'case30', 'case39', 'case57', ...
            'case118', 'case300', 'case2383', 'case2869'};

%% 結果格納
results = struct('name', {}, 'nBus', {}, 'nGen', {}, 'nLoad', {}, ...
    'H_min', {}, 'H_max', {}, 'H_mean', {}, 'Sysstr', {}, 'time', {});

%% 全ケース処理
for i = 1:length(caseList)
    name = caseList{i};
    fprintf('[%d/%d] %-10s: ', i, length(caseList), name);

    try
        tic;

        % MPCデータ取得
        mpc = matpower_data(name);
        nBus = size(mpc.bus, 1);
        fprintf('%4d buses, ', nBus);

        % Ybus構築
        Ybus = buildYbusFromMPC(mpc);

        % バスインデックス
        busNum = mpc.bus(:, 1);
        genBusNum = mpc.gen(:, 1);
        [~, genBusIdx] = ismember(genBusNum, busNum);
        genBusIdx = unique(genBusIdx(genBusIdx > 0));
        loadBusIdx = setdiff((1:nBus)', genBusIdx);

        nGen = length(genBusIdx);
        nLoad = length(loadBusIdx);
        fprintf('%3d gens -> ', nGen);

        % 電圧
        Vm = mpc.bus(:, 8);
        Va = mpc.bus(:, 9);
        V = Vm .* exp(1j * deg2rad(Va));

        % 発電機イナーシャ（容量から推定）
        H_G = zeros(nGen, 1);
        for g = 1:nGen
            gBus = genBusIdx(g);
            gensAtBus = find(mpc.gen(:,1) == busNum(gBus));
            Pmax = sum(mpc.gen(gensAtBus, 9));
            H_G(g) = 3 + 5 * min(Pmax / 500, 1);  % 3-8 sec
        end

        % Bus Inertia推定
        Z_g = 1j * 0.2 * ones(nGen, 1);
        [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(...
            Ybus, V, H_G, genBusIdx, loadBusIdx, Z_g, true);

        elapsed = toc;

        fprintf('H_B=[%.2f, %.2f], Sysstr=%.1f (%.2fs)\n', ...
            min(H_B), max(H_B), Sysstr, elapsed);

        results(end+1) = struct('name', name, 'nBus', nBus, 'nGen', nGen, ...
            'nLoad', nLoad, 'H_min', min(H_B), 'H_max', max(H_B), ...
            'H_mean', mean(H_B), 'Sysstr', Sysstr, 'time', elapsed);

    catch ME
        fprintf('ERROR: %s\n', ME.message);
    end
end

%% サマリー
fprintf('\n================================================================\n');
fprintf('  SUMMARY\n');
fprintf('================================================================\n\n');

fprintf('%-12s | %6s | %4s | %4s | %8s | %8s | %8s | %8s | %6s\n', ...
    'Case', '#Bus', '#Gen', '#Load', 'H_min', 'H_max', 'H_mean', 'Sysstr', 'Time');
fprintf('%s\n', repmat('-', 1, 85));

for i = 1:length(results)
    r = results(i);
    fprintf('%-12s | %6d | %4d | %4d | %8.3f | %8.3f | %8.3f | %8.1f | %6.2f\n', ...
        r.name, r.nBus, r.nGen, r.nLoad, r.H_min, r.H_max, r.H_mean, r.Sysstr, r.time);
end

%% 可視化
fprintf('\nGenerating plots...\n');

figure('Position', [50, 50, 1400, 500]);

% バスイナーシャ分布
subplot(1,3,1);
nBuses = [results.nBus];
H_means = [results.H_mean];
bar(H_means, 'FaceColor', [0.3 0.6 0.9]);
set(gca, 'XTickLabel', {results.name}, 'XTickLabelRotation', 45);
ylabel('Mean Bus Inertia (sec)');
title('Mean H_B by Case');
grid on;

% スケーラビリティ
subplot(1,3,2);
times = [results.time];
loglog(nBuses, times, 'bo-', 'LineWidth', 2, 'MarkerSize', 10, 'MarkerFaceColor', 'b');
xlabel('Number of Buses');
ylabel('Computation Time (sec)');
title('Scalability');
grid on;
for i = 1:length(results)
    text(nBuses(i)*1.1, times(i), results(i).name, 'FontSize', 8);
end

% イナーシャレンジ
subplot(1,3,3);
H_mins = [results.H_min];
H_maxs = [results.H_max];
errorbar(1:length(results), H_means, H_means-H_mins, H_maxs-H_means, 'o', ...
    'LineWidth', 1.5, 'MarkerSize', 8, 'MarkerFaceColor', 'r');
set(gca, 'XTick', 1:length(results), 'XTickLabel', {results.name}, 'XTickLabelRotation', 45);
ylabel('Bus Inertia (sec)');
title('Inertia Range (min-mean-max)');
grid on;

sgtitle('Bus Inertia Analysis - All MPC Cases', 'FontSize', 14);
saveas(gcf, 'mpc_analysis.png');
fprintf('Saved: mpc_analysis.png\n');

%% 結果保存
save('mpc_results.mat', 'results');
fprintf('Saved: mpc_results.mat\n');

fprintf('\n=== Done! ===\n');

%% ========== Helper Function ==========
function Ybus = buildYbusFromMPC(mpc)
    nBus = size(mpc.bus, 1);
    Ybus = sparse(nBus, nBus);

    % Shunt elements from bus data
    Gs = mpc.bus(:, 5);
    Bs = mpc.bus(:, 6);
    for i = 1:nBus
        Ybus(i,i) = Ybus(i,i) + (Gs(i) + 1j*Bs(i)) / mpc.baseMVA;
    end

    % Branch elements
    for k = 1:size(mpc.branch, 1)
        if mpc.branch(k, 11) == 0  % Skip if out of service
            continue;
        end

        fbus = mpc.branch(k, 1);
        tbus = mpc.branch(k, 2);
        r = mpc.branch(k, 3);
        x = mpc.branch(k, 4);
        b = mpc.branch(k, 5);
        tap = mpc.branch(k, 9);

        if tap == 0
            tap = 1;
        end

        z = r + 1j*x;
        if abs(z) > 1e-10
            y = 1/z;
        else
            y = 0;
        end
        ysh = 1j * b / 2;

        % Pi model with tap
        Ybus(fbus, fbus) = Ybus(fbus, fbus) + (y + ysh) / (tap^2);
        Ybus(tbus, tbus) = Ybus(tbus, tbus) + y + ysh;
        Ybus(fbus, tbus) = Ybus(fbus, tbus) - y / tap;
        Ybus(tbus, fbus) = Ybus(tbus, fbus) - y / tap;
    end
end
