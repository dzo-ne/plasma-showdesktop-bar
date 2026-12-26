import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    property alias cfg_minimizeAll: minimizeAllButton.checked
    property bool cfg_minimizeAllDefault: false

    Kirigami.FormLayout {
        QQC2.RadioButton {
            Kirigami.FormData.label: "Click action:"
            text: "Show Desktop"
            checked: !minimizeAllButton.checked
        }
        QQC2.RadioButton {
            id: minimizeAllButton
            text: "Minimize all windows"
        }
    }
}
