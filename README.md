# SDDM OVERDOSE

糖糖的主题！

✟升天✟

# 触摸屏 / 虚拟键盘

主题内置了 Qt 虚拟键盘（`QtQuick.VirtualKeyboard`）的面板，触摸屏设备上可以直接在登录界面打字。

## 启用步骤

1. 安装 Qt 虚拟键盘模块（Gentoo 上是 `emerge dev-qt/qtvirtualkeyboard`）。

2. 在 `/etc/sddm.conf` 或 `/etc/sddm.conf.d/*.conf` 里加上：

   ```ini
   [General]
   InputMethod=qtvirtualkeyboard
   ```

   SDDM 会把它转成 greeter 的 `QT_IM_MODULE` 环境变量。
   主题自己的 `config.conf` **改不了**这个环境变量，它必须在 sddm.conf 里设置。
   （如果 sddm.conf 里写的是 `InputMethod=fcitx`，虚拟键盘就不会被加载。）

3. `systemctl restart sddm`。

## 行为

* 只要有输入框拿到焦点，键盘就从屏幕底部自动弹出；
* 点击空白处收起键盘；底部任务栏会多出一个键盘按钮，点它可以再次唤出；
* 键盘弹出时登录区会自动上移到剩余空间并等比缩小，不会被键盘挡住；
* 没有配置 `InputMethod` 时键盘面板一直是隐藏的，对实体键盘用户没有任何影响。

想彻底关掉这个面板，在 `config.conf` 里写 `VirtualKeyboard=false`。

## 注意

SDDM 在 Wayland 平台下会忽略 `InputMethod=qtvirtualkeyboard`（`sddm-greeter` 里
显式清空了这一项，Wayland 下的输入法应该由合成器提供），所以本面板目前只在
X11 greeter 下生效。

# 在有实体键盘的机器上测试

```bash
QT_IM_MODULES=qtvirtualkeyboard \
QT_VIRTUALKEYBOARD_DESKTOP_DISABLE=1 \
sddm-greeter-qt6 --test-mode --theme .
```

* `QT_IM_MODULES=qtvirtualkeyboard`：强制加载虚拟键盘的输入法模块，相当于
  sddm.conf 里的 `InputMethod=qtvirtualkeyboard`。用 `QT_IM_MODULES` 而不是
  `QT_IM_MODULE`，是因为 greeter 启动时会按 sddm.conf 的 `InputMethod`
  覆盖 `QT_IM_MODULE`（本机就是 `InputMethod=fcitx`），优先级更高的
  `QT_IM_MODULES` 才能覆盖回去。
* `QT_VIRTUALKEYBOARD_DESKTOP_DISABLE=1`：不额外开一个独立的桌面键盘窗口，
  模拟移动端/触摸设备"键盘画在应用自己窗口里"的行为。
* 可选：`QT_VIRTUALKEYBOARD_STYLE=breeze` 换 KDE 风格的键盘外观。

不想装显示器也可以跑仓库里的自动化脚本（自带 Xvfb、模拟点击、截图和日志）：

```bash
.devtools/test-theme.sh shot:kb sleep:1 click:66,452 sleep:1 click:639,750 sleep:1
QT_IM_MODULES=qtvirtualkeyboard .devtools/test-theme.sh shot:kb sleep:1
```

截图在 `.devtools/out/`，greeter 日志在 `.devtools/logs/`。

# 为什么音效没了

执行如下命令即可修复：

```bash
sudo machinectl shell sddm@ /bin/bash
systemctl --user --now enable pipewire.socket pipewire.service wireplumber.service
exit
```

这是因为`sddm`用户的音频服务没有正确配置。