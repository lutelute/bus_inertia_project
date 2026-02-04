%% plot_system_with_inertia.m
% Plot system diagrams with bus inertia coloring
%
% Similar to paper figures: Fig.1, Fig.2, Fig.21, Fig.25, Fig.29
%
% Color scheme:
%   Red/Orange: Low inertia (weak buses, far from COI)
%   Yellow: Medium inertia
%   Green: High inertia (strong buses, close to COI)

clear; clc; close all;

addpath(genpath(fullfile(pwd, 'Simplus-Grid-Tool', 'Simplus-Grid-Tool')));

fprintf('Generating System Diagrams with Bus Inertia Coloring...\n\n');

%% ========================================================================
%  FIGURE 1: 4-Machine 2-Area System (like paper Fig.1, Fig.2)
% =========================================================================

figure('Name', '4-Machine 2-Area System', 'Position', [50, 50, 1200, 600]);

% System data
n_bus_4m = 11;
genBusIdx_4m = [1; 2; 3; 4];
loadBusIdx_4m = [5; 6; 7; 8; 9; 10; 11];
H_G_4m = [58.5; 58.5; 55.575; 55.575];

lineData_4m = [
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

Ybus_4m = buildYbus(lineData_4m, n_bus_4m);
V_4m = ones(n_bus_4m, 1);
V_4m(1) = 1.03 * exp(1j * deg2rad(20));
V_4m(2) = 1.01 * exp(1j * deg2rad(10));
V_4m(3) = 1.03 * exp(1j * deg2rad(-6));
V_4m(4) = 1.01 * exp(1j * deg2rad(-16));
V_4m(5:11) = [1.01; 1.00; 0.99; 0.98; 0.99; 1.00; 1.01] .* ...
              exp(1j * deg2rad([15; 8; 2; -2; -8; -10; -12]));

[H_B_4m, W_c_4m, ~] = SimplusGT.Synchron.BusInertiaEstimation(Ybus_4m, V_4m, H_G_4m, genBusIdx_4m, loadBusIdx_4m);

% Bus coordinates (horizontal layout like paper)
busCoords_4m = [
    0, 2;    % Bus 1 (G1)
    0, 0;    % Bus 2 (G2)
    10, 2;   % Bus 3 (G3)
    10, 0;   % Bus 4 (G4)
    1, 2;    % Bus 5
    1, 0;    % Bus 6
    2.5, 1;  % Bus 7
    5, 1;    % Bus 8
    7.5, 1;  % Bus 9
    9, 2;    % Bus 10
    9, 0;    % Bus 11
];

% All inertia values
allH_4m = zeros(11, 1);
allH_4m(genBusIdx_4m) = H_G_4m;
allH_4m(loadBusIdx_4m) = H_B_4m;

% Plot
subplot(1, 2, 1);
plotSystemDiagram(busCoords_4m, lineData_4m(:,1:2), allH_4m, genBusIdx_4m, ...
    '4-Machine 2-Area System - Bus Inertia Map');

% Add generator symbols
hold on;
for i = 1:length(genBusIdx_4m)
    g = genBusIdx_4m(i);
    plot(busCoords_4m(g,1)-0.3, busCoords_4m(g,2), 'ks', 'MarkerSize', 15, 'LineWidth', 2);
    text(busCoords_4m(g,1)-0.6, busCoords_4m(g,2), sprintf('G%d', i), 'FontSize', 10, 'FontWeight', 'bold');
end

% Connection matrix heatmap
subplot(1, 2, 2);
imagesc(W_c_4m);
colorbar;
colormap(gca, 'hot');
xlabel('Generator');
ylabel('Load Bus');
title('Connection Weight Matrix W_c');
set(gca, 'XTick', 1:4, 'XTickLabel', {'G1', 'G2', 'G3', 'G4'});
set(gca, 'YTick', 1:7, 'YTickLabel', {'5', '6', '7', '8', '9', '10', '11'});
set(gca, 'FontSize', 11);

% Add text annotations
for i = 1:size(W_c_4m, 1)
    for j = 1:size(W_c_4m, 2)
        textColor = 'w';
        if W_c_4m(i,j) < 0.3
            textColor = 'k';
        end
        text(j, i, sprintf('%.2f', W_c_4m(i,j)), ...
            'HorizontalAlignment', 'center', 'Color', textColor, 'FontWeight', 'bold', 'FontSize', 9);
    end
end

sgtitle('4-Machine 2-Area System Analysis (Similar to Paper Fig.1-2)', 'FontSize', 14, 'FontWeight', 'bold');

%% ========================================================================
%  FIGURE 2: IEEE 39-Bus System (like paper Fig.21, Fig.25)
% =========================================================================

figure('Name', 'IEEE 39-Bus System', 'Position', [100, 100, 1400, 700]);

% System data (from previous)
n_bus_39 = 39;
genBusIdx_39 = (30:39)';
loadBusIdx_39 = (1:29)';
H_G_39 = [500; 30.3; 35.8; 28.6; 26; 34.8; 26.4; 24.3; 34.5; 42];

lineData_39 = [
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

Ybus_39 = buildYbus(lineData_39, n_bus_39);
V_39 = ones(n_bus_39, 1) * 1.02 * exp(1j * deg2rad(-5));

[H_B_39, ~, ~] = SimplusGT.Synchron.BusInertiaEstimation(Ybus_39, V_39, H_G_39, genBusIdx_39, loadBusIdx_39);

% IEEE 39-bus coordinates (approximate geographic layout)
busCoords_39 = [
    1, 7;    % 1
    2, 8;    % 2
    3, 7;    % 3
    4, 6;    % 4
    5, 5;    % 5
    6, 4;    % 6
    7, 3;    % 7
    8, 2;    % 8
    9, 1;    % 9
    5, 3;    % 10
    5, 4;    % 11
    6, 4.5;  % 12
    5, 5;    % 13
    4, 5;    % 14
    3, 5;    % 15
    2, 4;    % 16
    2, 5;    % 17
    2, 6;    % 18
    1, 3;    % 19
    0, 3;    % 20 (lowest inertia expected)
    1, 2;    % 21
    0, 1;    % 22
    -1, 1;   % 23
    1, 4;    % 24
    3, 9;    % 25
    4, 9;    % 26
    3, 8;    % 27
    5, 10;   % 28
    6, 10;   % 29
    2, 9;    % 30 (G1)
    6, 3;    % 31 (G2)
    6, 2;    % 32 (G3)
    0, 4;    % 33 (G4)
    -1, 3;   % 34 (G5)
    -1, 0;   % 35 (G6)
    -2, 1;   % 36 (G7)
    4, 10;   % 37 (G8)
    7, 11;   % 38 (G9)
    0, 0;    % 39 (G10 - slack)
];

% All inertia
allH_39 = zeros(39, 1);
allH_39(genBusIdx_39) = H_G_39;
allH_39(loadBusIdx_39) = H_B_39;

% Main plot
subplot(1, 2, 1);
plotSystemDiagram39(busCoords_39, lineData_39(:,1:2), allH_39, genBusIdx_39, loadBusIdx_39, H_B_39, ...
    'IEEE 39-Bus System - Bus Inertia Map');

% Bar chart
subplot(1, 2, 2);
[H_B_sorted, sortIdx] = sort(H_B_39, 'descend');

% Color bars by inertia
colors = getInertiaColors(H_B_sorted, min(H_B_39), max(H_B_39));
b = barh(1:29, H_B_sorted);
b.FaceColor = 'flat';
b.CData = colors;

set(gca, 'YTick', 1:29);
set(gca, 'YTickLabel', loadBusIdx_39(sortIdx));
xlabel('Bus Inertia (sec)');
ylabel('Bus Number (Ranked)');
title('Bus Inertia Ranking');
grid on;
set(gca, 'FontSize', 10);

% Highlight key buses
hold on;
% Find Bus 9 and Bus 20 positions
bus9_pos = find(loadBusIdx_39(sortIdx) == 9);
bus20_pos = find(loadBusIdx_39(sortIdx) == 20);
if ~isempty(bus9_pos)
    plot(H_B_sorted(bus9_pos)+2, bus9_pos, 'g>', 'MarkerSize', 10, 'MarkerFaceColor', 'g');
    text(H_B_sorted(bus9_pos)+3, bus9_pos, 'Bus 9 (COI)', 'FontSize', 9);
end
if ~isempty(bus20_pos)
    plot(H_B_sorted(bus20_pos)+2, bus20_pos, 'r>', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
    text(H_B_sorted(bus20_pos)+3, bus20_pos, 'Bus 20 (Weak)', 'FontSize', 9);
end

sgtitle('IEEE 39-Bus System Analysis (Similar to Paper Fig.21)', 'FontSize', 14, 'FontWeight', 'bold');

%% ========================================================================
%  FIGURE 3: Coherency Groups (like paper Fig.20, Fig.21)
% =========================================================================

figure('Name', 'IEEE 39-Bus Coherency', 'Position', [150, 150, 1000, 800]);

% Define coherency groups from paper
group1 = [9, 1, 8, 7];           % High inertia (green)
group2 = [4, 5, 6, 10, 11, 12, 13, 14]; % Medium-high
group3 = [2, 3, 17, 18, 24, 25, 26, 27, 15, 16]; % Medium
group4 = [19, 20, 21, 22, 23, 28, 29]; % Low inertia (red)

% Plot with group colors
plotCoherencyGroups(busCoords_39, lineData_39(:,1:2), genBusIdx_39, ...
    group1, group2, group3, group4, H_B_39, loadBusIdx_39);
title('IEEE 39-Bus Coherency Groups (Similar to Paper Fig.20-21)', 'FontSize', 14);

%% ========================================================================
%  Color Legend Figure
% =========================================================================

figure('Name', 'Color Legend', 'Position', [200, 200, 400, 300]);
cmap = jet(256);
cmap = cmap(end:-1:1, :);  % Reverse: green=high, red=low
colormap(cmap);
c = colorbar('Location', 'southoutside');
c.Label.String = 'Bus Inertia (sec) - Green: High (Strong), Red: Low (Weak)';
c.Label.FontSize = 12;
axis off;
title('Bus Inertia Color Scale', 'FontSize', 14);

fprintf('\n');
fprintf('================================================================\n');
fprintf('System diagrams generated successfully!\n');
fprintf('================================================================\n');
fprintf('\nColor Interpretation:\n');
fprintf('  GREEN: High inertia buses (close to COI, strong)\n');
fprintf('  YELLOW: Medium inertia buses\n');
fprintf('  RED: Low inertia buses (far from COI, weak)\n');

%% ========================================================================
%  Helper Functions
% =========================================================================

function Ybus = buildYbus(lineData, n_bus)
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
end

function plotSystemDiagram(coords, lines, H, genIdx, titleStr)
    hold on;

    % Draw lines first
    for k = 1:size(lines, 1)
        i = lines(k, 1);
        j = lines(k, 2);
        plot([coords(i,1), coords(j,1)], [coords(i,2), coords(j,2)], ...
            'k-', 'LineWidth', 1.5);
    end

    % Normalize inertia for coloring
    H_norm = (H - min(H)) / (max(H) - min(H) + eps);

    % Colormap: red (low) -> yellow -> green (high)
    cmap = jet(256);
    cmap = cmap(end:-1:1, :);  % Reverse

    % Draw buses with colors
    n_bus = size(coords, 1);
    for i = 1:n_bus
        colorIdx = max(1, min(256, round(H_norm(i) * 255) + 1));
        busColor = cmap(colorIdx, :);

        if ismember(i, genIdx)
            % Generator bus - larger circle
            plot(coords(i,1), coords(i,2), 'o', 'MarkerSize', 25, ...
                'MarkerFaceColor', busColor, 'MarkerEdgeColor', 'k', 'LineWidth', 2);
        else
            % Load bus
            plot(coords(i,1), coords(i,2), 'o', 'MarkerSize', 20, ...
                'MarkerFaceColor', busColor, 'MarkerEdgeColor', 'k', 'LineWidth', 1.5);
        end

        % Bus number and inertia
        text(coords(i,1), coords(i,2), sprintf('%d', i), ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);
        text(coords(i,1), coords(i,2)-0.4, sprintf('%.1f', H(i)), ...
            'HorizontalAlignment', 'center', 'FontSize', 8, 'Color', 'b');
    end

    axis equal;
    axis off;
    title(titleStr, 'FontSize', 12);

    % Colorbar
    colormap(gca, cmap);
    c = colorbar;
    c.Label.String = 'Inertia (sec)';
    caxis([min(H), max(H)]);
end

function plotSystemDiagram39(coords, lines, H, genIdx, loadIdx, H_B, titleStr)
    hold on;

    % Draw lines
    for k = 1:size(lines, 1)
        i = lines(k, 1);
        j = lines(k, 2);
        if i <= size(coords,1) && j <= size(coords,1)
            plot([coords(i,1), coords(j,1)], [coords(i,2), coords(j,2)], ...
                'Color', [0.5, 0.5, 0.5], 'LineWidth', 1);
        end
    end

    % Normalize for load buses only
    H_load_min = min(H_B);
    H_load_max = max(H_B);

    % Colormap
    cmap = jet(256);
    cmap = cmap(end:-1:1, :);

    % Draw load buses
    for k = 1:length(loadIdx)
        i = loadIdx(k);
        H_norm = (H_B(k) - H_load_min) / (H_load_max - H_load_min + eps);
        colorIdx = max(1, min(256, round(H_norm * 255) + 1));
        busColor = cmap(colorIdx, :);

        plot(coords(i,1), coords(i,2), 'o', 'MarkerSize', 18, ...
            'MarkerFaceColor', busColor, 'MarkerEdgeColor', 'k', 'LineWidth', 1);
        text(coords(i,1), coords(i,2), sprintf('%d', i), ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 8);
        text(coords(i,1)+0.3, coords(i,2)-0.3, sprintf('%.0f', H_B(k)), ...
            'FontSize', 7, 'Color', 'b');
    end

    % Draw generators
    for k = 1:length(genIdx)
        i = genIdx(k);
        plot(coords(i,1), coords(i,2), 's', 'MarkerSize', 15, ...
            'MarkerFaceColor', [0.8, 0.8, 0.8], 'MarkerEdgeColor', 'k', 'LineWidth', 2);
        text(coords(i,1), coords(i,2), sprintf('G%d', k), ...
            'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 7);
    end

    axis equal;
    xlim([-3, 8]);
    ylim([-1, 12]);
    axis off;
    title(titleStr, 'FontSize', 11);

    colormap(gca, cmap);
    c = colorbar;
    c.Label.String = 'Bus Inertia (sec)';
    caxis([H_load_min, H_load_max]);
end

function plotCoherencyGroups(coords, lines, genIdx, g1, g2, g3, g4, H_B, loadIdx)
    hold on;

    % Draw lines
    for k = 1:size(lines, 1)
        i = lines(k, 1);
        j = lines(k, 2);
        if i <= size(coords,1) && j <= size(coords,1)
            plot([coords(i,1), coords(j,1)], [coords(i,2), coords(j,2)], ...
                'Color', [0.7, 0.7, 0.7], 'LineWidth', 1);
        end
    end

    % Group colors
    colors = {[0.2, 0.8, 0.2],   % Group 1: Green (high inertia)
              [0.6, 0.9, 0.3],   % Group 2: Light green
              [1.0, 0.8, 0.2],   % Group 3: Yellow
              [0.9, 0.3, 0.3]};  % Group 4: Red (low inertia)

    groups = {g1, g2, g3, g4};
    groupNames = {'Gr.I (High)', 'Gr.II', 'Gr.III', 'Gr.IV (Low)'};

    % Draw buses by group
    for gIdx = 1:4
        for bus = groups{gIdx}
            if bus <= size(coords, 1)
                plot(coords(bus,1), coords(bus,2), 'o', 'MarkerSize', 20, ...
                    'MarkerFaceColor', colors{gIdx}, 'MarkerEdgeColor', 'k', 'LineWidth', 1.5);
                text(coords(bus,1), coords(bus,2), sprintf('%d', bus), ...
                    'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 9);

                % Add inertia value
                busLoadIdx = find(loadIdx == bus);
                if ~isempty(busLoadIdx)
                    text(coords(bus,1)+0.4, coords(bus,2)-0.3, sprintf('%.0f', H_B(busLoadIdx)), ...
                        'FontSize', 7, 'Color', 'b');
                end
            end
        end
    end

    % Draw generators
    for k = 1:length(genIdx)
        i = genIdx(k);
        if i <= size(coords, 1)
            plot(coords(i,1), coords(i,2), 's', 'MarkerSize', 15, ...
                'MarkerFaceColor', [0.5, 0.5, 0.5], 'MarkerEdgeColor', 'k', 'LineWidth', 2);
            text(coords(i,1), coords(i,2), sprintf('G%d', k), ...
                'HorizontalAlignment', 'center', 'FontWeight', 'bold', 'FontSize', 8, 'Color', 'w');
        end
    end

    % Legend
    for gIdx = 1:4
        plot(NaN, NaN, 'o', 'MarkerSize', 12, 'MarkerFaceColor', colors{gIdx}, ...
            'MarkerEdgeColor', 'k', 'DisplayName', groupNames{gIdx});
    end
    legend('Location', 'northwest');

    axis equal;
    xlim([-3, 8]);
    ylim([-2, 12]);
    axis off;
end

function colors = getInertiaColors(H, H_min, H_max)
    n = length(H);
    colors = zeros(n, 3);
    cmap = jet(256);
    cmap = cmap(end:-1:1, :);  % Green=high, Red=low

    for i = 1:n
        H_norm = (H(i) - H_min) / (H_max - H_min + eps);
        colorIdx = max(1, min(256, round(H_norm * 255) + 1));
        colors(i, :) = cmap(colorIdx, :);
    end
end
