# wallpaper-schedule

指定した壁紙を何日かに1回自動で切り替えるPowerShellスクリプト

## ファイル構成

```
wallpaper-schedule/
├── SetWallpaper.ps1
├── README.md
└── img/
    ├── special.png   # 特別な壁紙
    └── default.png   # 元の壁紙
```

## 設定

`SetWallpaper.ps1` の冒頭にある以下の変数を編集してください。

```powershell
$specialWallpaper = "C:\Pictures\special.jpg"   # 3日に1回表示する壁紙
$defaultWallpaper = "C:\Pictures\default.jpg"   # 通常時の壁紙
$startDate = [datetime]"2026-04-01"            # サイクルの基準日
$cycleDate = 3                                 # 周期（日数）
```

### サイクルの例

※サイクルが3の場合

| 日 | 壁紙 |
|---|---|
| 基準日（1日目） | 特別な壁紙 |
| 2日目 | 元の壁紙 |
| 3日目 | 元の壁紙 |
| 4日目（1日目に戻る） | 特別な壁紙 |

## 手動実行

PowerShellで以下を実行します。

```powershell
powershell -ExecutionPolicy Bypass -File "C:\...\SetWallpaper.ps1"
```

## 自動実行（Windowsタスクスケジューラ）

### 手順

1. スタートメニューで「タスクスケジューラ」を検索して開く
2. 「基本タスクの作成」をクリック
3. 名前を入力（例：`WallpaperSchedule`）して「次へ」
4. トリガーを2つ設定する（下記参照）
5. 操作：「プログラムの開始」を選択
6. 以下のように入力する

| 項目 | 値 |
|---|---|
| プログラム | `conhost.exe` |
| 引数 | `--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\...\SetWallpaper.ps1"` |

`conhost.exe --headless` を通すと、実行のたびにターミナルのウィンドウが開かない。`powershell.exe` を直接指定すると、毎回ウィンドウが開く（`-WindowStyle Hidden` を付けても一瞬表示される）。なお `--headless` は Microsoft が文書化していないオプション。

作成済みのタスクを書き換えるときは、管理者の PowerShell で次を実行する。

```powershell
$a = New-ScheduledTaskAction -Execute 'conhost.exe' -Argument '--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\...\SetWallpaper.ps1"'
Set-ScheduledTask -TaskName 'WallpaperSchedule' -Action $a
```

### トリガーの設定

タスクのプロパティ→「トリガー」タブから2つ追加します。

| トリガー | 設定内容 |
|---|---|
| 毎日 | 任意の時刻に毎日実行 |
| ログオン時 | PC起動が遅れた場合のカバー |

## 注意事項

- スクリプトのパスにスペースが含まれる場合はダブルクォートで囲んでください