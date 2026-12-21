import QtQuick
import Quickshell

ShellRoot {
  id: root
  property var view
  property int step: 0

  Item { id: host; width: 1000; height: 700 }

  function findItem(item, name) {
    if (item.objectName === name) return item
    var kids = item.childObjects ? item.childObjects() : item.children
    for (var i = 0; i < kids.length; i++) {
      var found = findItem(kids[i], name)
      if (found) return found
    }
    return null
  }

  function check(condition, message) {
    if (!condition) throw new Error(message)
  }

  Timer {
    interval: 150
    repeat: true
    running: true
    onTriggered: {
      try {
        if (root.step === 0) {
          var component = Qt.createComponent("file://" + Quickshell.env("OMARCHY_PATH") + "/shell/plugins/lock/LockView.qml")
          check(component.status === Component.Ready, component.errorString())
          root.view = component.createObject(host, {width: 1000, height: 700, backgroundPath: "/still.png", loadBackground: false})
          check(root.view !== null, component.errorString())
          var time = findItem(root.view, "lockTime")
          check(time !== null, "lock clock exists")
          check(/^\d\d:\d\d$/.test(time.text), "lock clock shows HH:mm, got " + time.text)
          var notice = findItem(root.view, "failedAttemptsNotice")
          check(notice !== null, "failed attempts notice exists")
          check(!notice.visible, "failed attempts notice hidden at zero")
          root.view.failedAttempts = 3
          check(notice.visible, "failed attempts notice shows after failures")
          check(notice.text.indexOf("3") >= 0, "failed attempts notice shows the count, got " + notice.text)
          // Animated setup: the still stays the background, the theme's
          // staged clip arrives separately as videoPath.
          root.view.videoPath = "/video.mp4"
          root.view.loadBackground = true
        } else if (root.step === 1) {
          var wallpaper = findItem(root.view, "lockWallpaper")
          check(wallpaper.path === "/still.png", "the still frame remains the poster, got " + wallpaper.path)
          var output = findItem(root.view, "lockVideoOutput")
          check(output !== null, "lock video output exists")
          check(output.visible, "video output is visible for a video wallpaper")
          root.view.loadBackground = false
        } else {
          var output2 = findItem(root.view, "lockVideoOutput")
          check(output2 !== null && !output2.visible, "unlock hides/releases the video output")
          console.log("LOCK_CLOCK_VIDEO_TEST_PASS")
          Qt.quit()
        }
        root.step++
      } catch (error) {
        console.error("LOCK_CLOCK_VIDEO_TEST_FAIL: " + error)
        Qt.quit()
      }
    }
  }
}
