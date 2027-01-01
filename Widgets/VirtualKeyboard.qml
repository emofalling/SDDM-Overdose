import QtQuick
import QtQuick.VirtualKeyboard

Item {
    id: root

    // 键盘是否展开（由 Qt 输入法状态 Qt.inputMethod.visible 驱动）
    readonly property alias active: inputPanel.active

    // 键盘当前占用的高度，供主界面做避让；未展开时为 0
    readonly property real keyboardHeight: inputPanel.active ? inputPanel.height : 0

    // 键盘面板本身的实测高度（与是否展开无关），调试时看这个值
    readonly property alias panelHeight: inputPanel.height

    implicitHeight: keyboardHeight

    InputPanel {
        id: inputPanel
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        // 收起时不参与布局，也不拦截触摸事件
        visible: active
    }
}
