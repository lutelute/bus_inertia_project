%% test_builtin_cases.m
% 内蔵テストケースでBus Inertia推定（MATLABのみ、MATPOWER不要）

clear; clc;
addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('=== Bus Inertia Test - Built-in Cases ===\n\n');

results = {};

%% Case 1: 9-Bus WSCC
fprintf('[1] WSCC 9-Bus: ');
try
    tic;
    [Ybus, V, H_G, genIdx, loadIdx] = createCase9();
    [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, [], true);
    fprintf('OK (%.2fs) H_B=[%.2f, %.2f]\n', toc, min(H_B), max(H_B));
    results{end+1} = struct('name','WSCC-9','nBus',9,'H_B_min',min(H_B),'H_B_max',max(H_B));
catch ME
    fprintf('ERROR: %s\n', ME.message);
end

%% Case 2: 14-Bus IEEE
fprintf('[2] IEEE 14-Bus: ');
try
    tic;
    [Ybus, V, H_G, genIdx, loadIdx] = createCase14();
    [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, [], true);
    fprintf('OK (%.2fs) H_B=[%.2f, %.2f]\n', toc, min(H_B), max(H_B));
    results{end+1} = struct('name','IEEE-14','nBus',14,'H_B_min',min(H_B),'H_B_max',max(H_B));
catch ME
    fprintf('ERROR: %s\n', ME.message);
end

%% Case 3: 30-Bus IEEE
fprintf('[3] IEEE 30-Bus: ');
try
    tic;
    [Ybus, V, H_G, genIdx, loadIdx] = createCase30();
    [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, [], true);
    fprintf('OK (%.2fs) H_B=[%.2f, %.2f]\n', toc, min(H_B), max(H_B));
    results{end+1} = struct('name','IEEE-30','nBus',30,'H_B_min',min(H_B),'H_B_max',max(H_B));
catch ME
    fprintf('ERROR: %s\n', ME.message);
end

%% Case 4: 39-Bus New England
fprintf('[4] IEEE 39-Bus: ');
try
    tic;
    [Ybus, V, H_G, genIdx, loadIdx] = createCase39();
    [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, [], true);
    fprintf('OK (%.2fs) H_B=[%.2f, %.2f]\n', toc, min(H_B), max(H_B));
    results{end+1} = struct('name','IEEE-39','nBus',39,'H_B_min',min(H_B),'H_B_max',max(H_B));
catch ME
    fprintf('ERROR: %s\n', ME.message);
end

%% Case 5: 118-Bus
fprintf('[5] IEEE 118-Bus: ');
try
    tic;
    [Ybus, V, H_G, genIdx, loadIdx] = createCase118();
    [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, [], true);
    fprintf('OK (%.2fs) H_B=[%.2f, %.2f]\n', toc, min(H_B), max(H_B));
    results{end+1} = struct('name','IEEE-118','nBus',118,'H_B_min',min(H_B),'H_B_max',max(H_B));
catch ME
    fprintf('ERROR: %s\n', ME.message);
end

%% Case 6: 300-Bus
fprintf('[6] IEEE 300-Bus: ');
try
    tic;
    [Ybus, V, H_G, genIdx, loadIdx] = createCase300();
    [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, [], true);
    fprintf('OK (%.2fs) H_B=[%.2f, %.2f]\n', toc, min(H_B), max(H_B));
    results{end+1} = struct('name','IEEE-300','nBus',300,'H_B_min',min(H_B),'H_B_max',max(H_B));
catch ME
    fprintf('ERROR: %s\n', ME.message);
end

%% Case 7: 1000-Bus Synthetic
fprintf('[7] Synthetic 1000-Bus: ');
try
    tic;
    [Ybus, V, H_G, genIdx, loadIdx] = createSyntheticCase(1000, 50);
    [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, [], true);
    fprintf('OK (%.2fs) H_B=[%.2f, %.2f]\n', toc, min(H_B), max(H_B));
    results{end+1} = struct('name','Synth-1000','nBus',1000,'H_B_min',min(H_B),'H_B_max',max(H_B));
catch ME
    fprintf('ERROR: %s\n', ME.message);
end

%% Case 8: 2000-Bus Synthetic
fprintf('[8] Synthetic 2000-Bus: ');
try
    tic;
    [Ybus, V, H_G, genIdx, loadIdx] = createSyntheticCase(2000, 100);
    [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, [], true);
    fprintf('OK (%.2fs) H_B=[%.2f, %.2f]\n', toc, min(H_B), max(H_B));
    results{end+1} = struct('name','Synth-2000','nBus',2000,'H_B_min',min(H_B),'H_B_max',max(H_B));
catch ME
    fprintf('ERROR: %s\n', ME.message);
end

%% Case 9: 3000-Bus Synthetic
fprintf('[9] Synthetic 3000-Bus: ');
try
    tic;
    [Ybus, V, H_G, genIdx, loadIdx] = createSyntheticCase(3000, 150);
    [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, [], true);
    fprintf('OK (%.2fs) H_B=[%.2f, %.2f]\n', toc, min(H_B), max(H_B));
    results{end+1} = struct('name','Synth-3000','nBus',3000,'H_B_min',min(H_B),'H_B_max',max(H_B));
catch ME
    fprintf('ERROR: %s\n', ME.message);
end

%% Case 10: 5000-Bus Synthetic
fprintf('[10] Synthetic 5000-Bus: ');
try
    tic;
    [Ybus, V, H_G, genIdx, loadIdx] = createSyntheticCase(5000, 250);
    [H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, [], true);
    fprintf('OK (%.2fs) H_B=[%.2f, %.2f]\n', toc, min(H_B), max(H_B));
    results{end+1} = struct('name','Synth-5000','nBus',5000,'H_B_min',min(H_B),'H_B_max',max(H_B));
catch ME
    fprintf('ERROR: %s\n', ME.message);
end

%% Summary
fprintf('\n=== SUMMARY ===\n');
fprintf('%-15s %6s %10s %10s\n', 'Case', '#Bus', 'H_B_min', 'H_B_max');
fprintf('%s\n', repmat('-', 1, 45));
for i = 1:length(results)
    r = results{i};
    fprintf('%-15s %6d %10.3f %10.3f\n', r.name, r.nBus, r.H_B_min, r.H_B_max);
end
fprintf('\nDone!\n');

%% ========== Helper Functions ==========

function [Ybus, V, H_G, genIdx, loadIdx] = createCase9()
    % WSCC 9-Bus System
    nBus = 9;
    genIdx = [1; 2; 3];
    loadIdx = (4:9)';
    H_G = [23.64; 6.4; 3.01];

    lines = [1,4,0,0.0576; 2,7,0,0.0625; 3,9,0,0.0586;
             4,5,0.01,0.085; 4,6,0.017,0.092; 5,7,0.032,0.161;
             6,9,0.039,0.17; 7,8,0.0085,0.072; 8,9,0.0119,0.1008];

    Ybus = buildYbus(nBus, lines);
    V = ones(nBus, 1) * 1.0;
end

function [Ybus, V, H_G, genIdx, loadIdx] = createCase14()
    nBus = 14;
    genIdx = [1; 2; 3; 6; 8];
    loadIdx = setdiff(1:nBus, genIdx)';
    H_G = [100; 30; 25; 20; 15];

    lines = [1,2,0.01938,0.05917; 1,5,0.05403,0.22304; 2,3,0.04699,0.19797;
             2,4,0.05811,0.17632; 2,5,0.05695,0.17388; 3,4,0.06701,0.17103;
             4,5,0.01335,0.04211; 4,7,0,0.20912; 4,9,0,0.55618;
             5,6,0,0.25202; 6,11,0.09498,0.1989; 6,12,0.12291,0.25581;
             6,13,0.06615,0.13027; 7,8,0,0.17615; 7,9,0.11001,0.2064;
             9,10,0.03181,0.0845; 9,14,0.12711,0.27038; 10,11,0.08205,0.19207;
             12,13,0.22092,0.19988; 13,14,0.17093,0.34802];

    Ybus = buildYbus(nBus, lines);
    V = ones(nBus, 1) * 1.0;
end

function [Ybus, V, H_G, genIdx, loadIdx] = createCase30()
    nBus = 30;
    genIdx = [1; 2; 5; 8; 11; 13];
    loadIdx = setdiff(1:nBus, genIdx)';
    H_G = [100; 30; 25; 20; 15; 12];

    lines = [1,2,0.0192,0.0575; 1,3,0.0452,0.1852; 2,4,0.057,0.1737;
             3,4,0.0132,0.0379; 2,5,0.0472,0.1983; 2,6,0.0581,0.1763;
             4,6,0.0119,0.0414; 5,7,0.046,0.116; 6,7,0.0267,0.082;
             6,8,0.012,0.042; 6,9,0,0.208; 6,10,0,0.556;
             9,11,0,0.208; 9,10,0,0.11; 4,12,0,0.256;
             12,13,0,0.14; 12,14,0.1231,0.2559; 12,15,0.0662,0.1304;
             12,16,0.0945,0.1987; 14,15,0.221,0.1997; 16,17,0.0824,0.1923;
             15,18,0.1073,0.2185; 18,19,0.0639,0.1292; 19,20,0.034,0.068;
             10,20,0.0936,0.209; 10,17,0.0324,0.0845; 10,21,0.0348,0.0749;
             10,22,0.0727,0.1499; 21,22,0.0116,0.0236; 15,23,0.1,0.202;
             22,24,0.115,0.179; 23,24,0.132,0.27; 24,25,0.1885,0.3292;
             25,26,0.2544,0.38; 25,27,0.1093,0.2087; 27,28,0,0.396;
             27,29,0.2198,0.4153; 27,30,0.3202,0.6027; 29,30,0.2399,0.4533;
             8,28,0.0636,0.2; 6,28,0.0169,0.0599];

    Ybus = buildYbus(nBus, lines);
    V = ones(nBus, 1) * 1.0;
end

function [Ybus, V, H_G, genIdx, loadIdx] = createCase39()
    nBus = 39;
    genIdx = (30:39)';
    loadIdx = (1:29)';
    H_G = [500; 30.3; 35.8; 28.6; 26; 34.8; 26.4; 24.3; 34.5; 42];

    lines = [1,2,0.0035,0.0411; 1,39,0.001,0.025; 2,3,0.0013,0.0151;
             2,25,0.007,0.0086; 3,4,0.0013,0.0213; 3,18,0.0011,0.0133;
             4,5,0.0008,0.0128; 4,14,0.0008,0.0129; 5,6,0.0002,0.0026;
             5,8,0.0008,0.0112; 6,7,0.0006,0.0092; 6,11,0.0007,0.0082;
             7,8,0.0004,0.0046; 8,9,0.0023,0.0363; 9,39,0.001,0.025;
             10,11,0.0004,0.0043; 10,13,0.0004,0.0043; 13,14,0.0009,0.0101;
             14,15,0.0018,0.0217; 15,16,0.0009,0.0094; 16,17,0.0007,0.0089;
             16,19,0.0016,0.0195; 16,21,0.0008,0.0135; 16,24,0.0003,0.0059;
             17,18,0.0007,0.0082; 17,27,0.0013,0.0173; 21,22,0.0008,0.014;
             22,23,0.0006,0.0096; 23,24,0.0022,0.035; 25,26,0.0032,0.0323;
             26,27,0.0014,0.0147; 26,28,0.0043,0.0474; 26,29,0.0057,0.0625;
             28,29,0.0014,0.0151; 12,11,0.0016,0.0435; 12,13,0.0016,0.0435;
             19,20,0.0007,0.0138; 2,30,0,0.0181; 6,31,0,0.025;
             10,32,0,0.02; 19,33,0,0.0103; 20,34,0,0.0054;
             22,35,0,0.0143; 23,36,0,0.0272; 25,37,0,0.0232;
             29,38,0,0.0156];

    Ybus = buildYbus(nBus, lines);
    V = ones(nBus, 1) * 1.0;
end

function [Ybus, V, H_G, genIdx, loadIdx] = createCase118()
    nBus = 118;
    genBuses = [1,4,6,8,10,12,15,18,19,24,25,26,27,31,32,34,36,40,42,46,...
                49,54,55,56,59,61,62,65,66,69,70,72,73,74,76,77,80,85,87,...
                89,90,91,92,99,100,103,104,105,107,110,111,112,113,116];
    genIdx = genBuses';
    loadIdx = setdiff(1:nBus, genBuses)';
    H_G = 5 + 10*rand(length(genIdx), 1);
    H_G(1) = 50;

    % Build mesh network
    lines = [];
    for i = 1:nBus-1
        lines = [lines; i, i+1, 0.01, 0.08];
    end
    lines = [lines; nBus, 1, 0.01, 0.08];
    for i = 1:15:100
        lines = [lines; i, min(i+15, nBus), 0.02, 0.12];
    end

    Ybus = buildYbus(nBus, lines);
    V = ones(nBus, 1) * 1.0;
end

function [Ybus, V, H_G, genIdx, loadIdx] = createCase300()
    nBus = 300;
    genIdx = (1:5:150)';
    loadIdx = setdiff(1:nBus, genIdx)';
    H_G = 5 + 15*rand(length(genIdx), 1);
    H_G(1) = 100;

    lines = [];
    for i = 1:nBus-1
        lines = [lines; i, i+1, 0.005, 0.04];
    end
    for i = 1:20:280
        lines = [lines; i, min(i+25, nBus), 0.01, 0.08];
    end

    Ybus = buildYbus(nBus, lines);
    V = ones(nBus, 1) * 1.0;
end

function [Ybus, V, H_G, genIdx, loadIdx] = createSyntheticCase(nBus, nGen)
    genIdx = round(linspace(1, nBus*0.6, nGen))';
    loadIdx = setdiff(1:nBus, genIdx)';
    H_G = 5 + 15*rand(nGen, 1);
    H_G(1) = 100;

    % Sparse chain + cross links
    lines = [];
    for i = 1:nBus-1
        lines = [lines; i, i+1, 0.002, 0.02];
    end
    step = max(1, floor(nBus/50));
    for i = 1:step:nBus-step
        lines = [lines; i, min(i+step+5, nBus), 0.005, 0.05];
    end

    Ybus = buildYbus(nBus, lines);
    V = ones(nBus, 1) * 1.0;
end

function Ybus = buildYbus(nBus, lines)
    Ybus = sparse(nBus, nBus);
    for k = 1:size(lines, 1)
        i = lines(k, 1);
        j = lines(k, 2);
        R = lines(k, 3);
        X = lines(k, 4);
        z = R + 1j*X;
        if abs(z) > 1e-10
            y = 1/z;
        else
            y = 0;
        end
        Ybus(i,j) = Ybus(i,j) - y;
        Ybus(j,i) = Ybus(j,i) - y;
        Ybus(i,i) = Ybus(i,i) + y;
        Ybus(j,j) = Ybus(j,j) + y;
    end
end
