%% run_stability_analysis.m
% Complete Stability Analysis with Bus Inertia and IBR Integration
%
% Test Cases:
% 1. IEEE 39-Bus (Base case - no IBR)
% 2. IEEE 39-Bus with GFL (Grid-Following) Inverters
% 3. IEEE 39-Bus with GFM (Grid-Forming) Inverters
% 4. IEEE 39-Bus with Mixed IBR (GFL + GFM)
% 5. High IBR Penetration Scenario
%
% Author: Bus Inertia Project
% Date: 2026-01-20

clear; clc; close all;

addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('================================================================\n');
fprintf('Power System Stability Analysis with IBR Integration\n');
fprintf('================================================================\n\n');

%% Build IEEE 39-Bus System
fprintf('Building IEEE 39-Bus System...\n');

n_bus = 39;
genBusIdx = (30:39)';
loadBusIdx = (1:29)';

% Generator parameters
H_G = [500; 30.3; 35.8; 28.6; 26; 34.8; 26.4; 24.3; 34.5; 42];  % Inertia (s)
D_G = H_G * 0.1;  % Damping (proportional to inertia)

% Line data
lineData = [
    1,2,0.0035,0.0411,0.6987; 1,39,0.001,0.025,0.75;
    2,3,0.0013,0.0151,0.2572; 2,25,0.007,0.0086,0.146;
    3,4,0.0013,0.0213,0.2214; 3,18,0.0011,0.0133,0.2138;
    4,5,0.0008,0.0128,0.1342; 4,14,0.0008,0.0129,0.1382;
    5,6,0.0002,0.0026,0.0434; 5,8,0.0008,0.0112,0.1476;
    6,7,0.0006,0.0092,0.113; 6,11,0.0007,0.0082,0.1389;
    7,8,0.0004,0.0046,0.078; 8,9,0.0023,0.0363,0.3804;
    9,39,0.001,0.025,1.2; 10,11,0.0004,0.0043,0.0729;
    10,13,0.0004,0.0043,0.0729; 13,14,0.0009,0.0101,0.1723;
    14,15,0.0018,0.0217,0.366; 15,16,0.0009,0.0094,0.171;
    16,17,0.0007,0.0089,0.1342; 16,19,0.0016,0.0195,0.304;
    16,21,0.0008,0.0135,0.2548; 16,24,0.0003,0.0059,0.068;
    17,18,0.0007,0.0082,0.1319; 17,27,0.0013,0.0173,0.3216;
    21,22,0.0008,0.014,0.2565; 22,23,0.0006,0.0096,0.1846;
    23,24,0.0022,0.035,0.361; 25,26,0.0032,0.0323,0.513;
    26,27,0.0014,0.0147,0.2396; 26,28,0.0043,0.0474,0.7802;
    26,29,0.0057,0.0625,1.029; 28,29,0.0014,0.0151,0.249;
    2,30,0,0.0181,0; 6,31,0,0.025,0; 10,32,0,0.02,0;
    19,33,0,0.0103,0; 20,34,0,0.0054,0; 22,35,0,0.0143,0;
    23,36,0,0.0272,0; 25,37,0,0.0232,0; 29,38,0,0.0156,0;
    12,11,0.0016,0.0435,0; 12,13,0.0016,0.0435,0;
    19,20,0.0007,0.0138,0;
];

% Build Ybus
Ybus = zeros(n_bus);
for k = 1:size(lineData, 1)
    i = lineData(k,1); j = lineData(k,2);
    R = lineData(k,3); X = lineData(k,4); B = lineData(k,5);
    z = R + 1j*X;
    y = 0; if abs(z) > 1e-10, y = 1/z; end
    ysh = 1j*B/2;
    Ybus(i,j) = Ybus(i,j) - y;
    Ybus(j,i) = Ybus(j,i) - y;
    Ybus(i,i) = Ybus(i,i) + y + ysh;
    Ybus(j,j) = Ybus(j,j) + y + ysh;
end

% Bus voltages
V = ones(n_bus, 1) * 1.02 * exp(1j * deg2rad(-5));

fprintf('System built: %d buses, %d generators\n\n', n_bus, length(genBusIdx));

%% ========================================================================
% CASE 1: Base Case (No IBR)
% ========================================================================
fprintf('****************************************************************\n');
fprintf('CASE 1: Base Case (No IBR)\n');
fprintf('****************************************************************\n');

IBR_data_none = struct();
IBR_data_none.busIdx = [];
IBR_data_none.type = {};
IBR_data_none.P_rated = [];
IBR_data_none.kp_pll = [];
IBR_data_none.ki_pll = [];
IBR_data_none.H_vsg = [];
IBR_data_none.D_vsg = [];

options = struct('plot', true, 'Wbase', 2*pi*60);

results_base = SimplusGT.Synchron.StabilityAnalysis(Ybus, V, H_G, D_G, ...
    genBusIdx, loadBusIdx, IBR_data_none, options);

%% ========================================================================
% CASE 2: With GFL (Grid-Following) Inverters
% ========================================================================
fprintf('\n****************************************************************\n');
fprintf('CASE 2: With GFL Inverters (PV at weak buses)\n');
fprintf('****************************************************************\n');

% Connect GFL inverters at low-inertia (weak) buses
% Based on bus inertia analysis: Bus 20 is weakest
[~, sortIdx] = sort(results_base.H_B, 'ascend');
weak_buses = loadBusIdx(sortIdx(1:3));  % 3 weakest buses

IBR_data_gfl = struct();
IBR_data_gfl.busIdx = weak_buses;
IBR_data_gfl.type = {'GFL', 'GFL', 'GFL'};
IBR_data_gfl.P_rated = [100; 100; 100];  % 100 MW each
IBR_data_gfl.kp_pll = [50; 50; 50];      % PLL gains
IBR_data_gfl.ki_pll = [500; 500; 500];
IBR_data_gfl.H_vsg = [0; 0; 0];          % No virtual inertia
IBR_data_gfl.D_vsg = [0; 0; 0];

fprintf('GFL IBR locations (weak buses): ');
fprintf('%d ', weak_buses);
fprintf('\n');

results_gfl = SimplusGT.Synchron.StabilityAnalysis(Ybus, V, H_G, D_G, ...
    genBusIdx, loadBusIdx, IBR_data_gfl, options);

%% ========================================================================
% CASE 3: With GFM (Grid-Forming) Inverters
% ========================================================================
fprintf('\n****************************************************************\n');
fprintf('CASE 3: With GFM Inverters (Virtual Inertia)\n');
fprintf('****************************************************************\n');

% Connect GFM inverters at same weak buses
IBR_data_gfm = struct();
IBR_data_gfm.busIdx = weak_buses;
IBR_data_gfm.type = {'GFM', 'GFM', 'GFM'};
IBR_data_gfm.P_rated = [100; 100; 100];  % 100 MW each
IBR_data_gfm.kp_pll = [0; 0; 0];         % Not used for GFM
IBR_data_gfm.ki_pll = [0; 0; 0];
IBR_data_gfm.H_vsg = [5; 5; 5];          % 5 seconds virtual inertia
IBR_data_gfm.D_vsg = [20; 20; 20];       % Virtual damping

fprintf('GFM IBR locations (weak buses): ');
fprintf('%d ', weak_buses);
fprintf('\nVirtual inertia: %.1f sec each\n', IBR_data_gfm.H_vsg(1));

results_gfm = SimplusGT.Synchron.StabilityAnalysis(Ybus, V, H_G, D_G, ...
    genBusIdx, loadBusIdx, IBR_data_gfm, options);

%% ========================================================================
% CASE 4: Mixed IBR (GFL + GFM)
% ========================================================================
fprintf('\n****************************************************************\n');
fprintf('CASE 4: Mixed IBR Configuration\n');
fprintf('****************************************************************\n');

% GFL at very weak buses, GFM at moderately weak buses
very_weak = weak_buses(1:2);
mod_weak = loadBusIdx(sortIdx(4:5));

IBR_data_mixed = struct();
IBR_data_mixed.busIdx = [very_weak; mod_weak];
IBR_data_mixed.type = {'GFL', 'GFL', 'GFM', 'GFM'};
IBR_data_mixed.P_rated = [150; 150; 100; 100];
IBR_data_mixed.kp_pll = [50; 50; 0; 0];
IBR_data_mixed.ki_pll = [500; 500; 0; 0];
IBR_data_mixed.H_vsg = [0; 0; 8; 8];
IBR_data_mixed.D_vsg = [0; 0; 30; 30];

fprintf('GFL at buses: '); fprintf('%d ', very_weak); fprintf('\n');
fprintf('GFM at buses: '); fprintf('%d ', mod_weak); fprintf('\n');

results_mixed = SimplusGT.Synchron.StabilityAnalysis(Ybus, V, H_G, D_G, ...
    genBusIdx, loadBusIdx, IBR_data_mixed, options);

%% ========================================================================
% CASE 5: High IBR Penetration (Replace Generators)
% ========================================================================
fprintf('\n****************************************************************\n');
fprintf('CASE 5: High IBR Penetration Scenario\n');
fprintf('****************************************************************\n');

% Reduce synchronous generator inertia (simulating retirement)
H_G_reduced = H_G;
H_G_reduced(2:4) = H_G(2:4) * 0.3;  % 70% reduction
D_G_reduced = H_G_reduced * 0.1;

% Add many IBRs to compensate
ibr_buses = loadBusIdx(sortIdx(1:8));  % 8 weak buses
n_ibr_high = length(ibr_buses);

IBR_data_high = struct();
IBR_data_high.busIdx = ibr_buses;
IBR_data_high.type = repmat({'GFM'}, 1, n_ibr_high);
IBR_data_high.P_rated = 200 * ones(n_ibr_high, 1);
IBR_data_high.kp_pll = zeros(n_ibr_high, 1);
IBR_data_high.ki_pll = zeros(n_ibr_high, 1);
IBR_data_high.H_vsg = 6 * ones(n_ibr_high, 1);
IBR_data_high.D_vsg = 25 * ones(n_ibr_high, 1);

fprintf('Reduced SG inertia: G2-G4 at 30%% capacity\n');
fprintf('GFM IBRs at %d buses with H_vsg = %.1f sec\n', n_ibr_high, 6);

results_high = SimplusGT.Synchron.StabilityAnalysis(Ybus, V, H_G_reduced, D_G_reduced, ...
    genBusIdx, loadBusIdx, IBR_data_high, options);

%% ========================================================================
% COMPARISON SUMMARY
% ========================================================================
fprintf('\n');
fprintf('================================================================\n');
fprintf('STABILITY ANALYSIS COMPARISON\n');
fprintf('================================================================\n\n');

cases = {'Base (No IBR)', 'GFL Only', 'GFM Only', 'Mixed', 'High Penetration'};
results_all = {results_base, results_gfl, results_gfm, results_mixed, results_high};

fprintf('%-20s | %-8s | %-12s | %-12s | %-10s\n', ...
    'Case', 'Stable', 'Min Damping', 'Max RoCoF', 'Sys Strength');
fprintf('%s\n', repmat('=', 1, 75));

for i = 1:5
    r = results_all{i};
    fprintf('%-20s | %-8s | %-12.4f | %-12.4f | %-10.2f\n', ...
        cases{i}, string(r.stable), r.min_damping, r.max_RoCoF, r.Sysstr);
end

%% Comparison Plots
figure('Name', 'Case Comparison', 'Position', [100, 100, 1400, 600]);

% Subplot 1: Eigenvalue comparison
subplot(1, 3, 1);
colors = {'b', 'r', 'g', 'm', 'c'};
markers = {'o', 's', 'd', '^', 'v'};
hold on;
for i = 1:5
    eig = results_all{i}.eigenvalues;
    scatter(real(eig), imag(eig)/(2*pi), 50, colors{i}, markers{i}, 'filled', ...
        'DisplayName', cases{i});
end
xline(0, 'k--', 'LineWidth', 1.5);
xlabel('Real Part (1/s)');
ylabel('Frequency (Hz)');
title('Eigenvalue Comparison');
legend('Location', 'best');
grid on;

% Subplot 2: Damping ratio comparison
subplot(1, 3, 2);
min_damp = zeros(5, 1);
for i = 1:5
    dr = results_all{i}.damping_ratio;
    min_damp(i) = min(dr(dr > 0));
end
bar(min_damp);
set(gca, 'XTickLabel', cases, 'XTickLabelRotation', 30);
ylabel('Minimum Damping Ratio');
title('Damping Comparison');
yline(0.05, 'r--', 'LineWidth', 1.5);
text(3, 0.055, 'Critical: 5%', 'Color', 'r');
grid on;

% Subplot 3: RoCoF comparison
subplot(1, 3, 3);
rocof = zeros(5, 1);
for i = 1:5
    rocof(i) = results_all{i}.max_RoCoF;
end
bar(rocof, 'FaceColor', [0.9, 0.5, 0.3]);
set(gca, 'XTickLabel', cases, 'XTickLabelRotation', 30);
ylabel('Max RoCoF (Hz/s)');
title('RoCoF Comparison');
grid on;

sgtitle('Stability Analysis: IBR Impact Comparison', 'FontSize', 14, 'FontWeight', 'bold');

%% Bus Inertia Change with GFM
figure('Name', 'Effective Inertia', 'Position', [150, 150, 1000, 500]);

subplot(1, 2, 1);
bar([results_base.H_B, results_gfm.H_eff]);
xlabel('Load Bus Index');
ylabel('Inertia (sec)');
title('Bus Inertia: Base vs GFM');
legend('Base', 'With GFM', 'Location', 'best');
grid on;

subplot(1, 2, 2);
improvement = (results_gfm.H_eff - results_base.H_B) ./ results_base.H_B * 100;
bar(improvement);
xlabel('Load Bus Index');
ylabel('Improvement (%)');
title('Inertia Improvement with GFM');
grid on;

% Mark IBR locations
hold on;
for i = 1:length(weak_buses)
    idx = find(loadBusIdx == weak_buses(i));
    if ~isempty(idx)
        bar(idx, improvement(idx), 'FaceColor', 'g');
    end
end

sgtitle('GFM Virtual Inertia Contribution', 'FontSize', 14);

%% Final Summary
fprintf('\n');
fprintf('================================================================\n');
fprintf('KEY FINDINGS\n');
fprintf('================================================================\n');
fprintf('\n1. GFL Inverters:\n');
fprintf('   - No virtual inertia contribution\n');
fprintf('   - May reduce damping if PLL is poorly tuned\n');
fprintf('   - SCR requirements: typically SCR > 2-3\n');

fprintf('\n2. GFM Inverters:\n');
fprintf('   - Provide virtual inertia (H_vsg = 5-10 sec typical)\n');
fprintf('   - Improve frequency stability\n');
fprintf('   - Can support weak grids (low SCR)\n');

fprintf('\n3. High IBR Penetration:\n');
fprintf('   - System strength decreases with SG retirement\n');
fprintf('   - GFM can compensate for lost inertia\n');
fprintf('   - Optimal placement at weak (low inertia) buses\n');

fprintf('\n4. Recommendations:\n');
fprintf('   - Use GFM at buses with H_B < %.1f sec\n', median(results_base.H_B));
fprintf('   - Maintain system damping ratio > 5%%\n');
fprintf('   - Monitor RoCoF limits (typically < 1-2 Hz/s)\n');

fprintf('\n================================================================\n');
fprintf('Stability Analysis Complete!\n');
fprintf('================================================================\n');
