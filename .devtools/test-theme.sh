#!/usr/bin/env bash
#
# 以 sddm-greeter 的 test-mode 在虚拟 X 服务器上运行本主题，用于验证
# 虚拟键盘（触摸屏）相关逻辑。
#
# 用法： .devtools/test-theme.sh [动作 ...]
#   动作：
#     shot:名字      用 import 截图保存到 .devtools/out/名字.png
#     click:X,Y      在屏幕坐标 X,Y 处发送一次鼠标点击
#     focus:元素名   通过 QML 无法直接操作，改用 click
#     sleep:秒数     等待
#
# 之所以把整个流程放在一个脚本里，是因为沙箱给每次命令调用独立的 /tmp，
# X11 的 /tmp/.X11-unix 套接字无法跨调用复用。
set -uo pipefail

THEME_DIR=$(cd "$(dirname "$0")/.." && pwd)
OUT_DIR="$THEME_DIR/.devtools/out"
LOG_DIR="$THEME_DIR/.devtools/logs"
DISP=":99"
mkdir -p "$OUT_DIR" "$LOG_DIR"

# ---------------------------------------------------------------- 触摸设备模拟
# Qt 只有在 IMPL 模块为 qtvirtualkeyboard 时才会加载虚拟键盘平台输入上下文。
# 这与 /etc/sddm.conf 里的 [General] InputMethod=qtvirtualkeyboard 等价，
# 实体键盘机器上靠它来模拟"带虚拟键盘的触摸设备"。
export QT_IM_MODULE="${QT_IM_MODULE:-qtvirtualkeyboard}"
# 强制把本进程当成"移动端/无物理键盘"设备，键盘会随输入焦点自动弹出。
export QT_VIRTUALKEYBOARD_DESKTOP_DISABLE="${QT_VIRTUALKEYBOARD_DESKTOP_DISABLE:-1}"
export QT_QPA_PLATFORM=xcb
# Xvfb 没有 GLX/GL，用 Qt 的软件渲染后端。
export QT_QUICK_BACKEND="${QT_QUICK_BACKEND:-software}"
[ -n "${VKB_STYLE:-}" ] && export QT_VIRTUALKEYBOARD_STYLE="$VKB_STYLE"

SCREEN_W="${SCREEN_W:-1280}"
SCREEN_H="${SCREEN_H:-800}"

cleanup() {
    [ -n "${GREETER_PID:-}" ] && kill "$GREETER_PID" 2>/dev/null
    [ -n "${XVFB_PID:-}" ] && kill "$XVFB_PID" 2>/dev/null
    wait 2>/dev/null
}
trap cleanup EXIT

rm -f "$OUT_DIR"/*.png.tmp 2>/dev/null

Xvfb "$DISP" -screen 0 "${SCREEN_W}x${SCREEN_H}x24" \
      -nolisten tcp -nolisten local -extension GLX \
      >"$LOG_DIR/xvfb.log" 2>&1 &
XVFB_PID=$!
for _ in $(seq 50); do
    DISPLAY="$DISP" xdpyinfo >/dev/null 2>&1 && break
    sleep 0.2
done

echo "== greeter env:"
env | grep -E '^(QT_IM_MODULE|QT_QPA_PLATFORM|QT_QUICK_BACKEND|QT_VIRTUALKEYBOARD)' | sed 's/^/   /'

DISPLAY="$DISP" sddm-greeter-qt6 --test-mode --theme "$THEME_DIR" \
    >"$LOG_DIR/greeter.log" 2>&1 &
GREETER_PID=$!

sleep 4
if ! kill -0 "$GREETER_PID" 2>/dev/null; then
    echo "!! greeter 已退出，日志："
    tail -40 "$LOG_DIR/greeter.log"
    exit 1
fi

# Xvfb 没有窗口管理器，greeter 的窗口要等指针移进窗口区域才会拿到 X 输入焦点，
# 拿不到焦点就不会有 QML activeFocusItem，虚拟键盘自然也不会弹出。
DISPLAY="$DISP" python3 "$THEME_DIR/.devtools/xclick.py" warp \
    $((SCREEN_W / 2)) $((SCREEN_H / 2)) --display "$DISP" >/dev/null

for action in "$@"; do
    case "$action" in
        shot:*)
            name="${action#shot:}"
            DISPLAY="$DISP" import -window root "$OUT_DIR/$name.png" 2>/dev/null \
                && echo "-- shot: $OUT_DIR/$name.png"
            ;;
        click:*)
            coords="${action#click:}"
            DISPLAY="$DISP" python3 "$THEME_DIR/.devtools/xclick.py" \
                "${coords%,*}" "${coords#*,}" --display "$DISP" >/dev/null
            echo "-- click $coords"
            ;;
        sleep:*)
            sleep "${action#sleep:}"
            ;;
        type:*)
            DISPLAY="$DISP" python3 "$THEME_DIR/.devtools/xclick.py" type \
                "${action#type:}" --display "$DISP" >/dev/null
            echo "-- type ${action#type:}"
            ;;
        warp:*)
            coords="${action#warp:}"
            DISPLAY="$DISP" python3 "$THEME_DIR/.devtools/xclick.py" warp \
                "${coords%,*}" "${coords#*,}" --display "$DISP" >/dev/null
            echo "-- warp $coords"
            ;;
        *)
            echo "!! 未知动作: $action" >&2
            ;;
    esac
done

echo "== greeter log tail:"
tail -25 "$LOG_DIR/greeter.log"
