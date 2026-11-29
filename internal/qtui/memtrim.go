package qtui

/*
#include <malloc.h>
*/
import "C"

import (
	"log"
	"runtime/debug"
	"time"

	"github.com/mappu/miqt/qt6/mainthread"
)

// The app sits hidden to tray for hours while sync keeps growing the Go and
// JS heaps. win.active==false (hidden or unfocused) arms a debounced sweep;
// each sweep re-arms itself while the window stays inactive. FreeOSMemory is
// the Go-heap lever (runtime.GC alone is lazy about scavenging);
// ClearComponentCache + CollectGarbage cover the QML side; malloc_trim gives
// freed C-heap pages back (glibc — every packaged target is glibc).
const (
	idleSweepDelay  = 90 * time.Second
	idleSweepRepeat = 10 * time.Minute
)

// onWindowActive records window focus and (dis)arms the idle sweep.
// Qt thread only.
func (h *Host) onWindowActive(active bool) {
	h.setState("windowActive", active)
	if active {
		h.idleSeq.Add(1)
		return
	}
	h.armIdleSweep(idleSweepDelay)
}

// armIdleSweep schedules a trim unless the window is shown again first —
// the idleSeq token makes stale timers harmless. Qt thread only.
func (h *Host) armIdleSweep(d time.Duration) {
	seq := h.idleSeq.Add(1)
	time.AfterFunc(d, func() {
		if seq != h.idleSeq.Load() {
			return
		}
		mainthread.Start(func() {
			if seq != h.idleSeq.Load() {
				return
			}
			if h.stateValue("callActive") == "true" {
				// A GC scavenge during a live call jitters the media
				// pipelines — retry on the next idle window instead.
				h.armIdleSweep(idleSweepRepeat)
				return
			}
			h.memTrimSweep()
			h.armIdleSweep(idleSweepRepeat)
		})
	})
}

// memTrimSweep returns memory to the OS. Qt thread only.
func (h *Host) memTrimSweep() {
	h.eng.ClearComponentCache()
	h.eng.CollectGarbage()
	C.malloc_trim(0)
	go debug.FreeOSMemory()
	log.Printf("qtui: idle memory trim")
}
