%% test_all_matpower.m
% MATPOWER全ケースでBus Inertia推定

clear; clc;

%% Setup paths
fprintf('=== Setting up paths ===\n');

% Simplus-Grid-Tool
addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

% MATPOWER path (adjust if needed)
matpower_paths = {
    '/Users/shigenoburyuto/Documents/MATLAB/matpower8.1/matpower8.1'
    '/Users/shigenoburyuto/Documents/MATLAB/matpower8.1'
    '/Applications/MATLAB/toolbox/matpower'
    fullfile(userpath, 'matpower')
};

matpower_found = false;
for i = 1:length(matpower_paths)
    mp_path = matpower_paths{i};
    if exist(mp_path, 'dir')
        fprintf('Found MATPOWER at: %s\n', mp_path);
        addpath(mp_path);
        addpath(fullfile(mp_path, 'lib'));
        addpath(fullfile(mp_path, 'data'));
        % Run startup if exists
        startup_file = fullfile(mp_path, 'startup.m');
        if exist(startup_file, 'file')
            run(startup_file);
        end
        matpower_found = true;
        break;
    end
end

if ~matpower_found
    error('MATPOWER not found. Please install and set path.');
end

%% Test MATPOWER
fprintf('\nTesting MATPOWER...\n');
try
    mpc = case9();
    fprintf('case9 loaded: %d buses\n', size(mpc.bus, 1));
catch
    try
        mpc = loadcase('case9');
        fprintf('case9 loaded via loadcase: %d buses\n', size(mpc.bus, 1));
    catch ME
        error('Cannot load MATPOWER cases: %s', ME.message);
    end
end

%% Define test cases
caseList = {
    'case4gs', 'case5', 'case6ww', 'case9', 'case14', 'case24_ieee_rts', ...
    'case30', 'case33bw', 'case39', 'case57', 'case69', 'case85', ...
    'case89pegase', 'case118', 'case145', 'case300', ...
    'case1354pegase', 'case1888rte', 'case1951rte', ...
    'case2383wp', 'case2736sp', 'case2737sop', 'case2746wop', 'case2746wp', ...
    'case2848rte', 'case2868rte', 'case2869pegase', ...
    'case3012wp', 'case3120sp', 'case3375wp', ...
    'case6468rte', 'case6470rte', 'case6495rte', 'case6515rte', ...
    'case9241pegase'
};

%% Check available cases
fprintf('\n=== Checking available cases ===\n');
available = {};
for i = 1:length(caseList)
    name = caseList{i};
    try
        % Try to call as function
        mpc = eval([name '()']);
        available{end+1} = name;
        fprintf('  [OK] %s (%d buses)\n', name, size(mpc.bus,1));
    catch
        try
            % Try loadcase
            mpc = loadcase(name);
            available{end+1} = name;
            fprintf('  [OK] %s (%d buses)\n', name, size(mpc.bus,1));
        catch
            fprintf('  [--] %s (not available)\n', name);
        end
    end
end

fprintf('\nAvailable: %d / %d cases\n', length(available), length(caseList));

%% Process all available cases
fprintf('\n=== Processing Bus Inertia ===\n');

results = struct('name', {}, 'nBus', {}, 'nGen', {}, 'nLoad', {}, ...
    'H_min', {}, 'H_max', {}, 'H_mean', {}, 'time', {}, 'status', {});

for i = 1:length(available)
    name = available{i};
    fprintf('[%2d/%2d] %-20s ', i, length(available), name);

    try
        tic;

        % Load case
        try
            mpc = eval([name '()']);
        catch
            mpc = loadcase(name);
        end

        nBus = size(mpc.bus, 1);

        % Skip very large cases
        if nBus > 7000
            fprintf('SKIP (%d buses too large)\n', nBus);
            results(end+1) = struct('name', name, 'nBus', nBus, 'nGen', 0, ...
                'nLoad', 0, 'H_min', NaN, 'H_max', NaN, 'H_mean', NaN, ...
                'time', NaN, 'status', 'SKIP');
            continue;
        end

        % Get bus indices
        busNum = mpc.bus(:, 1);
        genBusNum = mpc.gen(:, 1);

        % Map to sequential indices
        [~, genBusIdx] = ismember(genBusNum, busNum);
        genBusIdx = unique(genBusIdx(genBusIdx > 0));
        loadBusIdx = setdiff((1:nBus)', genBusIdx);

        nGen = length(genBusIdx);
        nLoad = length(loadBusIdx);

        if nLoad == 0
            fprintf('SKIP (no load buses)\n');
            results(end+1) = struct('name', name, 'nBus', nBus, 'nGen', nGen, ...
                'nLoad', 0, 'H_min', NaN, 'H_max', NaN, 'H_mean', NaN, ...
                'time', NaN, 'status', 'NO_LOAD');
            continue;
        end

        % Build Ybus
        [Ybus, ~, ~] = makeYbus(mpc);

        % Voltage
        Vm = mpc.bus(:, 8);
        Va = mpc.bus(:, 9);
        V = Vm .* exp(1j * deg2rad(Va));

        % Generator inertia (estimate from size)
        Pmax = zeros(nGen, 1);
        for g = 1:nGen
            gBus = genBusIdx(g);
            gensAtBus = find(mpc.gen(:, 1) == busNum(gBus));
            Pmax(g) = sum(mpc.gen(gensAtBus, 9));
        end
        H_G = 3 + 5 * (Pmax / max(Pmax + 1));  % Scale 3-8 sec
        H_G = max(H_G, 2);  % Minimum 2 sec

        % Generator impedance
        Z_g = 1j * 0.2 * ones(nGen, 1);

        % Run bus inertia estimation
        [H_B, ~, ~] = SimplusGT.Synchron.BusInertiaEstimation(...
            Ybus, V, H_G, genBusIdx, loadBusIdx, Z_g, true);

        elapsed = toc;

        fprintf('%5d bus, %3d gen -> H=[%.2f, %.2f] (%.2fs)\n', ...
            nBus, nGen, min(H_B), max(H_B), elapsed);

        results(end+1) = struct('name', name, 'nBus', nBus, 'nGen', nGen, ...
            'nLoad', nLoad, 'H_min', min(H_B), 'H_max', max(H_B), ...
            'H_mean', mean(H_B), 'time', elapsed, 'status', 'OK');

    catch ME
        fprintf('ERROR: %s\n', ME.message);
        results(end+1) = struct('name', name, 'nBus', NaN, 'nGen', NaN, ...
            'nLoad', NaN, 'H_min', NaN, 'H_max', NaN, 'H_mean', NaN, ...
            'time', NaN, 'status', 'ERROR');
    end
end

%% Summary
fprintf('\n');
fprintf('================================================================\n');
fprintf('  SUMMARY - MATPOWER Bus Inertia Analysis\n');
fprintf('================================================================\n\n');

okIdx = strcmp({results.status}, 'OK');
nOK = sum(okIdx);

fprintf('Successfully processed: %d / %d cases\n\n', nOK, length(results));

fprintf('%-20s | %6s | %4s | %8s | %8s | %8s | %6s\n', ...
    'Case', '#Bus', '#Gen', 'H_min', 'H_max', 'H_mean', 'Time');
fprintf('%s\n', repmat('-', 1, 75));

for i = 1:length(results)
    r = results(i);
    if strcmp(r.status, 'OK')
        fprintf('%-20s | %6d | %4d | %8.3f | %8.3f | %8.3f | %6.2f\n', ...
            r.name, r.nBus, r.nGen, r.H_min, r.H_max, r.H_mean, r.time);
    else
        fprintf('%-20s | %6s | %4s | %8s | %8s | %8s | %6s\n', ...
            r.name, num2str(r.nBus), '-', '-', '-', '-', r.status);
    end
end

%% Save results
save('matpower_results.mat', 'results');
fprintf('\nResults saved to matpower_results.mat\n');

%% Visualization
if nOK > 0
    okResults = results(okIdx);

    figure('Position', [100, 100, 1200, 500]);

    subplot(1,2,1);
    nBuses = [okResults.nBus];
    times = [okResults.time];
    scatter(nBuses, times, 50, 'filled');
    xlabel('Number of Buses');
    ylabel('Computation Time (sec)');
    title('Scalability');
    grid on;
    set(gca, 'XScale', 'log', 'YScale', 'log');

    subplot(1,2,2);
    H_means = [okResults.H_mean];
    bar(H_means);
    xlabel('Case Index');
    ylabel('Mean Bus Inertia (sec)');
    title('Mean Inertia by Case');
    grid on;

    sgtitle('MATPOWER Bus Inertia Analysis');
    saveas(gcf, 'matpower_analysis.png');
    fprintf('Figure saved to matpower_analysis.png\n');
end

fprintf('\n=== Done! ===\n');
