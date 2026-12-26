import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    readonly property int barLength: 5
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical

    Layout.minimumWidth: vertical ? 0 : barLength
    Layout.preferredWidth: vertical ? 0 : barLength
    Layout.maximumWidth: vertical ? Infinity : barLength
    Layout.fillWidth: vertical
    Layout.minimumHeight: vertical ? barLength : 0
    Layout.preferredHeight: vertical ? barLength : 0
    Layout.maximumHeight: vertical ? barLength : Infinity
    Layout.fillHeight: !vertical

    preferredRepresentation: fullRepresentation
    toolTipMainText: Plasmoid.configuration.minimizeAll ? "Minimize All Windows" : "Show Desktop"
    toolTipSubText: ""

    Plasma5Support.DataSource {
        id: executor
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => disconnectSource(source)
    }

    // Triggered by the widget's own keyboard shortcut ("Activate widget")
    Plasmoid.onActivated: toggle()

    // Loaded only when chosen, so Show Desktop mode does not track windows
    Loader {
        id: minimizeAll
        active: Plasmoid.configuration.minimizeAll
        source: "MinimizeAll.qml"
    }

    function toggle() {
        if (minimizeAll.item) {
            minimizeAll.item.toggle()
            return
        }
        // Also the fallback if MinimizeAll.qml fails to load, so a click always does something
        executor.connectSource("busctl --user call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component invokeShortcut s 'Show Desktop'")
    }

    fullRepresentation: Item {
        implicitWidth: root.vertical ? Kirigami.Units.gridUnit * 2 : root.barLength
        implicitHeight: root.vertical ? root.barLength : Kirigami.Units.gridUnit * 2
        Layout.minimumWidth: root.vertical ? 0 : root.barLength
        Layout.preferredWidth: root.vertical ? 0 : root.barLength
        Layout.maximumWidth: root.vertical ? Infinity : root.barLength
        Layout.fillWidth: root.vertical
        Layout.minimumHeight: root.vertical ? root.barLength : 0
        Layout.preferredHeight: root.vertical ? root.barLength : 0
        Layout.maximumHeight: root.vertical ? root.barLength : Infinity
        Layout.fillHeight: !root.vertical

        Rectangle {
            anchors.fill: parent
            color: Kirigami.Theme.highlightColor
            opacity: area.pressed ? 0.6 : (area.containsMouse ? 0.35 : 0)
        }
        // faint resting fill so the strip is visible without hover
        Rectangle {
            anchors.fill: parent
            color: Kirigami.Theme.textColor
            opacity: 0.12
        }
        // 1 px separator on the side facing the clock (start of the strip along the panel)
        Rectangle {
            width: root.vertical ? parent.width : 1
            height: root.vertical ? 1 : parent.height
            color: Kirigami.Theme.textColor
            opacity: 0.25
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.toggle()
        }
    }
}
