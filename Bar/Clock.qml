import QtQuick
import Quickshell

Text {
    text: { 
        Qt.formatDateTime(clock.date, "dddd, MM/dd/yy h:mmap")
    }
    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
}
