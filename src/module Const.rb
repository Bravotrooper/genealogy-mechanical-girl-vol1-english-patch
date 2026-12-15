#-----------------------------------------------------
# module Const
# ゲーム全体で使用される定数を定義する。
# ※rubyにおいて、equireした別のファイルの定数を
# 参照することができないことによる措置。
#-----------------------------------------------------

module Const
  AppVerision = "1.0" #バージョン.修正回数.フェーズ.シーン数
  AppWidth = 1280
  AppHeight = 720
  Scale = AppWidth / 960.0
  AppCaption = "Riona's Sperm Extraction Laboratory Product Version"
  AppFps = 60 # アプリケーションの動作クロック
  AppFrameSkip = true
  AppBgcolor = C_BLACK
  VolumeDefault = 80
  VolumeMax = 100
  VolumeMin = 0
  BgColor = [171, 20, 13, 30] # ウィンドウ関係BG
  DefaultFontSize = 28
  UISetupSpeed = 5
  Palette = {}
  Palette[:black]   = C_BLACK
  Palette[:white]   = C_WHITE
  Palette[:red]     = C_RED
  Palette[:green]   = C_GREEN
  Palette[:blue]    = C_BLUE
  Palette[:yellow]  = C_YELLOW
  Palette[:cyan]    = C_CYAN
  Palette[:magenta] = C_MAGENTA
  Palette[:default] = C_DEFAULT
  Palette[:sepia]   = [255, 0x62, 0x2d, 0x18]
  Palette[:grey]    = [255, 0x6b, 0x6b, 0x6b]
  Palette[:night]   = [255, 0x00, 0x00, 0x10]
end
