# Bus Inertia Estimation Project

電力系統における各バスの慣性（Bus Inertia）を推定するMATLABツール群。
論文 "Assessment of Bus Inertia" (IEEE Trans. Power Delivery, 2023) の手法に基づく実装。

## 概要

再生可能エネルギーの導入拡大により同期発電機が減少し、系統全体の慣性が低下している。
本ツールは、各負荷バスにおける実効的な慣性（H_B）を電気的距離に基づいて推定し、
系統の周波数安定性評価を支援する。

## プロジェクト構造

```
bus_inertia_project/
├── README.md                  # このファイル
├── run_all_bus_inertia.m      # メイン実行スクリプト（全ケース一括）
├── plot_system_inertia.m      # 系統図可視化
├── verify_paper_equations.m   # 論文式の検証テスト
├── compare_all_systems.m      # システム間比較
├── run_stability_analysis.m   # 安定度解析
├── plot_all_examples.m        # 可視化例
├── plot_all_scales.m          # スケール別プロット
├── plot_system_with_inertia.m # 系統図+慣性表示
├── matpower_data.m            # MATLABのみでのMATEPOWERケースデータ
├── tests/                     # テストスクリプト
│   ├── test_*.m
│   └── run_bus_inertia_test.m
├── results/                   # 解析結果（PNG, CSV, MAT）
├── docs/                      # 参考論文・ドキュメント
└── Simplus-Grid-Tool/         # 外部依存ライブラリ
```

## クイックスタート

### 1. 基本実行

```matlab
% MATLABを起動後、プロジェクトフォルダで実行
run_all_bus_inertia
```

これにより以下が実行される：
- IEEE標準ケース（9, 14, 30, 39, 57, 118, 300バス）の解析
- 各バスの慣性値（H_B）の計算
- 系統図の可視化と保存
- 結果のCSV/MAT出力

### 2. 単一系統の可視化

```matlab
plot_system_inertia
```

### 3. 論文式の検証

```matlab
verify_paper_equations
```

## 主要な機能

### Bus Inertia推定
- 発電機慣性（H_G）から各負荷バスの実効慣性（H_B）を計算
- 電気的距離（アドミタンス行列）に基づく重み付け
- 発電機内部インピーダンス（過渡リアクタンス X'd）の考慮

### 系統可視化
- 送電線トポロジーの描画
- 慣性値に応じたカラーマッピング（赤:低 → 緑:高）
- 発電機バス（四角）と負荷バス（円）の区別

### サポートケース
| ケース | バス数 | 発電機数 | 説明 |
|--------|--------|----------|------|
| case9  | 9      | 3        | WSCC 9-Bus |
| case14 | 14     | 5        | IEEE 14-Bus |
| case30 | 30     | 6        | IEEE 30-Bus |
| case39 | 39     | 10       | IEEE 39-Bus (New England) |
| case57 | 57     | 7        | IEEE 57-Bus |
| case118| 118    | 54       | IEEE 118-Bus |
| case300| 300    | 69       | IEEE 300-Bus |

## 依存関係

- **MATLAB** R2020a以降推奨
- **Simplus-Grid-Tool** （同梱）
  - `SimplusGT.Synchron.BusInertiaEstimation()` 関数を使用

MATOPWERは不要（`matpower_data.m`でデータを内蔵）。

## 出力ファイル

`results/` フォルダに以下が生成される：

- `bus_inertia_results.mat` - 全結果のMATファイル
- `bus_inertia_results.csv` - サマリーテーブル
- `system_caseXX.png` - 各系統の可視化
- `comparison_all.png` - 全系統の比較図

## 理論背景

### Bus Inertia (H_B)

各負荷バスにおける実効慣性は、接続されている発電機の慣性を
電気的距離で重み付けした値として計算される：

```
H_B(i) = Σ W_c(i,g) × H_G(g)
```

ここで：
- `W_c(i,g)`: バスiと発電機gの接続重み（電気的距離の逆数に比例）
- `H_G(g)`: 発電機gの慣性定数 [秒]

### System Strength (Sysstr)

系統全体の慣性強度：

```
Sysstr = Σ H_G(g) × S_rated(g) / S_base
```

## 参考文献

- 西田啓人 他, "Assessment of Bus Inertia for Power Systems with High Penetration of Renewable Energy", IEEE Trans. Power Delivery, 2023

## ライセンス

研究・教育目的での使用を想定。
