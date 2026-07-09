
selected_monitor=$(niri msg outputs | grep '^Output' | cut -d'(' -f 2 | cut -d')' -f 1 | grep -v 'eDP-1' | rofi -dmenu) && wl-mirror eDP-1 
niri msg action move-window-to-monitor-next

