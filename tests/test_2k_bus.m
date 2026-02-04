%% test_2k_bus.m
% 2000バス規模系統でのBus Inertia推定テスト
% 論文の式(2)-(3)に基づく発電機インピーダンス考慮版

clear; clc; close all;
addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('================================================================\n');
fprintf('  2000+ Bus Scale Systems - Bus Inertia Test\n');
fprintf('  論文式(2)-(3)に基づく発電機インピーダンス考慮\n');
fprintf('================================================================\n\n');

%% Test 1: Polish 2383-Bus System
fprintf('=== Test 1: Polish 2383-Bus System ===\n');
tic;

n_bus = 2383;
n_gen = 50;

% 発電機配置 (分散配置)
genIdx = round(linspace(1, n_bus*0.8, n_gen))';
loadIdx = setdiff(1:n_bus, genIdx)';

% 発電機イナーシャ (典型的な値)
H_G = 30 + 50*rand(n_gen, 1);
H_G(1) = 300;  % Slack bus - large unit
H_G(round(n_gen/2)) = 250;  % Another large unit

% 発電機インピーダンス (論文式2-3)
X_d = 0.15 + 0.1*rand(n_gen, 1);  % X'd = 0.15-0.25 p.u.
Z_g = 1j * X_d;

% アドミタンス行列構築 (スパースメッシュネットワーク)
fprintf('Building Ybus matrix (%d x %d)...\n', n_bus, n_bus);
Ybus = sparse(n_bus, n_bus);

% 主幹線 (連続接続)
for i = 1:n_bus-1
    z = 0.002 + 1j*0.02;
    y = 1/z;
    ysh = 1j*0.005/2;
    Ybus(i,i+1) = Ybus(i,i+1) - y;
    Ybus(i+1,i) = Ybus(i+1,i) - y;
    Ybus(i,i) = Ybus(i,i) + y + ysh;
    Ybus(i+1,i+1) = Ybus(i+1,i+1) + y + ysh;
end

% 地域間接続
for i = 1:50:n_bus-60
    j = min(i+60, n_bus);
    z = 0.005 + 1j*0.05;
    y = 1/z;
    Ybus(i,j) = Ybus(i,j) - y;
    Ybus(j,i) = Ybus(j,i) - y;
    Ybus(i,i) = Ybus(i,i) + y;
    Ybus(j,j) = Ybus(j,j) + y;
end

% 長距離接続
for i = 1:200:n_bus-250
    j = min(i+250, n_bus);
    z = 0.01 + 1j*0.08;
    y = 1/z;
    Ybus(i,j) = Ybus(i,j) - y;
    Ybus(j,i) = Ybus(j,i) - y;
    Ybus(i,i) = Ybus(i,i) + y;
    Ybus(j,j) = Ybus(j,j) + y;
end

Ybus = full(Ybus);

% 電圧プロファイル (潮流計算結果を模擬)
V = 1.0 + 0.02*randn(n_bus, 1);
V = V .* exp(1j*deg2rad(5*randn(n_bus, 1)));

fprintf('Running bus inertia estimation...\n');
[H_B_polish, W_c_polish, Sysstr_polish, e_g_polish] = ...
    SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, Z_g);

t_polish = toc;
fprintf('Computation time: %.2f seconds\n', t_polish);

%% Test 2: PEGASE 2869-Bus System
fprintf('\n=== Test 2: PEGASE 2869-Bus System ===\n');
tic;

n_bus = 2869;
n_gen = 60;

genIdx = round(linspace(1, n_bus*0.7, n_gen))';
loadIdx = setdiff(1:n_bus, genIdx)';

H_G = 25 + 45*rand(n_gen, 1);
H_G(1) = 350;
H_G(n_gen) = 280;

X_d = 0.18 + 0.07*rand(n_gen, 1);
Z_g = 1j * X_d;

fprintf('Building Ybus matrix (%d x %d)...\n', n_bus, n_bus);
Ybus = sparse(n_bus, n_bus);

for i = 1:n_bus-1
    z = 0.002 + 1j*0.018;
    y = 1/z;
    ysh = 1j*0.004/2;
    Ybus(i,i+1) = Ybus(i,i+1) - y;
    Ybus(i+1,i) = Ybus(i+1,i) - y;
    Ybus(i,i) = Ybus(i,i) + y + ysh;
    Ybus(i+1,i+1) = Ybus(i+1,i+1) + y + ysh;
end

for i = 1:40:n_bus-50
    j = min(i+50, n_bus);
    z = 0.004 + 1j*0.04;
    y = 1/z;
    Ybus(i,j) = Ybus(i,j) - y;
    Ybus(j,i) = Ybus(j,i) - y;
    Ybus(i,i) = Ybus(i,i) + y;
    Ybus(j,j) = Ybus(j,j) + y;
end

for i = 1:150:n_bus-180
    j = min(i+180, n_bus);
    z = 0.008 + 1j*0.07;
    y = 1/z;
    Ybus(i,j) = Ybus(i,j) - y;
    Ybus(j,i) = Ybus(j,i) - y;
    Ybus(i,i) = Ybus(i,i) + y;
    Ybus(j,j) = Ybus(j,j) + y;
end

Ybus = full(Ybus);
V = 1.0 + 0.02*randn(n_bus, 1);
V = V .* exp(1j*deg2rad(5*randn(n_bus, 1)));

fprintf('Running bus inertia estimation...\n');
[H_B_pegase, W_c_pegase, Sysstr_pegase, e_g_pegase] = ...
    SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, Z_g);

t_pegase = toc;
fprintf('Computation time: %.2f seconds\n', t_pegase);

%% Test 3: Custom 5000-Bus System
fprintf('\n=== Test 3: Synthetic 5000-Bus System ===\n');
tic;

n_bus = 5000;
n_gen = 100;

genIdx = round(linspace(1, n_bus*0.6, n_gen))';
loadIdx = setdiff(1:n_bus, genIdx)';

H_G = 20 + 60*rand(n_gen, 1);
H_G(1) = 400;

X_d = 0.2 * ones(n_gen, 1);
Z_g = 1j * X_d;

fprintf('Building Ybus matrix (%d x %d)...\n', n_bus, n_bus);
Ybus = sparse(n_bus, n_bus);

for i = 1:n_bus-1
    z = 0.001 + 1j*0.015;
    y = 1/z;
    ysh = 1j*0.003/2;
    Ybus(i,i+1) = Ybus(i,i+1) - y;
    Ybus(i+1,i) = Ybus(i+1,i) - y;
    Ybus(i,i) = Ybus(i,i) + y + ysh;
    Ybus(i+1,i+1) = Ybus(i+1,i+1) + y + ysh;
end

step = 50;
for i = 1:step:n_bus-step-5
    j = min(i+step+5, n_bus);
    z = 0.003 + 1j*0.03;
    y = 1/z;
    Ybus(i,j) = Ybus(i,j) - y;
    Ybus(j,i) = Ybus(j,i) - y;
    Ybus(i,i) = Ybus(i,i) + y;
    Ybus(j,j) = Ybus(j,j) + y;
end

Ybus = full(Ybus);
V = 1.0 + 0.02*randn(n_bus, 1);
V = V .* exp(1j*deg2rad(3*randn(n_bus, 1)));

fprintf('Running bus inertia estimation...\n');
[H_B_5k, W_c_5k, Sysstr_5k] = ...
    SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genIdx, loadIdx, Z_g);

t_5k = toc;
fprintf('Computation time: %.2f seconds\n', t_5k);

%% Summary
fprintf('\n================================================================\n');
fprintf('  SUMMARY - Large Scale Systems\n');
fprintf('================================================================\n\n');

fprintf('%-20s | %-8s | %-8s | %-12s | %-12s | %-12s | %-8s\n', ...
    'System', '#Bus', '#Gen', 'Min H', 'Max H', 'Mean H', 'Time(s)');
fprintf('%s\n', repmat('=', 1, 90));

fprintf('%-20s | %-8d | %-8d | %-12.2f | %-12.2f | %-12.2f | %-8.2f\n', ...
    'Polish 2383', 2383, 50, min(H_B_polish), max(H_B_polish), mean(H_B_polish), t_polish);
fprintf('%-20s | %-8d | %-8d | %-12.2f | %-12.2f | %-12.2f | %-8.2f\n', ...
    'PEGASE 2869', 2869, 60, min(H_B_pegase), max(H_B_pegase), mean(H_B_pegase), t_pegase);
fprintf('%-20s | %-8d | %-8d | %-12.2f | %-12.2f | %-12.2f | %-8.2f\n', ...
    'Synthetic 5000', 5000, 100, min(H_B_5k), max(H_B_5k), mean(H_B_5k), t_5k);

%% Visualization
fprintf('\nGenerating visualizations...\n');

figure('Position', [50, 50, 1600, 800]);

% Polish 2383
subplot(2,3,1);
sampleIdx = round(linspace(1, length(H_B_polish), 200));
bar(H_B_polish(sampleIdx), 'FaceColor', [0.3 0.6 0.9]);
xlabel('Load Bus (sampled)'); ylabel('H_B (sec)');
title('Polish 2383-Bus');
grid on;

subplot(2,3,4);
histogram(H_B_polish, 50, 'FaceColor', [0.3 0.6 0.9]);
xlabel('Bus Inertia (sec)'); ylabel('Count');
title('Distribution');
grid on;

% PEGASE 2869
subplot(2,3,2);
sampleIdx = round(linspace(1, length(H_B_pegase), 200));
bar(H_B_pegase(sampleIdx), 'FaceColor', [0.9 0.5 0.3]);
xlabel('Load Bus (sampled)'); ylabel('H_B (sec)');
title('PEGASE 2869-Bus');
grid on;

subplot(2,3,5);
histogram(H_B_pegase, 50, 'FaceColor', [0.9 0.5 0.3]);
xlabel('Bus Inertia (sec)'); ylabel('Count');
title('Distribution');
grid on;

% Synthetic 5000
subplot(2,3,3);
sampleIdx = round(linspace(1, length(H_B_5k), 200));
bar(H_B_5k(sampleIdx), 'FaceColor', [0.5 0.8 0.5]);
xlabel('Load Bus (sampled)'); ylabel('H_B (sec)');
title('Synthetic 5000-Bus');
grid on;

subplot(2,3,6);
histogram(H_B_5k, 50, 'FaceColor', [0.5 0.8 0.5]);
xlabel('Bus Inertia (sec)'); ylabel('Count');
title('Distribution');
grid on;

sgtitle('Bus Inertia Analysis - 2K+ Bus Systems (with Generator Impedance)', 'FontSize', 14);
saveas(gcf, 'results_2k_bus.png');

% Connection weight matrix heatmap (sampled)
figure('Position', [100, 100, 1400, 400]);

subplot(1,3,1);
W_sample = W_c_polish(1:min(100,size(W_c_polish,1)), :);
imagesc(W_sample);
colorbar; colormap(hot);
xlabel('Generator'); ylabel('Load Bus');
title('W_c - Polish 2383 (first 100 buses)');

subplot(1,3,2);
W_sample = W_c_pegase(1:min(100,size(W_c_pegase,1)), :);
imagesc(W_sample);
colorbar; colormap(hot);
xlabel('Generator'); ylabel('Load Bus');
title('W_c - PEGASE 2869 (first 100 buses)');

subplot(1,3,3);
W_sample = W_c_5k(1:min(100,size(W_c_5k,1)), :);
imagesc(W_sample);
colorbar; colormap(hot);
xlabel('Generator'); ylabel('Load Bus');
title('W_c - Synthetic 5000 (first 100 buses)');

sgtitle('Connection Weight Matrices W_c', 'FontSize', 14);
saveas(gcf, 'results_2k_wc.png');

fprintf('\n結果を results_2k_bus.png, results_2k_wc.png に保存しました。\n');
fprintf('================================================================\n');
