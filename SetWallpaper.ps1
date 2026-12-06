# 設定
# 壁紙のパスは環境ごとに違うので、Git に入れない config.psd1 から読む
$config = Import-PowerShellDataFile -Path (Join-Path $PSScriptRoot "config.psd1")
$specialWallpaper = $config.SpecialWallpaper   # 特別な壁紙
$defaultWallpaper = $config.DefaultWallpaper   # 元の壁紙
$startDate = [datetime]"2026-04-01"             # サイクル基準日
$cycleDate = 3                                  # 周期

# 今日が何日目かを計算
$dayIndex = [math]::Floor(([datetime]::Today - $startDate).TotalDays) % $cycleDate

# 壁紙を切り替え
if ($dayIndex -eq 0) {
    $wallpaper = $specialWallpaper
} else {
    $wallpaper = $defaultWallpaper
}

# @間は以下のC#を記述
#   ライブラリの読み込み
#   Wallpaperクラスの作成
#     user32.dllのインポート
#     SystemParametersInfoの宣言
#       実装自体はuser32.dllでされている
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class Wallpaper {
    [DllImport("user32.dll")]
    public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@

# 壁紙を適用
# C#を呼び出し
[Wallpaper]::SystemParametersInfo(20, 0, $wallpaper, 3)
