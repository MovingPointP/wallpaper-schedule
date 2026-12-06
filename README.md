# wallpaper-schedule

指定した壁紙を何日かに1回自動で切り替えるPowerShellスクリプト

## ファイル構成

```
wallpaper-schedule/
├── SetWallpaper.ps1
├── config.example.psd1  # 壁紙のパスの見本
├── config.psd1          # 壁紙のパス（各自で作る。Git に入れない）
├── README.md
└── img/
    ├── special.png   # 特別な壁紙
    └── default.png   # 元の壁紙
```

## 設定

### 壁紙のパス

`config.example.psd1` を `config.psd1` という名前でコピーし、壁紙のパスを書き換えてください。`config.psd1` は `.gitignore` に入っているので、Git には入りません。

```powershell
@{
    SpecialWallpaper = "C:\Pictures\special.jpg"   # 周期の1日目に表示する壁紙
    DefaultWallpaper = "C:\Pictures\default.jpg"   # それ以外の日の壁紙
}
```

### 周期

`SetWallpaper.ps1` の冒頭にある以下の変数を編集してください。

```powershell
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