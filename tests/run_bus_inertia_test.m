%% run_bus_inertia_test.m
% Quick test script for Bus Inertia Estimation (standalone version)
%
% This script can be run directly from the bus_inertia_project directory
% without needing to add paths manually.
%
% Theory from: "Assessment of Bus Inertia to Enhance Dynamic Flexibility
% of Hybrid Power Systems" (IEEE Trans. Power Delivery, 2023)
%
% Author: Bus Inertia Project
% Date: 2026-01-20

clear; clc; close all;

%% Add path
addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('================================================\n');
fprintf('Bus Inertia Estimation - Quick Test\n');
fprintf('================================================\n\n');

%% Test Case: 4-Machine 2-Area System (from paper)
fprintf('Test Case: 4-Machine 2-Area System\n');
fprintf('----------------------------------\n');

% System configuration
n_bus = 11;
genBusIdx = [1; 2; 3; 4];  % Generator buses (G1-G4)
loadBusIdx = [5; 6; 7; 8; 9; 10; 11];  % Load/tie buses

% Generator inertia (from paper Fig. 1)
% Case 1: Base case (H1=H2=58.5s, H3=H4=55.575s)
H_G = [58.5; 58.5; 55.575; 55.575];

fprintf('Generator Inertia:\n');
fprintf('  G1: %.2f sec, G2: %.2f sec\n', H_G(1), H_G(2));
fprintf('  G3: %.2f sec, G4: %.2f sec\n', H_G(3), H_G(4));
fprintf('  Total: %.2f sec\n\n', sum(H_G));

% Line data: [From, To, R, X, B]
% Simplified 4-machine 2-area system
lineData = [
    1, 5, 0.0,   0.025, 0;      % G1 to Bus 5
    2, 6, 0.0,   0.025, 0;      % G2 to Bus 6
    3, 10, 0.0,  0.025, 0;      % G3 to Bus 10
    4, 11, 0.0,  0.025, 0;      % G4 to Bus 11
    5, 6, 0.0025, 0.025, 0.044; % Bus 5-6
    6, 7, 0.001, 0.01, 0.022;   % Bus 6-7
    7, 8, 0.011, 0.11, 0.195;   % Bus 7-8 (tie line)
    8, 9, 0.011, 0.11, 0.195;   % Bus 8-9 (tie line)
    9, 10, 0.001, 0.01, 0.022;  % Bus 9-10
    10, 11, 0.0025, 0.025, 0.044; % Bus 10-11
];

% Build Ybus
Ybus = zeros(n_bus, n_bus);
for k = 1:size(lineData, 1)
    i = lineData(k, 1);
    j = lineData(k, 2);
    R = lineData(k, 3);
    X = lineData(k, 4);
    B = lineData(k, 5);

    z_ij = R + 1j*X;
    if abs(z_ij) > 1e-10
        y_ij = 1 / z_ij;
    else
        y_ij = 0;
    end
    y_sh = 1j * B / 2;

    Ybus(i, j) = Ybus(i, j) - y_ij;
    Ybus(j, i) = Ybus(j, i) - y_ij;
    Ybus(i, i) = Ybus(i, i) + y_ij + y_sh;
    Ybus(j, j) = Ybus(j, j) + y_ij + y_sh;
end

% Bus voltages (typical power flow)
V = ones(n_bus, 1);
V(1) = 1.03 * exp(1j * deg2rad(20));
V(2) = 1.01 * exp(1j * deg2rad(10));
V(3) = 1.03 * exp(1j * deg2rad(-6));
V(4) = 1.01 * exp(1j * deg2rad(-16));
V(5:11) = [1.01; 1.00; 0.99; 0.98; 0.99; 1.00; 1.01] .* ...
          exp(1j * deg2rad([15; 8; 2; -2; -8; -10; -12]));

%% Run Bus Inertia Estimation
fprintf('Running Bus Inertia Estimation...\n\n');
[H_B, W_c, Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(Ybus, V, H_G, genBusIdx, loadBusIdx);

%% Display Connection Matrix
fprintf('\n=== Connection Matrix W_c ===\n');
fprintf('%-8s', 'Bus');
for j = 1:length(genBusIdx)
    fprintf('  G%d    ', j);
end
fprintf('\n');
fprintf('%s\n', repmat('-', 1, 40));
for i = 1:length(loadBusIdx)
    fprintf('Bus %-3d ', loadBusIdx(i));
    for j = 1:length(genBusIdx)
        fprintf(' %.3f  ', W_c(i,j));
    end
    fprintf('\n');
end

%% Visualization
figure('Position', [100, 100, 1000, 400]);

% Subplot 1: Bus Inertia
subplot(1, 2, 1);
bar(loadBusIdx, H_B, 'FaceColor', [0.3, 0.6, 0.9]);
hold on;
bar(genBusIdx, H_G, 'FaceColor', [0.9, 0.3, 0.3]);
xlabel('Bus Number');
ylabel('Inertia (sec)');
title('Inertia Distribution');
legend('Load Bus', 'Generator', 'Location', 'best');
grid on;

% Subplot 2: Connection Matrix Heatmap
subplot(1, 2, 2);
imagesc(W_c);
colorbar;
colormap('hot');
xlabel('Generator');
ylabel('Load Bus');
title('Connection Weight Matrix');
set(gca, 'XTick', 1:4, 'XTickLabel', {'G1', 'G2', 'G3', 'G4'});
set(gca, 'YTick', 1:7, 'YTickLabel', loadBusIdx);

% Add text
for i = 1:size(W_c, 1)
    for j = 1:size(W_c, 2)
        text(j, i, sprintf('%.2f', W_c(i,j)), ...
            'HorizontalAlignment', 'center', 'Color', 'w', 'FontWeight', 'bold');
    end
end

sgtitle('4-Machine 2-Area System - Bus Inertia Analysis', 'FontSize', 14);

%% Summary
fprintf('\n=== Summary ===\n');
fprintf('System inertia strength: %.2f sec\n', Sysstr);
fprintf('Total generator inertia: %.2f sec\n', sum(H_G));
fprintf('\nExpected from paper:\n');
fprintf('- Buses 5,6,7 should have higher inertia (closer to G1,G2)\n');
fprintf('- Buses 9,10,11 should have lower inertia (closer to G3,G4)\n');
fprintf('- Bus 8 should have mixed influence from all generators\n');

fprintf('\nOur results:\n');
for i = 1:length(loadBusIdx)
    fprintf('  Bus %d: H = %.2f sec\n', loadBusIdx(i), H_B(i));
end

fprintf('\n================================================\n');
fprintf('Test completed successfully!\n');
fprintf('================================================\n');
