import QtQuick
import org.kde.taskmanager as TaskManager

// Minimizes the windows of the current desktop and activity, and restores the ones it minimized.
// Works without KWin's "MinimizeAll" script, which is disabled by default.
Item {
    id: root

    // Persistent model indexes, so they follow their window and become invalid when it closes.
    // The active window of each click goes last, so restoring can focus the last one that is left.
    property var minimizedByUs: []

    // Not filtered by desktop here: that would invalidate the indexes when the desktop changes
    TaskManager.TasksModel {
        id: tasks
        sortMode: TaskManager.TasksModel.SortDisabled
        groupMode: TaskManager.TasksModel.GroupDisabled
    }
    TaskManager.VirtualDesktopInfo { id: desktops }
    TaskManager.ActivityInfo { id: activities }

    function role(index, name) {
        return tasks.data(index, TaskManager.AbstractTasksModel[name])
    }

    function isHere(index) {
        const onDesktops = role(index, "VirtualDesktops") || []
        const onActivities = role(index, "Activities") || []
        return (role(index, "IsOnAllVirtualDesktops") || onDesktops.length === 0 || onDesktops.includes(desktops.currentDesktop))
            && (onActivities.length === 0 || onActivities.includes(activities.currentActivity))
    }

    function toggle() {
        const open = []
        for (let row = 0; row < tasks.count; ++row) {
            const index = tasks.makeModelIndex(row)
            if (role(index, "IsWindow") && role(index, "IsMinimizable") && !role(index, "IsMinimized") && isHere(index)) {
                open.push(tasks.makePersistentModelIndex(row))
            }
        }
        if (open.length > 0) {
            minimize(open)
        } else {
            restore()
        }
    }

    function minimize(open) {
        // Windows still minimized from an earlier click stay remembered
        const earlier = minimizedByUs.filter(index => index.valid && role(index, "IsMinimized"))
        open.sort((a, b) => Number(role(a, "IsActive")) - Number(role(b, "IsActive")))
        minimizedByUs = earlier.concat(open)
        open.forEach(index => tasks.requestToggleMinimized(index))
    }

    function restore() {
        const remembered = minimizedByUs.filter(index => index.valid && role(index, "IsMinimized"))
        const here = remembered.filter(index => isHere(index))
        minimizedByUs = remembered.filter(index => !isHere(index))
        here.forEach(index => tasks.requestToggleMinimized(index))
        if (here.length > 0) {
            tasks.requestActivate(here[here.length - 1])
        }
    }
}
