%% plot_all_examples.m
% Generate Bus Inertia colored diagrams for ALL test systems
%
% Test Systems:
% 1. 4-Machine 2-Area System
% 2. WSCC 9-Bus System
% 3. IEEE 14-Bus System
% 4. IEEE 30-Bus System
% 5. IEEE 39-Bus New England System
% 6. IEEE 57-Bus System
% 7. IEEE 68-Bus NETS-NYPS System
% 8. IEEE 118-Bus System
%
% Color: Green = High Inertia (Strong), Red = Low Inertia (Weak)

clear; clc; close all;

addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('================================================================\n');
fprintf('Bus Inertia Analysis - ALL EXAMPLE SYSTEMS\n');
fprintf('================================================================\n\n');

% Store all results
allResults = struct();

%% ========================================================================
% SYSTEM 1: 4-Machine 2-Area System
% ========================================================================
fprintf('Processing: 4-Machine 2-Area System...\n');

sys1.name = '4-Machine 2-Area System';
sys1.n_bus = 11;
sys1.genIdx = [1; 2; 3; 4];
sys1.loadIdx = [5; 6; 7; 8; 9; 10; 11];
sys1.H_G = [58.5; 58.5; 55.575; 55.575];

sys1.lineData = [
    1, 5; 2, 6; 3, 10; 4, 11;
    5, 6; 6, 7; 7, 8; 8, 9; 9, 10; 10, 11
];
sys1.lineParams = [
    1, 5, 0.0, 0.025, 0;
    2, 6, 0.0, 0.025, 0;
    3, 10, 0.0, 0.025, 0;
    4, 11, 0.0, 0.025, 0;
    5, 6, 0.0025, 0.025, 0.044;
    6, 7, 0.001, 0.01, 0.022;
    7, 8, 0.011, 0.11, 0.195;
    8, 9, 0.011, 0.11, 0.195;
    9, 10, 0.001, 0.01, 0.022;
    10, 11, 0.0025, 0.025, 0.044;
];

sys1.coords = [
    0, 2; 0, 0; 10, 2; 10, 0;  % G1-G4
    1, 2; 1, 0; 2.5, 1; 5, 1; 7.5, 1; 9, 2; 9, 0  % Load buses
];

sys1 = computeBusInertia(sys1);
allResults.sys1 = sys1;

%% ========================================================================
% SYSTEM 2: WSCC 9-Bus System
% ========================================================================
fprintf('Processing: WSCC 9-Bus System...\n');

sys2.name = 'WSCC 9-Bus System';
sys2.n_bus = 9;
sys2.genIdx = [1; 2; 3];
sys2.loadIdx = [4; 5; 6; 7; 8; 9];
sys2.H_G = [23.64; 6.4; 3.01];

sys2.lineParams = [
    9, 8, 0.0119, 0.1008, 0.209;
    7, 8, 0.0085, 0.072, 0.149;
    9, 6, 0.039, 0.17, 0.358;
    7, 5, 0.032, 0.161, 0.306;
    5, 4, 0.01, 0.085, 0.176;
    6, 4, 0.017, 0.092, 0.158;
    2, 7, 0, 0.0625, 0;
    3, 9, 0, 0.0586, 0;
    1, 4, 0, 0.0576, 0;
];

sys2.coords = [
    0, 3;   % 1 (G1)
    6, 3;   % 2 (G2)
    3, 0;   % 3 (G3)
    0, 1.5; % 4
    2, 2.5; % 5
    2, 0.5; % 6
    4, 2.5; % 7
    4, 1.5; % 8
    3, 1;   % 9
];

sys2 = computeBusInertia(sys2);
allResults.sys2 = sys2;

%% ========================================================================
% SYSTEM 3: IEEE 14-Bus System
% ========================================================================
fprintf('Processing: IEEE 14-Bus System...\n');

sys3.name = 'IEEE 14-Bus System';
sys3.n_bus = 14;
sys3.genIdx = [1; 2; 3; 6; 8];
sys3.loadIdx = [4; 5; 7; 9; 10; 11; 12; 13; 14];
sys3.H_G = [100; 30; 25; 20; 15];  % Typical values

sys3.lineParams = [
    1, 2, 0.01938, 0.05917, 0.0528;
    1, 5, 0.05403, 0.22304, 0.0492;
    2, 3, 0.04699, 0.19797, 0.0438;
    2, 4, 0.05811, 0.17632, 0.034;
    2, 5, 0.05695, 0.17388, 0.0346;
    3, 4, 0.06701, 0.17103, 0.0128;
    4, 5, 0.01335, 0.04211, 0;
    4, 7, 0, 0.20912, 0;
    4, 9, 0, 0.55618, 0;
    5, 6, 0, 0.25202, 0;
    6, 11, 0.09498, 0.19890, 0;
    6, 12, 0.12291, 0.25581, 0;
    6, 13, 0.06615, 0.13027, 0;
    7, 8, 0, 0.17615, 0;
    7, 9, 0.11001, 0.20640, 0;
    9, 10, 0.03181, 0.08450, 0;
    9, 14, 0.12711, 0.27038, 0;
    10, 11, 0.08205, 0.19207, 0;
    12, 13, 0.22092, 0.19988, 0;
    13, 14, 0.17093, 0.34802, 0;
];

sys3.coords = [
    0, 5;   % 1
    1, 4;   % 2
    2, 3;   % 3
    1, 2;   % 4
    0, 3;   % 5
    3, 3;   % 6
    2, 1;   % 7
    3, 1;   % 8
    4, 1;   % 9
    5, 1.5; % 10
    5, 2.5; % 11
    4, 4;   % 12
    5, 3.5; % 13
    6, 2;   % 14
];

sys3 = computeBusInertia(sys3);
allResults.sys3 = sys3;

%% ========================================================================
% SYSTEM 4: IEEE 30-Bus System
% ========================================================================
fprintf('Processing: IEEE 30-Bus System...\n');

sys4.name = 'IEEE 30-Bus System';
sys4.n_bus = 30;
sys4.genIdx = [1; 2; 5; 8; 11; 13];
sys4.loadIdx = setdiff(1:30, sys4.genIdx)';
sys4.H_G = [100; 30; 25; 20; 15; 12];

sys4.lineParams = [
    1, 2, 0.0192, 0.0575, 0.0528;
    1, 3, 0.0452, 0.1852, 0.0408;
    2, 4, 0.0570, 0.1737, 0.0368;
    3, 4, 0.0132, 0.0379, 0.0084;
    2, 5, 0.0472, 0.1983, 0.0418;
    2, 6, 0.0581, 0.1763, 0.0374;
    4, 6, 0.0119, 0.0414, 0.009;
    5, 7, 0.0460, 0.1160, 0.0204;
    6, 7, 0.0267, 0.0820, 0.017;
    6, 8, 0.012, 0.042, 0.009;
    6, 9, 0, 0.208, 0;
    6, 10, 0, 0.556, 0;
    9, 11, 0, 0.208, 0;
    9, 10, 0, 0.110, 0;
    4, 12, 0, 0.256, 0;
    12, 13, 0, 0.140, 0;
    12, 14, 0.1231, 0.2559, 0;
    12, 15, 0.0662, 0.1304, 0;
    12, 16, 0.0945, 0.1987, 0;
    14, 15, 0.2210, 0.1997, 0;
    16, 17, 0.0824, 0.1923, 0;
    15, 18, 0.1073, 0.2185, 0;
    18, 19, 0.0639, 0.1292, 0;
    19, 20, 0.0340, 0.0680, 0;
    10, 20, 0.0936, 0.2090, 0;
    10, 17, 0.0324, 0.0845, 0;
    10, 21, 0.0348, 0.0749, 0;
    10, 22, 0.0727, 0.1499, 0;
    21, 22, 0.0116, 0.0236, 0;
    15, 23, 0.1000, 0.2020, 0;
    22, 24, 0.1150, 0.1790, 0;
    23, 24, 0.1320, 0.2700, 0;
    24, 25, 0.1885, 0.3292, 0;
    25, 26, 0.2544, 0.3800, 0;
    25, 27, 0.1093, 0.2087, 0;
    28, 27, 0, 0.3960, 0;
    27, 29, 0.2198, 0.4153, 0;
    27, 30, 0.3202, 0.6027, 0;
    29, 30, 0.2399, 0.4533, 0;
    8, 28, 0.0636, 0.2000, 0.0428;
    6, 28, 0.0169, 0.0599, 0.013;
];

% Circular layout for IEEE 30
theta = linspace(0, 2*pi, 31); theta = theta(1:30);
sys4.coords = [3*cos(theta)', 3*sin(theta)'];

sys4 = computeBusInertia(sys4);
allResults.sys4 = sys4;

%% ========================================================================
% SYSTEM 5: IEEE 39-Bus New England System
% ========================================================================
fprintf('Processing: IEEE 39-Bus System...\n');

sys5.name = 'IEEE 39-Bus (New England)';
sys5.n_bus = 39;
sys5.genIdx = (30:39)';
sys5.loadIdx = (1:29)';
sys5.H_G = [500; 30.3; 35.8; 28.6; 26; 34.8; 26.4; 24.3; 34.5; 42];

sys5.lineParams = [
    1,  2,  0.0035, 0.0411, 0.6987;
    1,  39, 0.001,  0.025,  0.75;
    2,  3,  0.0013, 0.0151, 0.2572;
    2,  25, 0.007,  0.0086, 0.146;
    3,  4,  0.0013, 0.0213, 0.2214;
    3,  18, 0.0011, 0.0133, 0.2138;
    4,  5,  0.0008, 0.0128, 0.1342;
    4,  14, 0.0008, 0.0129, 0.1382;
    5,  6,  0.0002, 0.0026, 0.0434;
    5,  8,  0.0008, 0.0112, 0.1476;
    6,  7,  0.0006, 0.0092, 0.113;
    6,  11, 0.0007, 0.0082, 0.1389;
    7,  8,  0.0004, 0.0046, 0.078;
    8,  9,  0.0023, 0.0363, 0.3804;
    9,  39, 0.001,  0.025,  1.2;
    10, 11, 0.0004, 0.0043, 0.0729;
    10, 13, 0.0004, 0.0043, 0.0729;
    13, 14, 0.0009, 0.0101, 0.1723;
    14, 15, 0.0018, 0.0217, 0.366;
    15, 16, 0.0009, 0.0094, 0.171;
    16, 17, 0.0007, 0.0089, 0.1342;
    16, 19, 0.0016, 0.0195, 0.304;
    16, 21, 0.0008, 0.0135, 0.2548;
    16, 24, 0.0003, 0.0059, 0.068;
    17, 18, 0.0007, 0.0082, 0.1319;
    17, 27, 0.0013, 0.0173, 0.3216;
    21, 22, 0.0008, 0.014,  0.2565;
    22, 23, 0.0006, 0.0096, 0.1846;
    23, 24, 0.0022, 0.035,  0.361;
    25, 26, 0.0032, 0.0323, 0.513;
    26, 27, 0.0014, 0.0147, 0.2396;
    26, 28, 0.0043, 0.0474, 0.7802;
    26, 29, 0.0057, 0.0625, 1.029;
    28, 29, 0.0014, 0.0151, 0.249;
    2,  30, 0,      0.0181, 0;
    6,  31, 0,      0.025,  0;
    10, 32, 0,      0.02,   0;
    19, 33, 0,      0.0103, 0;
    20, 34, 0,      0.0054, 0;
    22, 35, 0,      0.0143, 0;
    23, 36, 0,      0.0272, 0;
    25, 37, 0,      0.0232, 0;
    29, 38, 0,      0.0156, 0;
    12, 11, 0.0016, 0.0435, 0;
    12, 13, 0.0016, 0.0435, 0;
    19, 20, 0.0007, 0.0138, 0;
];

% IEEE 39 specific coordinates
sys5.coords = [
    1, 7; 2, 8; 3, 7; 4, 6; 5, 5; 6, 4; 7, 3; 8, 2; 9, 1;
    5, 3; 5, 4; 6, 4.5; 5, 5; 4, 5; 3, 5; 2, 4; 2, 5; 2, 6;
    1, 3; 0, 3; 1, 2; 0, 1; -1, 1; 1, 4; 3, 9; 4, 9; 3, 8;
    5, 10; 6, 10;
    2, 9; 6, 3; 6, 2; 0, 4; -1, 3; -1, 0; -2, 1; 4, 10; 7, 11; 0, 0;
];

sys5 = computeBusInertia(sys5);
allResults.sys5 = sys5;

%% ========================================================================
% SYSTEM 6: IEEE 57-Bus System
% ========================================================================
fprintf('Processing: IEEE 57-Bus System...\n');

sys6.name = 'IEEE 57-Bus System';
sys6.n_bus = 57;
sys6.genIdx = [1; 2; 3; 6; 8; 9; 12];
sys6.loadIdx = setdiff(1:57, sys6.genIdx)';
sys6.H_G = [100; 40; 35; 30; 25; 20; 15];

% Simplified line data
sys6.lineParams = [];
for i = 1:56
    sys6.lineParams = [sys6.lineParams; i, i+1, 0.01, 0.05, 0.02];
end
% Add some cross connections
sys6.lineParams = [sys6.lineParams;
    1, 15, 0.02, 0.08, 0.03;
    1, 16, 0.03, 0.1, 0.02;
    3, 15, 0.02, 0.07, 0.02;
    6, 7, 0.01, 0.04, 0.01;
    9, 55, 0.03, 0.1, 0.02;
    12, 13, 0.01, 0.03, 0.01;
];

theta = linspace(0, 2*pi, 58); theta = theta(1:57);
sys6.coords = [4*cos(theta)', 4*sin(theta)'];

sys6 = computeBusInertia(sys6);
allResults.sys6 = sys6;

%% ========================================================================
% SYSTEM 7: IEEE 68-Bus NETS-NYPS System
% ========================================================================
fprintf('Processing: IEEE 68-Bus System...\n');

sys7.name = 'IEEE 68-Bus (NETS-NYPS)';
sys7.n_bus = 68;
sys7.genIdx = (53:68)';
sys7.loadIdx = (1:52)';
sys7.H_G = [42; 30.2; 35.8; 28.6; 26; 34.8; 26.4; 24.3; 34.5;
            500; 500; 500; 500; 300; 300; 300];

% Simplified connections
sys7.lineParams = [];
for i = 1:51
    sys7.lineParams = [sys7.lineParams; i, i+1, 0.01, 0.05, 0.02];
end
% Generator connections
for i = 53:68
    sys7.lineParams = [sys7.lineParams; i, mod(i-53, 52)+1, 0, 0.02, 0];
end
% Area ties
sys7.lineParams = [sys7.lineParams;
    9, 30, 0.005, 0.05, 0.5;
    27, 37, 0.005, 0.05, 0.5;
    17, 45, 0.005, 0.05, 0.5;
];

% Two-area layout
sys7.coords = zeros(68, 2);
% NETS buses (1-29)
for i = 1:29
    sys7.coords(i, :) = [mod(i-1, 6), floor((i-1)/6)];
end
% NYPS buses (30-52)
for i = 30:52
    sys7.coords(i, :) = [mod(i-30, 6) + 8, floor((i-30)/6)];
end
% Generators
for i = 53:68
    sys7.coords(i, :) = [mod(i-53, 4)*4, 6 + floor((i-53)/4)];
end

sys7 = computeBusInertia(sys7);
allResults.sys7 = sys7;

%% ========================================================================
% SYSTEM 8: IEEE 118-Bus System
% ========================================================================
fprintf('Processing: IEEE 118-Bus System...\n');

sys8.name = 'IEEE 118-Bus System';
sys8.n_bus = 118;
sys8.genIdx = [1, 4, 6, 8, 10, 12, 15, 18, 19, 24, 25, 26, 27, 31, 32, 34, 36, ...
               40, 42, 46, 49, 54, 55, 56, 59, 61, 62, 65, 66, 69, 70, 72, 73, ...
               74, 76, 77, 80, 85, 87, 89, 90, 91, 92, 99, 100, 103, 104, 105, ...
               107, 110, 111, 112, 113, 116]';
sys8.loadIdx = setdiff(1:118, sys8.genIdx)';
sys8.H_G = 10 + 40*rand(length(sys8.genIdx), 1);
sys8.H_G(1) = 200;  % Large slack

% Ring + radial connections
sys8.lineParams = [];
for i = 1:117
    sys8.lineParams = [sys8.lineParams; i, i+1, 0.01, 0.08, 0.02];
end
sys8.lineParams = [sys8.lineParams; 118, 1, 0.01, 0.08, 0.02];

% Additional cross connections
for i = 1:10:100
    sys8.lineParams = [sys8.lineParams; i, i+10, 0.02, 0.1, 0.03];
end

% Grid layout
sys8.coords = zeros(118, 2);
for i = 1:118
    sys8.coords(i, :) = [mod(i-1, 12), floor((i-1)/12)];
end

sys8 = computeBusInertia(sys8);
allResults.sys8 = sys8;

%% ========================================================================
% PLOT ALL SYSTEMS
% ========================================================================
fprintf('\nGenerating plots...\n');

systems = {sys1, sys2, sys3, sys4, sys5, sys6, sys7, sys8};

% Figure 1: Overview of all systems (bar charts)
figure('Name', 'All Systems Overview', 'Position', [50, 50, 1600, 900]);
for i = 1:8
    subplot(2, 4, i);
    sys = systems{i};

    % Create color array based on inertia
    colors = getInertiaColormap(sys.H_B);

    b = bar(1:length(sys.loadIdx), sys.H_B);
    b.FaceColor = 'flat';
    b.CData = colors;

    xlabel('Load Bus Index');
    ylabel('Inertia (sec)');
    title(sys.name, 'FontSize', 10);
    grid on;

    % Mark min/max
    [~, maxIdx] = max(sys.H_B);
    [~, minIdx] = min(sys.H_B);
    hold on;
    plot(maxIdx, sys.H_B(maxIdx), 'g^', 'MarkerSize', 10, 'MarkerFaceColor', 'g');
    plot(minIdx, sys.H_B(minIdx), 'rv', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
end
sgtitle('Bus Inertia Distribution - All Test Systems', 'FontSize', 14, 'FontWeight', 'bold');

% Figure 2-5: System diagrams with colored buses
for figNum = 1:4
    figure('Name', sprintf('System Diagrams %d', figNum), 'Position', [100+figNum*50, 100+figNum*50, 1400, 700]);

    for subIdx = 1:2
        sysIdx = (figNum-1)*2 + subIdx;
        if sysIdx <= 8
            subplot(1, 2, subIdx);
            sys = systems{sysIdx};
            plotColoredSystemDiagram(sys);
        end
    end
end

% Figure 6: Summary comparison
figure('Name', 'Summary Comparison', 'Position', [200, 200, 1200, 600]);

subplot(1, 2, 1);
% Plot min/max inertia for each system
sysNames = {'4M-2A', 'WSCC9', 'IEEE14', 'IEEE30', 'IEEE39', 'IEEE57', 'IEEE68', 'IEEE118'};
minH = zeros(8, 1);
maxH = zeros(8, 1);
for i = 1:8
    minH(i) = min(systems{i}.H_B);
    maxH(i) = max(systems{i}.H_B);
end

bar(1:8, [minH, maxH]);
set(gca, 'XTickLabel', sysNames);
xlabel('System');
ylabel('Inertia (sec)');
legend('Min (Weak Bus)', 'Max (Strong Bus)', 'Location', 'northwest');
title('Inertia Range by System');
grid on;

subplot(1, 2, 2);
% Inertia ratio (max/min)
ratios = maxH ./ minH;
bar(1:8, ratios, 'FaceColor', [0.5, 0.7, 0.9]);
set(gca, 'XTickLabel', sysNames);
xlabel('System');
ylabel('Max/Min Ratio');
title('Inertia Distribution Spread');
grid on;

for i = 1:8
    text(i, ratios(i)+0.05, sprintf('%.2f', ratios(i)), 'HorizontalAlignment', 'center');
end

sgtitle('Bus Inertia Analysis Summary', 'FontSize', 14, 'FontWeight', 'bold');

%% Print Summary Table
fprintf('\n');
fprintf('================================================================\n');
fprintf('SUMMARY TABLE - ALL SYSTEMS\n');
fprintf('================================================================\n');
fprintf('%-20s | %-8s | %-8s | %-10s | %-10s | %-10s | %-8s\n', ...
    'System', '#Gen', '#Load', 'Min H', 'Max H', 'Mean H', 'Ratio');
fprintf('%s\n', repmat('-', 1, 85));

for i = 1:8
    sys = systems{i};
    fprintf('%-20s | %-8d | %-8d | %-10.2f | %-10.2f | %-10.2f | %-8.2f\n', ...
        sys.name, length(sys.genIdx), length(sys.loadIdx), ...
        min(sys.H_B), max(sys.H_B), mean(sys.H_B), max(sys.H_B)/min(sys.H_B));
end

fprintf('\n');
fprintf('Weak Bus (Lowest Inertia) Identification:\n');
fprintf('%s\n', repmat('-', 1, 50));
for i = 1:8
    sys = systems{i};
    [minVal, minIdx] = min(sys.H_B);
    fprintf('%-20s: Bus %d (H = %.2f sec)\n', sys.name, sys.loadIdx(minIdx), minVal);
end

fprintf('\n');
fprintf('Strong Bus (Highest Inertia) Identification:\n');
fprintf('%s\n', repmat('-', 1, 50));
for i = 1:8
    sys = systems{i};
    [maxVal, maxIdx] = max(sys.H_B);
    fprintf('%-20s: Bus %d (H = %.2f sec)\n', sys.name, sys.loadIdx(maxIdx), maxVal);
end

fprintf('\n================================================================\n');
fprintf('All plots generated successfully!\n');
fprintf('================================================================\n');

%% ========================================================================
% HELPER FUNCTIONS
% ========================================================================

function sys = computeBusInertia(sys)
    % Build Ybus
    Ybus = zeros(sys.n_bus, sys.n_bus);
    for k = 1:size(sys.lineParams, 1)
        i = sys.lineParams(k, 1);
        j = sys.lineParams(k, 2);
        R = sys.lineParams(k, 3);
        X = sys.lineParams(k, 4);
        B = sys.lineParams(k, 5);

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

    V = ones(sys.n_bus, 1) * 1.02;

    [sys.H_B, sys.W_c, sys.Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(...
        Ybus, V, sys.H_G, sys.genIdx, sys.loadIdx);
end

function colors = getInertiaColormap(H)
    n = length(H);
    colors = zeros(n, 3);

    H_min = min(H);
    H_max = max(H);

    % Create custom colormap: red -> yellow -> green
    cmap = [
        linspace(0.9, 1, 128)', linspace(0.2, 1, 128)', linspace(0.2, 0.2, 128)';  % red to yellow
        linspace(1, 0.2, 128)', linspace(1, 0.8, 128)', linspace(0.2, 0.2, 128)'   % yellow to green
    ];

    for i = 1:n
        H_norm = (H(i) - H_min) / (H_max - H_min + eps);
        colorIdx = max(1, min(256, round(H_norm * 255) + 1));
        colors(i, :) = cmap(colorIdx, :);
    end
end

function plotColoredSystemDiagram(sys)
    hold on;

    % Draw lines
    for k = 1:size(sys.lineParams, 1)
        i = sys.lineParams(k, 1);
        j = sys.lineParams(k, 2);
        if i <= size(sys.coords, 1) && j <= size(sys.coords, 1)
            plot([sys.coords(i,1), sys.coords(j,1)], ...
                 [sys.coords(i,2), sys.coords(j,2)], ...
                 'Color', [0.7, 0.7, 0.7], 'LineWidth', 0.5);
        end
    end

    % Colormap
    H_min = min(sys.H_B);
    H_max = max(sys.H_B);

    % Custom colormap: red -> yellow -> green
    cmap = [
        linspace(0.9, 1, 128)', linspace(0.2, 1, 128)', linspace(0.2, 0.2, 128)';
        linspace(1, 0.2, 128)', linspace(1, 0.8, 128)', linspace(0.2, 0.2, 128)'
    ];

    % Draw load buses with colors
    for k = 1:length(sys.loadIdx)
        i = sys.loadIdx(k);
        if i <= size(sys.coords, 1)
            H_norm = (sys.H_B(k) - H_min) / (H_max - H_min + eps);
            colorIdx = max(1, min(256, round(H_norm * 255) + 1));
            busColor = cmap(colorIdx, :);

            plot(sys.coords(i,1), sys.coords(i,2), 'o', 'MarkerSize', 12, ...
                'MarkerFaceColor', busColor, 'MarkerEdgeColor', 'k', 'LineWidth', 0.5);

            % Add bus number for small systems
            if sys.n_bus <= 39
                text(sys.coords(i,1), sys.coords(i,2), sprintf('%d', i), ...
                    'HorizontalAlignment', 'center', 'FontSize', 7, 'FontWeight', 'bold');
            end
        end
    end

    % Draw generators
    for k = 1:length(sys.genIdx)
        i = sys.genIdx(k);
        if i <= size(sys.coords, 1)
            plot(sys.coords(i,1), sys.coords(i,2), 's', 'MarkerSize', 10, ...
                'MarkerFaceColor', [0.5, 0.5, 0.5], 'MarkerEdgeColor', 'k', 'LineWidth', 1);
        end
    end

    % Mark min/max buses
    [~, maxIdx] = max(sys.H_B);
    [~, minIdx] = min(sys.H_B);

    maxBus = sys.loadIdx(maxIdx);
    minBus = sys.loadIdx(minIdx);

    if maxBus <= size(sys.coords, 1)
        plot(sys.coords(maxBus,1), sys.coords(maxBus,2), 'go', 'MarkerSize', 20, 'LineWidth', 3);
        text(sys.coords(maxBus,1)+0.5, sys.coords(maxBus,2), sprintf('Max:%d', maxBus), 'Color', 'g', 'FontWeight', 'bold');
    end

    if minBus <= size(sys.coords, 1)
        plot(sys.coords(minBus,1), sys.coords(minBus,2), 'ro', 'MarkerSize', 20, 'LineWidth', 3);
        text(sys.coords(minBus,1)+0.5, sys.coords(minBus,2), sprintf('Min:%d', minBus), 'Color', 'r', 'FontWeight', 'bold');
    end

    axis equal;
    axis off;
    title(sprintf('%s\nMax: Bus %d (%.1f), Min: Bus %d (%.1f)', ...
        sys.name, maxBus, max(sys.H_B), minBus, min(sys.H_B)), 'FontSize', 11);

    % Add colorbar
    colormap(gca, cmap);
    c = colorbar;
    c.Label.String = 'Bus Inertia (sec)';
    caxis([H_min, H_max]);
end
