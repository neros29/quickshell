import QtQuick
import Quickshell

Text {
    text: { 
        Qt.formatDateTime(clock.date, "dddd hh:mmap")
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
}
