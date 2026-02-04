%% test_matpower_simple.m
% MATPOWERケースのシンプルテスト（進捗表示付き）

clear; clc;
addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('=== MATPOWER Bus Inertia Test ===\n\n');

% テストケースリスト
caseNames = {'case4gs', 'case5', 'case9', 'case14', 'case30', 'case39', ...
    'case57', 'case118', 'case300', 'case2383wp', 'case2869pegase'};

% 利用可能なケースをフィルタ
available = {};
for i = 1:length(caseNames)
    if exist(caseNames{i}, 'file') == 2
        available{end+1} = caseNames{i};
    end
end
fprintf('Available cases: %d\n\n', length(available));

% 結果格納
results = [];

for i = 1:length(available)
    caseName = available{i};
    fprintf('[%d/%d] %s: ', i, length(available), caseName);

    try
        t0 = tic;

        % Step 1: Load case (直接関数呼び出し)
        fprintf('loading...');
        mpc = feval(caseName);  % case9() のように直接呼び出し
        nBus = size(mpc.bus, 1);
        fprintf('(%d buses)...', nBus);

        % Skip very large
        if nBus > 5000
            fprintf('SKIP (too large)\n');
            continue;
        end

        % Step 2: Get indices
        fprintf('idx...');
        busIdx = mpc.bus(:, 1);
        genBusOrig = mpc.gen(:, 1);
        [~, genBusIdx] = ismember(genBusOrig, busIdx);
        genBusIdx = unique(genBusIdx(genBusIdx > 0));
        loadBusIdx = setdiff(1:nBus, genBusIdx)';
        nGen = length(genBusIdx);
        nLoad = length(loadBusIdx);

        if nLoad == 0
            fprintf('SKIP (no loads)\n');
            continue;
        end

        % Step 3: Build Ybus
        fprintf('Ybus...');
        [Ybus, ~, ~] = makeYbus(mpc);

        % Step 4: Voltage
        fprintf('V...');
        Vm = mpc.bus(:, 8);
        Va = mpc.bus(:, 9);
        V = Vm .* exp(1j * deg2rad(Va));

        % Step 5: Generator data
        fprintf('H_G...');
        H_G = 5 * ones(nGen, 1);  % Simple default
        Z_g = 1j * 0.2 * ones(nGen, 1);

        % Step 6: Run estimation
        fprintf('calc...');
        [H_B, ~, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(...
            Ybus, V, H_G, genBusIdx, loadBusIdx, Z_g, true);

        elapsed = toc(t0);
        fprintf('OK (%.2fs) H_B=[%.2f,%.2f]\n', elapsed, min(H_B), max(H_B));

        % Store result
        results(end+1).name = caseName;
        results(end).nBus = nBus;
        results(end).nGen = nGen;
        results(end).time = elapsed;
        results(end).H_B_min = min(H_B);
        results(end).H_B_max = max(H_B);

    catch ME
        fprintf('ERROR: %s\n', ME.message);
    end
end

%% Summary
fprintf('\n=== SUMMARY ===\n');
fprintf('%-20s %6s %5s %8s %10s %10s\n', 'Case', '#Bus', '#Gen', 'Time(s)', 'H_B_min', 'H_B_max');
fprintf('%s\n', repmat('-', 1, 70));
for i = 1:length(results)
    r = results(i);
    fprintf('%-20s %6d %5d %8.2f %10.3f %10.3f\n', ...
        r.name, r.nBus, r.nGen, r.time, r.H_B_min, r.H_B_max);
end
fprintf('\nDone!\n');
