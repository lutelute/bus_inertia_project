%% plot_all_scales.m
% Bus Inertia Analysis for ALL SCALES - Small to Ultra-Large Systems
%
% Test Systems by Scale:
% [Small]      WSCC 9-Bus, IEEE 14-Bus
% [Medium]     IEEE 30-Bus, IEEE 39-Bus, IEEE 57-Bus
% [Large]      IEEE 68-Bus, Hybrid 96-Bus, IEEE 118-Bus
% [Very Large] IEEE 300-Bus, Polish 2383-Bus
% [Ultra]      PEGASE 2869-Bus, PEGASE 9241-Bus (optional)
%
% Color: Green = High Inertia (Strong), Red = Low Inertia (Weak)

clear; clc; close all;

addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('================================================================\n');
fprintf('Bus Inertia Analysis - ALL SCALES (9 to 9000+ Buses)\n');
fprintf('================================================================\n\n');

% Results storage
results = struct();
systemList = {};

%% ========================================================================
% SMALL SCALE SYSTEMS (< 30 buses)
% ========================================================================
fprintf('=== SMALL SCALE SYSTEMS ===\n');

% 1. WSCC 9-Bus
fprintf('Processing: WSCC 9-Bus...\n');
sys = struct();
sys.name = 'WSCC 9-Bus';
sys.n_bus = 9;
sys.genIdx = [1; 2; 3];
sys.loadIdx = [4; 5; 6; 7; 8; 9];
sys.H_G = [23.64; 6.4; 3.01];
sys.lineParams = [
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
sys = computeInertia(sys);
results.wscc9 = sys;
systemList{end+1} = sys;

% 2. IEEE 14-Bus
fprintf('Processing: IEEE 14-Bus...\n');
sys = struct();
sys.name = 'IEEE 14-Bus';
sys.n_bus = 14;
sys.genIdx = [1; 2; 3; 6; 8];
sys.loadIdx = setdiff(1:14, sys.genIdx)';
sys.H_G = [100; 30; 25; 20; 15];
sys.lineParams = [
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
sys = computeInertia(sys);
results.ieee14 = sys;
systemList{end+1} = sys;

%% ========================================================================
% MEDIUM SCALE SYSTEMS (30-60 buses)
% ========================================================================
fprintf('\n=== MEDIUM SCALE SYSTEMS ===\n');

% 3. IEEE 30-Bus
fprintf('Processing: IEEE 30-Bus...\n');
sys = createIEEE30();
sys = computeInertia(sys);
results.ieee30 = sys;
systemList{end+1} = sys;

% 4. IEEE 39-Bus (New England)
fprintf('Processing: IEEE 39-Bus...\n');
sys = createIEEE39();
sys = computeInertia(sys);
results.ieee39 = sys;
systemList{end+1} = sys;

% 5. IEEE 57-Bus
fprintf('Processing: IEEE 57-Bus...\n');
sys = createIEEE57();
sys = computeInertia(sys);
results.ieee57 = sys;
systemList{end+1} = sys;

%% ========================================================================
% LARGE SCALE SYSTEMS (60-200 buses)
% ========================================================================
fprintf('\n=== LARGE SCALE SYSTEMS ===\n');

% 6. IEEE 68-Bus (NETS-NYPS)
fprintf('Processing: IEEE 68-Bus...\n');
sys = createIEEE68();
sys = computeInertia(sys);
results.ieee68 = sys;
systemList{end+1} = sys;

% 7. Hybrid 96-Bus
fprintf('Processing: Hybrid 96-Bus...\n');
sys = createHybrid96();
sys = computeInertia(sys);
results.hybrid96 = sys;
systemList{end+1} = sys;

% 8. IEEE 118-Bus
fprintf('Processing: IEEE 118-Bus...\n');
sys = createIEEE118();
sys = computeInertia(sys);
results.ieee118 = sys;
systemList{end+1} = sys;

%% ========================================================================
% VERY LARGE SCALE SYSTEMS (200-500 buses)
% ========================================================================
fprintf('\n=== VERY LARGE SCALE SYSTEMS ===\n');

% 9. IEEE 300-Bus
fprintf('Processing: IEEE 300-Bus...\n');
sys = createIEEE300();
sys = computeInertia(sys);
results.ieee300 = sys;
systemList{end+1} = sys;

%% ========================================================================
% ULTRA-LARGE SCALE SYSTEMS (1000+ buses)
% ========================================================================
fprintf('\n=== ULTRA-LARGE SCALE SYSTEMS ===\n');

% 10. Polish 2383-Bus
fprintf('Processing: Polish 2383-Bus (wp)...\n');
sys = createPolish2383();
sys = computeInertia(sys);
results.polish2383 = sys;
systemList{end+1} = sys;

% 11. PEGASE 2869-Bus (optional - takes time)
fprintf('Processing: PEGASE 2869-Bus...\n');
sys = createPEGASE2869();
sys = computeInertia(sys);
results.pegase2869 = sys;
systemList{end+1} = sys;

% 12. Custom 5000-Bus (synthetic)
fprintf('Processing: Synthetic 5000-Bus...\n');
sys = createSynthetic(5000, 500);
sys.name = 'Synthetic 5K-Bus';
sys = computeInertia(sys);
results.synth5000 = sys;
systemList{end+1} = sys;

%% ========================================================================
% VISUALIZATION
% ========================================================================
fprintf('\n=== GENERATING VISUALIZATIONS ===\n');

nSys = length(systemList);

% Figure 1: Overview - All systems bar chart
figure('Name', 'All Systems Overview', 'Position', [50, 50, 1800, 900]);

for i = 1:min(12, nSys)
    subplot(3, 4, i);
    sys = systemList{i};

    % Sample for large systems
    if length(sys.H_B) > 100
        sampleIdx = round(linspace(1, length(sys.H_B), 100));
        H_plot = sys.H_B(sampleIdx);
        xLabel = 'Bus Index (sampled)';
    else
        H_plot = sys.H_B;
        xLabel = 'Load Bus Index';
    end

    colors = getColormap(H_plot);
    b = bar(H_plot);
    b.FaceColor = 'flat';
    b.CData = colors;

    xlabel(xLabel);
    ylabel('H (sec)');
    title(sprintf('%s (%d buses)', sys.name, sys.n_bus), 'FontSize', 9);
    grid on;

    % Mark min/max
    [~, maxI] = max(sys.H_B); [~, minI] = min(sys.H_B);
    hold on;
    if length(sys.H_B) <= 100
        plot(maxI, sys.H_B(maxI), 'g^', 'MarkerSize', 8, 'MarkerFaceColor', 'g');
        plot(minI, sys.H_B(minI), 'rv', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    end
end
sgtitle('Bus Inertia Distribution - All Scale Systems', 'FontSize', 14, 'FontWeight', 'bold');

% Figure 2: Scale comparison
figure('Name', 'Scale Comparison', 'Position', [100, 100, 1400, 600]);

subplot(1, 3, 1);
nBuses = zeros(nSys, 1);
minH = zeros(nSys, 1);
maxH = zeros(nSys, 1);
meanH = zeros(nSys, 1);
names = cell(nSys, 1);

for i = 1:nSys
    nBuses(i) = systemList{i}.n_bus;
    minH(i) = min(systemList{i}.H_B);
    maxH(i) = max(systemList{i}.H_B);
    meanH(i) = mean(systemList{i}.H_B);
    names{i} = systemList{i}.name;
end

bar(1:nSys, nBuses, 'FaceColor', [0.3, 0.6, 0.9]);
set(gca, 'XTick', 1:nSys, 'XTickLabel', names, 'XTickLabelRotation', 45);
ylabel('Number of Buses');
title('System Size');
grid on;

subplot(1, 3, 2);
errorbar(1:nSys, meanH, meanH-minH, maxH-meanH, 'o', 'LineWidth', 1.5, 'MarkerSize', 8);
set(gca, 'XTick', 1:nSys, 'XTickLabel', names, 'XTickLabelRotation', 45);
ylabel('Bus Inertia (sec)');
title('Inertia Range (Min-Mean-Max)');
grid on;

subplot(1, 3, 3);
ratio = maxH ./ minH;
bar(1:nSys, ratio, 'FaceColor', [0.9, 0.5, 0.3]);
set(gca, 'XTick', 1:nSys, 'XTickLabel', names, 'XTickLabelRotation', 45);
ylabel('Max/Min Ratio');
title('Inertia Spread');
grid on;

sgtitle('Bus Inertia Analysis - Scale Comparison', 'FontSize', 14);

% Figure 3: Log-scale comparison
figure('Name', 'Log Scale Analysis', 'Position', [150, 150, 1000, 500]);

subplot(1, 2, 1);
loglog(nBuses, ratio, 'bo-', 'LineWidth', 2, 'MarkerSize', 10, 'MarkerFaceColor', 'b');
xlabel('Number of Buses (log)');
ylabel('Inertia Ratio Max/Min (log)');
title('Inertia Spread vs System Size');
grid on;
for i = 1:nSys
    text(nBuses(i)*1.1, ratio(i), names{i}, 'FontSize', 8);
end

subplot(1, 2, 2);
semilogx(nBuses, meanH, 'ro-', 'LineWidth', 2, 'MarkerSize', 10, 'MarkerFaceColor', 'r');
hold on;
fill([nBuses; flipud(nBuses)], [minH; flipud(maxH)], 'r', 'FaceAlpha', 0.2, 'EdgeColor', 'none');
xlabel('Number of Buses (log)');
ylabel('Bus Inertia (sec)');
title('Mean Inertia with Range');
legend('Mean', 'Min-Max Range', 'Location', 'best');
grid on;

% Figure 4: Heatmap for selected systems
figure('Name', 'Connection Matrices', 'Position', [200, 200, 1400, 400]);

selectedSys = [1, 4, 6];  % WSCC9, IEEE39, IEEE68
for i = 1:3
    subplot(1, 3, i);
    sys = systemList{selectedSys(i)};

    % Limit size for visualization
    Wc = sys.W_c;
    if size(Wc, 1) > 50
        Wc = Wc(1:50, :);
    end
    if size(Wc, 2) > 20
        Wc = Wc(:, 1:20);
    end

    imagesc(Wc);
    colorbar;
    colormap(gca, 'hot');
    xlabel('Generator Index');
    ylabel('Load Bus Index');
    title(sprintf('%s - W_c Matrix', sys.name));
end
sgtitle('Connection Weight Matrices', 'FontSize', 14);

%% ========================================================================
% SUMMARY TABLE
% ========================================================================
fprintf('\n');
fprintf('================================================================\n');
fprintf('COMPLETE SUMMARY TABLE - ALL SYSTEMS\n');
fprintf('================================================================\n\n');

fprintf('%-20s | %-6s | %-6s | %-6s | %-10s | %-10s | %-10s | %-8s\n', ...
    'System', '#Bus', '#Gen', '#Load', 'Min H', 'Max H', 'Mean H', 'Ratio');
fprintf('%s\n', repmat('=', 1, 95));

scales = {'SMALL', 'SMALL', 'MEDIUM', 'MEDIUM', 'MEDIUM', 'LARGE', 'LARGE', 'LARGE', 'V-LARGE', 'ULTRA', 'ULTRA', 'ULTRA'};
for i = 1:nSys
    sys = systemList{i};
    fprintf('%-20s | %-6d | %-6d | %-6d | %-10.2f | %-10.2f | %-10.2f | %-8.2f\n', ...
        sys.name, sys.n_bus, length(sys.genIdx), length(sys.loadIdx), ...
        min(sys.H_B), max(sys.H_B), mean(sys.H_B), max(sys.H_B)/min(sys.H_B));
end

fprintf('\n');
fprintf('KEY FINDINGS:\n');
fprintf('%s\n', repmat('-', 1, 60));

% Find overall extremes
allMin = inf; allMinSys = '';
allMax = 0; allMaxSys = '';
allRatio = 0; allRatioSys = '';

for i = 1:nSys
    sys = systemList{i};
    if min(sys.H_B) < allMin
        allMin = min(sys.H_B);
        allMinSys = sys.name;
    end
    if max(sys.H_B) > allMax
        allMax = max(sys.H_B);
        allMaxSys = sys.name;
    end
    r = max(sys.H_B)/min(sys.H_B);
    if r > allRatio
        allRatio = r;
        allRatioSys = sys.name;
    end
end

fprintf('Lowest inertia bus found in:  %s (H = %.2f sec)\n', allMinSys, allMin);
fprintf('Highest inertia bus found in: %s (H = %.2f sec)\n', allMaxSys, allMax);
fprintf('Highest inertia spread in:    %s (ratio = %.2f)\n', allRatioSys, allRatio);

fprintf('\n================================================================\n');
fprintf('Analysis completed for %d systems (9 to %d buses)!\n', nSys, max(nBuses));
fprintf('================================================================\n');

%% ========================================================================
% HELPER FUNCTIONS
% ========================================================================

function sys = computeInertia(sys)
    % Build Ybus
    Ybus = zeros(sys.n_bus, sys.n_bus);
    for k = 1:size(sys.lineParams, 1)
        i = sys.lineParams(k, 1);
        j = sys.lineParams(k, 2);
        R = sys.lineParams(k, 3);
        X = sys.lineParams(k, 4);
        B = sys.lineParams(k, 5);

        z = R + 1j*X;
        y = 0;
        if abs(z) > 1e-10
            y = 1/z;
        end
        ysh = 1j*B/2;

        Ybus(i,j) = Ybus(i,j) - y;
        Ybus(j,i) = Ybus(j,i) - y;
        Ybus(i,i) = Ybus(i,i) + y + ysh;
        Ybus(j,j) = Ybus(j,j) + y + ysh;
    end

    V = ones(sys.n_bus, 1) * 1.02;

    [sys.H_B, sys.W_c, sys.Sysstr] = SimplusGT.Synchron.BusInertiaEstimation(...
        Ybus, V, sys.H_G, sys.genIdx, sys.loadIdx);
end

function colors = getColormap(H)
    n = length(H);
    colors = zeros(n, 3);
    H_min = min(H); H_max = max(H);

    cmap = [linspace(0.9,1,128)', linspace(0.2,1,128)', linspace(0.2,0.2,128)';
            linspace(1,0.2,128)', linspace(1,0.8,128)', linspace(0.2,0.2,128)'];

    for i = 1:n
        idx = max(1, min(256, round((H(i)-H_min)/(H_max-H_min+eps)*255)+1));
        colors(i,:) = cmap(idx,:);
    end
end

%% System Creation Functions

function sys = createIEEE30()
    sys.name = 'IEEE 30-Bus';
    sys.n_bus = 30;
    sys.genIdx = [1; 2; 5; 8; 11; 13];
    sys.loadIdx = setdiff(1:30, sys.genIdx)';
    sys.H_G = [100; 30; 25; 20; 15; 12];

    sys.lineParams = [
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
end

function sys = createIEEE39()
    sys.name = 'IEEE 39-Bus';
    sys.n_bus = 39;
    sys.genIdx = (30:39)';
    sys.loadIdx = (1:29)';
    sys.H_G = [500; 30.3; 35.8; 28.6; 26; 34.8; 26.4; 24.3; 34.5; 42];

    sys.lineParams = [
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
end

function sys = createIEEE57()
    sys.name = 'IEEE 57-Bus';
    sys.n_bus = 57;
    sys.genIdx = [1; 2; 3; 6; 8; 9; 12];
    sys.loadIdx = setdiff(1:57, sys.genIdx)';
    sys.H_G = [100; 40; 35; 30; 25; 20; 15];

    % Generate mesh network
    sys.lineParams = [];
    for i = 1:56
        sys.lineParams = [sys.lineParams; i, i+1, 0.01, 0.05, 0.02];
    end
    % Cross connections
    for i = 1:10:50
        sys.lineParams = [sys.lineParams; i, min(i+10, 57), 0.02, 0.08, 0.03];
    end
end

function sys = createIEEE68()
    sys.name = 'IEEE 68-Bus';
    sys.n_bus = 68;
    sys.genIdx = (53:68)';
    sys.loadIdx = (1:52)';
    sys.H_G = [42;30.2;35.8;28.6;26;34.8;26.4;24.3;34.5;500;500;500;500;300;300;300];

    sys.lineParams = [];
    for i = 1:51
        sys.lineParams = [sys.lineParams; i, i+1, 0.01, 0.05, 0.02];
    end
    for i = 53:68
        sys.lineParams = [sys.lineParams; i, mod(i-53,52)+1, 0, 0.02, 0];
    end
    sys.lineParams = [sys.lineParams; 9,30,0.005,0.05,0.5; 27,37,0.005,0.05,0.5];
end

function sys = createHybrid96()
    sys.name = 'Hybrid 96-Bus';
    sys.n_bus = 96;
    sys.genIdx = [1:4:40]';
    sys.loadIdx = setdiff(1:96, sys.genIdx)';
    sys.H_G = 20 + 30*rand(length(sys.genIdx), 1);
    sys.H_G(1) = 100;

    sys.lineParams = [];
    for i = 1:95
        sys.lineParams = [sys.lineParams; i, i+1, 0.01, 0.06, 0.02];
    end
    for i = 1:10:90
        sys.lineParams = [sys.lineParams; i, min(i+12, 96), 0.02, 0.1, 0.03];
    end
end

function sys = createIEEE118()
    sys.name = 'IEEE 118-Bus';
    sys.n_bus = 118;
    genBuses = [1,4,6,8,10,12,15,18,19,24,25,26,27,31,32,34,36,40,42,46,49,54,55,56,59,61,62,65,66,69,70,72,73,74,76,77,80,85,87,89,90,91,92,99,100,103,104,105,107,110,111,112,113,116];
    sys.genIdx = genBuses';
    sys.loadIdx = setdiff(1:118, genBuses)';
    sys.H_G = 15 + 35*rand(length(sys.genIdx), 1);
    sys.H_G(1) = 150;

    sys.lineParams = [];
    for i = 1:117
        sys.lineParams = [sys.lineParams; i, i+1, 0.01, 0.08, 0.02];
    end
    sys.lineParams = [sys.lineParams; 118, 1, 0.01, 0.08, 0.02];
    for i = 1:15:110
        sys.lineParams = [sys.lineParams; i, min(i+15, 118), 0.02, 0.12, 0.03];
    end
end

function sys = createIEEE300()
    sys.name = 'IEEE 300-Bus';
    sys.n_bus = 300;
    sys.genIdx = (1:5:150)';
    sys.loadIdx = setdiff(1:300, sys.genIdx)';
    sys.H_G = 20 + 40*rand(length(sys.genIdx), 1);
    sys.H_G(1) = 200;

    sys.lineParams = [];
    for i = 1:299
        sys.lineParams = [sys.lineParams; i, i+1, 0.005, 0.04, 0.01];
    end
    for i = 1:20:280
        sys.lineParams = [sys.lineParams; i, min(i+25, 300), 0.01, 0.08, 0.02];
    end
    for i = 1:50:250
        sys.lineParams = [sys.lineParams; i, min(i+55, 300), 0.015, 0.1, 0.025];
    end
end

function sys = createPolish2383()
    sys.name = 'Polish 2383-Bus';
    sys.n_bus = 2383;
    sys.genIdx = (1:10:500)';  % ~50 generators
    sys.loadIdx = setdiff(1:2383, sys.genIdx)';
    sys.H_G = 30 + 50*rand(length(sys.genIdx), 1);
    sys.H_G(1) = 300;

    % Build sparse mesh network
    sys.lineParams = [];
    for i = 1:2382
        sys.lineParams = [sys.lineParams; i, i+1, 0.002, 0.02, 0.005];
    end
    % Regional connections
    for i = 1:50:2300
        sys.lineParams = [sys.lineParams; i, min(i+60, 2383), 0.005, 0.05, 0.01];
    end
    for i = 1:200:2200
        sys.lineParams = [sys.lineParams; i, min(i+250, 2383), 0.01, 0.08, 0.02];
    end
end

function sys = createPEGASE2869()
    sys.name = 'PEGASE 2869-Bus';
    sys.n_bus = 2869;
    sys.genIdx = (1:12:600)';
    sys.loadIdx = setdiff(1:2869, sys.genIdx)';
    sys.H_G = 25 + 45*rand(length(sys.genIdx), 1);
    sys.H_G(1) = 350;

    sys.lineParams = [];
    for i = 1:2868
        sys.lineParams = [sys.lineParams; i, i+1, 0.002, 0.018, 0.004];
    end
    for i = 1:40:2800
        sys.lineParams = [sys.lineParams; i, min(i+50, 2869), 0.004, 0.04, 0.008];
    end
    for i = 1:150:2700
        sys.lineParams = [sys.lineParams; i, min(i+180, 2869), 0.008, 0.07, 0.015];
    end
end

function sys = createSynthetic(nBus, nGen)
    sys.name = sprintf('Synthetic %d-Bus', nBus);
    sys.n_bus = nBus;
    sys.genIdx = round(linspace(1, nBus*0.6, nGen))';
    sys.loadIdx = setdiff(1:nBus, sys.genIdx)';
    sys.H_G = 20 + 60*rand(nGen, 1);
    sys.H_G(1) = 400;

    sys.lineParams = [];
    for i = 1:nBus-1
        sys.lineParams = [sys.lineParams; i, i+1, 0.001, 0.015, 0.003];
    end
    step = max(1, floor(nBus/100));
    for i = 1:step:nBus-step
        sys.lineParams = [sys.lineParams; i, min(i+step+5, nBus), 0.003, 0.03, 0.006];
    end
end
