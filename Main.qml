import QtQuick
import QtMultimedia
import QtQuick.Layouts
import QtQuick.Controls

import "Widgets" as Widgets

import org.kde.plasma.private.keyboardindicator as KI

Rectangle {

    id: root
    anchors.fill: parent
    color: "#fde1f1"


    Image {
        anchors.fill: parent
        source: "Images/tile.png"
        fillMode: Image.Tile
    }

    MediaPlayer {
        id: bgm
        source: "Sounds/bgm.ogg"
        audioOutput: AudioOutput {
            volume: 0.15
        }
        loops: MediaPlayer.Infinite
    }

    MediaPlayer {
        id: buttonSound
        source: "Sounds/button.ogg"
        audioOutput: AudioOutput {
            volume: 1.0
        }
    }

    MediaPlayer {
        id: welcome
        source: "Sounds/welcome.ogg"
        audioOutput: AudioOutput {
            volume: 1.0
        }
    }

    MediaPlayer {
        id: failed
        source: "Sounds/failed.ogg"
        audioOutput: AudioOutput {
            volume: 1.0
        }
    }

    FontLoader {
        id: pixelFont
        source: "Fonts/fusion-pixel/fusion-pixel-10px-proportional-latin.ttf"
    }

    KI.KeyState {
        id: capsLockState
        key: Qt.Key_CapsLock
        onLockedChanged: {
            buttonSound.stop()
            buttonSound.play()
        }
    }

    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_PageUp) {
            switchUserR.clicked()
        } else if (event.key === Qt.Key_PageDown) {
            switchUserL.clicked()
        }
    }

    

    property var userNames: []
    property var userIcons: []

    Repeater {
        model: userModel
        delegate: Item {
            Component.onCompleted: {
                var names = userNames.slice()
                var icons = userIcons.slice()
                names.push(model.name)
                print("Add user: " + model.name)
                print("Add icon: " + model.icon)
                icons.push(model.icon)
                userNames = names
                userIcons = icons
            }
        }
    }

    property string curSessionName: ""
    property int curSessionIndex: -1

    Repeater {
        model: sessionModel
        delegate: Item {
            Component.onCompleted: {
                if (index === sessionModel.lastIndex) {
                    curSessionName = model.name
                    curSessionIndex = index
                }
            }
        }
    }

    // 处理用户索引
    property int currentUserIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : -1

    function switchUser(direction) {
        var count = userModel.count

        if (count === 0) {
            // 没有系统用户，只能在自定义用户上
            currentUserIndex = -1
            return
        }

        if (direction === 1) {
            // 往右
            if (currentUserIndex === -1) {
                currentUserIndex = 0
            } else {
                currentUserIndex = (currentUserIndex + 1) % (count + 1)
                if (currentUserIndex === count) {
                    currentUserIndex = -1
                }
            }
        } else if (direction === -1) {
            // 往左
            if (currentUserIndex === -1) {
                currentUserIndex = count - 1
            } else {
                currentUserIndex = (currentUserIndex - 1 + count + 1) % (count + 1)
                if (currentUserIndex === count) {
                    currentUserIndex = -1
                }
            }
        }
    }

    Loader {
        id: virtualKeyboardLoader

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        z: 900

        // config.conf 里把 VirtualKeyboard 设为 false 可以彻底关掉键盘面板
        source: String(config.VirtualKeyboard) === "false" ? "" : "Widgets/VirtualKeyboard.qml"

        onStatusChanged: {
            if (status === Loader.Error)
                console.warn("VirtualKeyboard: 虚拟键盘面板加载失败（未安装 qtvirtualkeyboard？）")
        }
    }

    // 键盘是否正在展开
    readonly property bool keyboardVisible: virtualKeyboardLoader.item !== null
                                           && virtualKeyboardLoader.item.active

    // 键盘当前占用的高度（未展开时为 0），供界面避让
    readonly property real keyboardHeight: virtualKeyboardLoader.item !== null
                                           ? virtualKeyboardLoader.item.keyboardHeight : 0

    property bool virtualKeyboardAvailable: false

    onKeyboardVisibleChanged: {
        if (keyboardVisible)
            virtualKeyboardAvailable = true
        console.log("VirtualKeyboard: " + (keyboardVisible ? "展开" : "收起")
                    + "，面板高度 " + virtualKeyboardLoader.item.panelHeight)
    }

    // 点击空白处收起键盘（触摸屏上的常见习惯），仅在键盘展开时生效
    MouseArea {
        anchors.fill: parent
        enabled: root.keyboardVisible
        onClicked: Qt.inputMethod.hide()
    }

    // 键盘展开后，登录区按剩余空间等比缩小，避免被键盘挡住
    readonly property real loginFitScale: {
        if (!root.keyboardVisible || loginColumn.height <= 0)
            return 1
        var available = root.height - root.keyboardHeight - bottomTab.height - 8 * config.Scale
        // 别缩得太小，实在放不下就让内容被键盘盖住一部分（总比看不清强）
        return Math.max(0.5, Math.min(1, available / loginColumn.height))
    }

    // 密码是否临时以明文显示（由输入框右侧的眼睛按钮切换）
    property bool passwordRevealed: false

    Rectangle {
        id: loginRect
        width: parent.width * 0.2
        // 键盘展开时，登录区在键盘上方的剩余空间里重新居中
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -root.keyboardHeight / 2
        transformOrigin: Item.Center
        scale: root.loginFitScale
        // color: "#fdfdfd"
        // radius: 20
        Column {
            id: loginColumn
            anchors.centerIn: parent
            width: parent.width
            spacing: 12 * config.Scale

            Row {
                spacing: 12 * config.Scale
                anchors.horizontalCenter: parent.horizontalCenter
                Widgets.PixelImageButton {
                    id: switchUserL
                    iconSource: "../Images/arrow_l.png"
                    width: 12 * config.Scale
                    height: 46 * config.Scale
                    onClicked: {
                        if( currentUserIndex !== 0) {
                            buttonSound.stop()
                            buttonSound.play()
                            switchUser(-1)
                        }
                    }
                    opacity: currentUserIndex !== 0 ? 1 : 0
                    enabled: currentUserIndex !== 0
                }
                Image {
                    /*
                    source: currentUserIndex === -1
                            ? "Images/newuser_icon.jpg"
                            : (
                                userIcons[currentUserIndex] && !userIcons[currentUserIndex].startsWith("file:///usr/share/sddm/faces/")
                                ? userIcons[currentUserIndex]
                                : "Images/default_icon.jpg"
                            )
                    */
                    source: currentUserIndex === -1 ? "Images/newuser_icon.jpg" : userIcons[currentUserIndex]
                    width: 48 * config.Scale
                    height: 48 * config.Scale
                    fillMode: Image.PreserveAspectFit
                    // anchors.horizontalCenter: parent.horizontalCenter
                }
                Widgets.PixelImageButton {
                    id: switchUserR
                    iconSource: "../Images/arrow_r.png"
                    width: 12 * config.Scale
                    height: 46 * config.Scale
                    onClicked: {
                        if( currentUserIndex !== -1) {
                            buttonSound.stop()
                            buttonSound.play()
                            switchUser(1)
                        }
                    }
                    opacity: currentUserIndex !== -1 ? 1 : 0
                    enabled: currentUserIndex !== -1
                }
            }

            Text {
                id: usernameText
                text: currentUserIndex === -1 ? "?" : userNames[currentUserIndex]
                height: 24 * config.Scale
                font.pixelSize: 20 * config.Scale
                color: "#4e28cc"
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: pixelFont.name
                visible: currentUserIndex !== -1
            }

            Widgets.PixelTextField {
                id: usernameField
                placeholderText: qsTr("Username")

                anchors.left: parent ? parent.left : undefined
                anchors.right: parent ? parent.right : undefined
                anchors.leftMargin: 20 * config.Scale
                anchors.rightMargin: 20 * config.Scale

                focus: currentUserIndex === -1 ? true : false
                Keys.onReturnPressed: passwordField.forceActiveFocus()
                Keys.onDownPressed: passwordField.forceActiveFocus()

                visible: currentUserIndex === -1
            }

            Widgets.PixelTextField {
                id: passwordField
                placeholderText: qsTr("Password")

                // 默认以圆点显示，右边的眼睛按钮可以临时切成明文
                echoMode: root.passwordRevealed ? TextInput.Normal : TextInput.Password

                anchors.left: parent ? parent.left : undefined
                anchors.right: parent ? parent.right : undefined
                anchors.leftMargin: 20 * config.Scale
                anchors.rightMargin: 20 * config.Scale

                focus: currentUserIndex === -1 ? false : true
                Keys.onUpPressed: usernameField.forceActiveFocus()
                Keys.onReturnPressed: loginButton.clicked()
            }

            Widgets.PixelButton {
                id: loginButton

                height: 24 * config.Scale
                font.family: pixelFont.name
                font.pixelSize: 10 * config.Scale

                anchors.left: parent ? parent.left : undefined
                anchors.right: parent ? parent.right : undefined
                anchors.leftMargin: 20 * config.Scale
                anchors.rightMargin: 20 * config.Scale

                contentItem: Text {
                    text: qsTr("Login")
                    font: parent.font
                    color: "#4e28cc"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                onClicked: {
                    buttonSound.stop()
                    buttonSound.play()
                    if(currentUserIndex === -1){
                        sddm.login(usernameField.text, passwordField.text, curSessionIndex)
                    }
                    else{
                        sddm.login(userNames[currentUserIndex], passwordField.text, curSessionIndex)
                    }
                    loginRect.enabled = false
                    sessionMenuTrigger.enabled = false
                    // 提交后把密码重新藏起来，别留在明文状态
                    root.passwordRevealed = false
                    infoText.text = qsTr("Logging in...")
                    infoText.color = "#4e28cc"
                    // delayLogin_debug.start()
                }
            }

            Text {
                id: infoText
                text: " "
                font.pixelSize: 10 * config.Scale
                color: "#4e28cc"
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: pixelFont.name

            }
        }

        // 密码显示/隐藏按钮，贴在密码输入框右边。
        // 之所以放在 loginRect 里而不是 Column 里：Column 会接管子项的位置，
        // 水平锚点会被忽略，所以这里用 x/y 跟着登录列走，
        // 密码输入框自己的锚点和宽度完全不动。
        Widgets.PixelImageButton {
            id: passwordToggle

            // 登录列在 loginRect 里水平居中，且宽度与 loginRect 相同，
            // 所以 passwordField.x 就是它相对 loginRect 的 x；
            // y 减去 loginColumn.y 是因为 Column 自身是居中摆放的。
            x: passwordField.x + passwordField.width + 5 * config.Scale
            y: loginColumn.y + passwordField.y + (passwordField.height - height) / 2

            width: 24 * config.Scale
            height: 24 * config.Scale

            // 明文显示时是"眼睛+斜杠"（点击隐藏），隐藏时是普通眼睛（点击显示）。
            // 路径里的 ../ 是因为 PixelImageButton 会把 source 当成
            // 相对自身（Widgets/ 目录）的路径来解析。
            iconSource: root.passwordRevealed
                       ? "../Images/hide_password.png"
                       : "../Images/show_password.png"

            onClicked: {
                buttonSound.stop()
                buttonSound.play()
                // 用 Image + MouseArea 而不是 Button，避免抢走输入框焦点，
                // 这样虚拟键盘不会因为点眼睛而收起
                root.passwordRevealed = !root.passwordRevealed
            }
        }
    }

    Rectangle {
        id: bottomTab

        height: 22 * config.Scale
        color: "#f7e0fa"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        // 顶部装饰
        Rectangle {
            height: 1 * config.Scale
            color: "#fdfdfd"
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.top
        }

        Row{
            spacing: 2 * config.Scale
            height: parent.height
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 5 * config.Scale
            anchors.rightMargin: 5 * config.Scale
            anchors.verticalCenter: parent.verticalCenter
            Widgets.PixelButton2 {
                id: optionsButton
                width: 75 * config.Scale
                height: 16 * config.Scale
                contentItem: Item {
                    anchors.fill: parent

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 2 * config.Scale
                        spacing: 4 * config.Scale

                        Image {
                            source: "Images/windose.png"
                            Layout.preferredWidth: 16 * config.Scale
                            Layout.preferredHeight: 12 * config.Scale
                            Layout.alignment: Qt.AlignVCenter
                            smooth: false
                        }

                        Text {
                            text: qsTr("Options...")
                            font.family: pixelFont.name
                            font.pixelSize: 10 * config.Scale
                            color: "#000000"
                            horizontalAlignment: Text.AlignLeft
                            verticalAlignment: Text.AlignVCenter
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }
                }

                anchors.verticalCenter: parent.verticalCenter

                onClicked: {
                    buttonSound.stop()
                    buttonSound.play()
                    // optionsMenu.visible = true
                    optionsMenu.visible = !optionsMenu.visible
                }
            }

            Widgets.PixelSeparator {
                visible: keyboardButton.visible
            }

            Widgets.PixelButton2 {
                id: keyboardButton

                visible: root.virtualKeyboardAvailable
                width: 20 * config.Scale
                height: 16 * config.Scale
                anchors.verticalCenter: parent.verticalCenter

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        source: "Images/keyboard.png"
                        width: 16 * config.Scale
                        height: 10 * config.Scale
                        fillMode: Image.PreserveAspectFit
                        smooth: false
                    }
                }

                onClicked: {
                    buttonSound.stop()
                    buttonSound.play()
                    if (root.keyboardVisible) {
                        Qt.inputMethod.hide()
                    } else {
                        // 必须先有接受输入的控件拿到焦点，虚拟键盘才允许弹出
                        if (currentUserIndex === -1)
                            usernameField.forceActiveFocus()
                        else
                            passwordField.forceActiveFocus()
                        Qt.inputMethod.show()
                    }
                }
            }
            
            Widgets.PixelSeparator{}

            Item {
                id: sessionButton

                implicitWidth: sessionText.implicitWidth + 8 * config.Scale
                implicitHeight: 16 * config.Scale

                anchors.verticalCenter: parent.verticalCenter

                Text {
                    id: sessionText
                    anchors.centerIn: parent
                    text: curSessionName !== "" ? curSessionName : qsTr("Choose a session...")
                    font.family: pixelFont.name
                    font.pixelSize: 10 * config.Scale
                    color: "#4e28cc"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                MouseArea {
                    id: sessionMenuTrigger
                    anchors.fill: parent
                    onClicked: {
                        sessionMenu.visible = true
                        buttonSound.stop()
                        buttonSound.play()
                    }
                }
                /*
                Menu {
                    id: sessionMenu
                    y: -height

                        padding: 0


                    Repeater {
                        model: sessionModel

                        MenuItem {
                            text: model.name
                            onTriggered: {
                                curSessionName = model.name
                                curSessionIndex = model.index
                            }
                        }
                    }
                }
                */
            }

            Text {
                id: capsLockText
                anchors.verticalCenter: parent.verticalCenter
                anchors.right : parent.right

                text: capsLockState.locked ? "* " + qsTr("Caps Lock is ON") : ""
                font.family: pixelFont.name
                font.pixelSize: 10 * config.Scale
                color: "#4e28cc"
            }

        }            
        


    }
    Widgets.PixelDropdown2 {
        id: optionsMenu
        anchors.fill: parent

        texts: [sddm.hostName, qsTr("Shutdown"), qsTr("Restart"), qsTr("Suspend"), qsTr("Hibernate"), qsTr("Hybrid Sleep")]
        images: ["../Images/default_icon.jpg", "../Images/shutdown.png", "../Images/restart.png", "../Images/sleep.png", "../Images/hibernate.png", "../Images/hybrid_sleep.png"]
        enableds: [null, sddm.canPowerOff, sddm.canReboot, sddm.canSuspend, sddm.canHibernate, sddm.canHybridSleep]
        // enableds: [null, true, true, true, true, true]
        funcs: [
            undefined, 
            function() { buttonSound.stop();buttonSound.play();sddm.powerOff() },
            function() { buttonSound.stop();buttonSound.play();sddm.reboot() },
            function() { buttonSound.stop();buttonSound.play();sddm.suspend() },
            function() { buttonSound.stop();buttonSound.play();sddm.hibernate() },
            function() { buttonSound.stop();buttonSound.play();sddm.hybridSleep() }
        ]

        menuX: optionsButton.x
        menuY: bottomTab.y - 1 * config.Scale


        fontFamily: pixelFont.name

        menuWidth: 100 * config.Scale

    }

    // 下拉列表放在根层级，撑满屏幕
    Widgets.PixelDropdown {
        id: sessionMenu
        anchors.fill: parent

        menuX: sessionButton.x
        menuY: bottomTab.y - 1 * config.Scale

        items: sessionModel
        fontFamily: pixelFont.name

        textProvider: function(index, model) {
            return model.name
        }

        onItemSelected: function(index, model) {
            curSessionIndex = index
            curSessionName = model.name
            buttonSound.stop()
            buttonSound.play()
        }
    }

    Component.onCompleted: {
        if(config.PlayBGM === "true" /*注意config.PlayBGM实际上是string*/) bgm.play()
        else bgm.stop()
    }

    Timer {
        id: delayLogin_debug
        interval: 1000
        repeat: false
        onTriggered: {
            loginFailure()
        }
    }

    function loginSuccess() {
        bgm.stop()
        welcome.play()
        infoText.text = qsTr("Login Success!")
        infoText.color = "#28cc28"
        loginRect.enabled = true
        sessionMenuTrigger.enabled = true
        console.log("Login succeeded")
    }

    function loginFailure() {
        failed.play()
        infoText.text = qsTr("Login Failure!")
        infoText.color = "#cc2828"
        loginRect.enabled = true
        sessionMenuTrigger.enabled = true
        console.log("Login failed")
    }

    Connections {
        target: sddm

        function onLoginSucceeded() {
            loginSuccess()
        }

        function onLoginFailed() {
            loginFailure()
        }
    }
}