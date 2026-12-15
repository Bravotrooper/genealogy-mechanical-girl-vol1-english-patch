#-----------------------------------------------------
# iniapp
# アプリケーションの初期化処理
#-----------------------------------------------------

$debug_mode = false

Input.mouse_enable = $debug_mode
Window.fps = Const::AppFps
Window.bgcolor = Const::AppBgcolor
Window.width = Const::AppWidth
Window.height = Const::AppHeight
$game_window_fullscreen = FileTest.exist?("/save/system/fullscreen") ? Marshal.load(open("/save/system/fullscreen")) : false
Window.full_screen = $game_window_fullscreen rescue nil
unless $game_window_fullscreen
  Window.x = (1920 - Window.width) / 2
  Window.y = (1080 - Window.height) / 2
end
Window.frameskip = Const::AppFrameSkip
if $debug_mode
  Window.caption = Const::AppCaption + "　Ver." + Const::AppVerision + " closed-α　F11:Fullscreen　F12:Reset　Developer Mode"
else
  Window.caption = Const::AppCaption + "　Ver." + Const::AppVerision + "　F11:Fullscreen　F12:Reset"
end
Window.caption = "The Genealogy Woven by a Mechanical Girl Vol. 1 - Riona's Sperm Extraction Laboratory v1 | TL: Bravotrooper"
Window.load_icon($game_directory + '/data/img/icon/favicon.ico')
