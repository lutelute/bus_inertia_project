%% verify_paper_equations.m
% 論文 "Assessment of Bus Inertia" の式(2)-(3), (14)-(15) の実装検証
%
% 検証項目:
% 1. 発電機内部インピーダンス Z_g の効果
% 2. 内部EMF e_g = V_g + Z_g * I_g の計算
% 3. 拡張アドミタンス行列 L = I + Y_gg*Z_g の変換
% 4. バスイナーシャの電気的距離依存性

clear; clc;
addpath(genpath('Simplus-Grid-Tool/Simplus-Grid-Tool'));

fprintf('========================================\n');
fprintf('  論文式の検証テスト\n');
fprintf('  Paper: Assessment of Bus Inertia (IEEE Trans. PD, 2023)\n');
fprintf('========================================\n\n');

%% Test Case: 4-Machine 2-Area System (論文と同じ)
fprintf('=== 4-Machine 2-Area System ===\n');

% シンプルな4機2エリア系統を構築
% エリア1: Gen1 (Bus1), Gen2 (Bus2) - 強い接続
% エリア2: Gen3 (Bus3), Gen4 (Bus4) - 強い接続
% エリア間: 弱い接続 (タイライン)

n_bus = 11;  % Total buses
n_gen = 4;   % Generators

% アドミタンス行列の構築
Ybus = zeros(n_bus, n_bus);

% 発電機接続 (各発電機からの変圧器インピーダンス)
z_gen_trans = 0.01 + 1j*0.1;  % 発電機変圧器
y_gen_trans = 1/z_gen_trans;

% 送電線インピーダンス
z_line_local = 0.01 + 1j*0.05;   % ローカル線
z_line_tie = 0.02 + 1j*0.2;      % タイライン (長距離)
y_line_local = 1/z_line_local;
y_line_tie = 1/z_line_tie;

% Bus番号:
% 1-4: 発電機バス
% 5-7: エリア1の負荷バス
% 8: タイラインバス
% 9-11: エリア2の負荷バス

% 発電機変圧器接続
connections_gen = [
    1, 5, y_gen_trans;   % Gen1 -> Bus5
    2, 6, y_gen_trans;   % Gen2 -> Bus6
    3, 9, y_gen_trans;   % Gen3 -> Bus9
    4, 10, y_gen_trans;  % Gen4 -> Bus10
];

% 送電線接続
connections_line = [
    5, 6, y_line_local;   % Area 1 internal
    5, 7, y_line_local;
    6, 7, y_line_local;
    7, 8, y_line_tie;     % Tie line (Area 1 - Bus 8)
    8, 9, y_line_tie;     % Tie line (Bus 8 - Area 2)
    9, 10, y_line_local;  % Area 2 internal
    9, 11, y_line_local;
    10, 11, y_line_local;
];

% Ybus構築
all_connections = [connections_gen; connections_line];
for k = 1:size(all_connections, 1)
    i = all_connections(k, 1);
    j = all_connections(k, 2);
    y = all_connections(k, 3);
    Ybus(i, j) = Ybus(i, j) - y;
    Ybus(j, i) = Ybus(j, i) - y;
    Ybus(i, i) = Ybus(i, i) + y;
    Ybus(j, j) = Ybus(j, j) + y;
end

% シャント要素 (負荷)
Ybus(7, 7) = Ybus(7, 7) + 0.5 + 1j*0.1;   % Area 1 load
Ybus(11, 11) = Ybus(11, 11) + 0.5 + 1j*0.1; % Area 2 load

% 電圧ベクトル (潮流計算結果を想定)
V = [
    1.05*exp(1j*deg2rad(10));    % Gen 1
    1.04*exp(1j*deg2rad(8));     % Gen 2
    1.03*exp(1j*deg2rad(-5));    % Gen 3
    1.02*exp(1j*deg2rad(-7));    % Gen 4
    1.01*exp(1j*deg2rad(5));     % Bus 5
    1.00*exp(1j*deg2rad(4));     % Bus 6
    0.99*exp(1j*deg2rad(2));     % Bus 7
    0.98*exp(1j*deg2rad(0));     % Bus 8 (tie)
    0.99*exp(1j*deg2rad(-3));    % Bus 9
    1.00*exp(1j*deg2rad(-4));    % Bus 10
    0.98*exp(1j*deg2rad(-6));    % Bus 11
];

% 発電機イナーシャ
H_G = [6.5; 6.175; 6.175; 6.5];  % 論文の値 (4-machine system)

% インデックス
genBusIdx = [1; 2; 3; 4];
loadBusIdx = [5; 6; 7; 8; 9; 10; 11];

%% 検証1: 発電機インピーダンスなし (簡略化バージョン)
fprintf('\n--- 検証1: 発電機インピーダンスなし (Z_g = 0) ---\n');
Z_g_zero = 1j * 0.001 * ones(4, 1);  % ほぼゼロ
[H_B_simple, W_c_simple, Sysstr_simple] = SimplusGT.Synchron.BusInertiaEstimation(...
    Ybus, V, H_G, genBusIdx, loadBusIdx, Z_g_zero);

%% 検証2: 論文のデフォルト値 (X'd = 0.2 p.u.)
fprintf('\n--- 検証2: 論文の推奨値 (X''d = 0.2 p.u.) ---\n');
Z_g_default = 1j * 0.2 * ones(4, 1);
[H_B_default, W_c_default, Sysstr_default, e_g_default] = SimplusGT.Synchron.BusInertiaEstimation(...
    Ybus, V, H_G, genBusIdx, loadBusIdx, Z_g_default);

%% 検証3: 大きいインピーダンス (X'd = 0.4 p.u.)
fprintf('\n--- 検証3: 大きいインピーダンス (X''d = 0.4 p.u.) ---\n');
Z_g_large = 1j * 0.4 * ones(4, 1);
[H_B_large, W_c_large, Sysstr_large] = SimplusGT.Synchron.BusInertiaEstimation(...
    Ybus, V, H_G, genBusIdx, loadBusIdx, Z_g_large);

%% 結果比較
fprintf('\n========================================\n');
fprintf('  検証結果サマリー\n');
fprintf('========================================\n\n');

fprintf('発電機インピーダンスの影響:\n');
fprintf('%-20s %-15s %-15s %-15s\n', 'Z_g 設定', 'X''d=0.001', 'X''d=0.2', 'X''d=0.4');
fprintf('%-20s %-15s %-15s %-15s\n', '---------', '---------', '-------', '-------');
fprintf('%-20s %-15.2f %-15.2f %-15.2f\n', 'Sysstr (sec)', Sysstr_simple, Sysstr_default, Sysstr_large);
fprintf('%-20s %-15.2f %-15.2f %-15.2f\n', 'Sum(H_G)', sum(H_G), sum(H_G), sum(H_G));

fprintf('\n接続重み行列 W_c (X''d = 0.2 p.u.):\n');
fprintf('        ');
for g = 1:4
    fprintf('  Gen%d   ', g);
end
fprintf('\n');
for b = 1:length(loadBusIdx)
    fprintf('Bus %2d: ', loadBusIdx(b));
    for g = 1:4
        fprintf('%7.4f ', W_c_default(b, g));
    end
    fprintf('\n');
end

%% 論文との整合性チェック
fprintf('\n========================================\n');
fprintf('  論文との整合性チェック\n');
fprintf('========================================\n');

fprintf('\n1. 電気的距離の反映:\n');
fprintf('   - Bus 5,6 (Area 1): Gen1,2 への W_c が高い → ');
if mean(W_c_default(1:2, 1:2), 'all') > mean(W_c_default(1:2, 3:4), 'all')
    fprintf('OK (正しく反映)\n');
else
    fprintf('NG (要確認)\n');
end

fprintf('   - Bus 9,10 (Area 2): Gen3,4 への W_c が高い → ');
if mean(W_c_default(5:6, 3:4), 'all') > mean(W_c_default(5:6, 1:2), 'all')
    fprintf('OK (正しく反映)\n');
else
    fprintf('NG (要確認)\n');
end

fprintf('   - Bus 8 (Tie): 両エリアから均等 → ');
tie_area1 = sum(W_c_default(4, 1:2));
tie_area2 = sum(W_c_default(4, 3:4));
if abs(tie_area1 - tie_area2) < 0.3
    fprintf('OK (%.2f vs %.2f)\n', tie_area1, tie_area2);
else
    fprintf('偏りあり (%.2f vs %.2f)\n', tie_area1, tie_area2);
end

fprintf('\n2. 発電機インピーダンスの効果:\n');
fprintf('   - Z_g増加でSysstr変化: ');
delta_sysstr = (Sysstr_large - Sysstr_simple) / Sysstr_simple * 100;
fprintf('%.1f%% (Z_g増加による変化)\n', delta_sysstr);

fprintf('\n3. 内部EMF (e_g) の計算確認:\n');
fprintf('   e_g = V_g + Z_g * I_g\n');
for k = 1:4
    fprintf('   Gen%d: |V_g|=%.3f → |e_g|=%.3f (%.1f%% 増加)\n', ...
        k, abs(V(k)), abs(e_g_default(k)), (abs(e_g_default(k))/abs(V(k))-1)*100);
end

fprintf('\n========================================\n');
fprintf('  検証完了\n');
fprintf('========================================\n');

%% 可視化
figure('Position', [100, 100, 1200, 400]);

subplot(1,3,1);
bar(loadBusIdx, H_B_default);
xlabel('Bus Number');
ylabel('Bus Inertia H_B (sec)');
title('Bus Inertia Distribution (X''d = 0.2)');
grid on;

subplot(1,3,2);
imagesc(W_c_default);
colorbar;
xlabel('Generator');
ylabel('Load Bus');
title('Connection Weight Matrix W_c');
set(gca, 'XTick', 1:4, 'XTickLabel', {'G1', 'G2', 'G3', 'G4'});
set(gca, 'YTick', 1:7, 'YTickLabel', arrayfun(@(x) sprintf('B%d', x), loadBusIdx, 'UniformOutput', false));

subplot(1,3,3);
bar(categorical({'Z_g≈0', 'X''d=0.2', 'X''d=0.4'}), [Sysstr_simple, Sysstr_default, Sysstr_large]);
ylabel('System Strength (sec)');
title('Effect of Generator Impedance');
grid on;

sgtitle('Paper Equation Verification: Bus Inertia Estimation');
saveas(gcf, 'paper_verification_results.png');
fprintf('\n結果を paper_verification_results.png に保存しました。\n');
