// FT-07 S10 native input / observation helper (evidence tool, not product code). Adapted from
// ft05/run-20261017T042000Z-ir04/drivers/ir04_native.swift (windows / front / activate / cursor / ocr / locked
// unchanged). Public macOS APIs only: CGEvent posted at the HID event tap (the same path as a device),
// CGWindowList, NSRunningApplication, IOKit HIDIdleTime, Vision OCR. Every command prints one JSON line.
// New here:
//   seq JSON    a timed event list, run in this one process so that hold times are real: each event waits
//               until its offset "t" (ms after the first event) on CLOCK_UPTIME_RAW, is posted, and records
//               the actual uptime ns. Before every event after the first the cursor must still be where the
//               previous event put it (else a person moved the mouse): the list stops, every button is
//               released and "aborted" is set. Events: move / ldown / ldrag / lup / rdown / rup / mdown /
//               mdrag / mup (x y in screen points), wheel (x y lines), key (code [mods]), keydown / keyup,
//               shot (win path: screencapture -x -o -l<win> while buttons stay as they are; observation only),
//               activate (pid: NSRunningApplication activation, used to take the focus away mid-drag).
//   idle        HIDIdleTime (IOHIDSystem) and CGEventSource seconds since the last input event.
//   release     left / right / middle button up at the cursor, Shift / Cmd / Space key up (abort cleanup).
//   mono        CLOCK_UPTIME_RAW ns.   screens   NSScreen frames.
// Build: swiftc -O -o s10_native s10_native.swift
import AppKit
import CoreGraphics
import Foundation
import IOKit
import Vision

func out(_ o: Any) {
    let d = try! JSONSerialization.data(withJSONObject: o, options: [.sortedKeys])
    print(String(data: d, encoding: .utf8)!)
}

func windows(_ pid: Int32) -> [[String: Any]] {
    let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as! [[String: Any]]
    var rows: [[String: Any]] = []
    for w in list {
        guard let p = w[kCGWindowOwnerPID as String] as? Int32, p == pid else { continue }
        let b = w[kCGWindowBounds as String] as! [String: Any]
        rows.append(["id": w[kCGWindowNumber as String] as! Int, "layer": w[kCGWindowLayer as String] as! Int,
                     "name": (w[kCGWindowName as String] as? String) ?? "", "x": b["X"]!, "y": b["Y"]!,
                     "w": b["Width"]!, "h": b["Height"]!, "onscreen": (w[kCGWindowIsOnscreen as String] as? Bool) ?? false])
    }
    return rows
}

func frontPid() -> Int32 { NSWorkspace.shared.frontmostApplication?.processIdentifier ?? -1 }
func uptime() -> UInt64 { clock_gettime_nsec_np(CLOCK_UPTIME_RAW) }
func cursor() -> CGPoint { CGEvent(source: nil)!.location }

let src = CGEventSource(stateID: .hidSystemState)

func mouse(_ type: CGEventType, _ x: Double, _ y: Double, _ button: CGMouseButton = .left) -> UInt64 {
    let e = CGEvent(mouseEventSource: src, mouseType: type, mouseCursorPosition: CGPoint(x: x, y: y), mouseButton: button)!
    if [.leftMouseDown, .leftMouseUp, .rightMouseDown, .rightMouseUp, .otherMouseDown, .otherMouseUp].contains(type) {
        e.setIntegerValueField(.mouseEventClickState, value: 1)
    }
    e.post(tap: .cghidEventTap)
    return e.timestamp
}

let MODS: [String: (UInt16, CGEventFlags)] = ["shift": (56, .maskShift), "cmd": (55, .maskCommand)]

func keyEvent(_ code: UInt16, _ down: Bool, _ flags: CGEventFlags) -> UInt64 {
    let e = CGEvent(keyboardEventSource: src, virtualKey: code, keyDown: down)!
    e.flags = flags
    e.post(tap: .cghidEventTap)
    return e.timestamp
}

// A key press as a keyboard does it: modifier keys down first, the key down / up, modifiers up.
func key(_ code: UInt16, _ mods: [String]) -> UInt64 {
    var flags: CGEventFlags = []
    for m in mods {
        let (c, f) = MODS[m]!
        flags.insert(f)
        _ = keyEvent(c, true, flags)
        usleep(30_000)
    }
    let ts = keyEvent(code, true, flags)
    usleep(40_000)
    _ = keyEvent(code, false, flags)
    for m in mods.reversed() {
        usleep(20_000)
        let (c, f) = MODS[m]!
        flags.remove(f)
        _ = keyEvent(c, false, flags)
    }
    return ts
}

func hidIdle() -> Double {
    let svc = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOHIDSystem"))
    defer { IOObjectRelease(svc) }
    guard svc != 0, let v = IORegistryEntryCreateCFProperty(svc, "HIDIdleTime" as CFString, kCFAllocatorDefault, 0)?
        .takeRetainedValue() as? NSNumber else { return -1 }
    return v.doubleValue / 1e9
}

func releaseAll() -> [String: Any] {
    let p = cursor()
    _ = mouse(.leftMouseUp, p.x, p.y)
    _ = mouse(.rightMouseUp, p.x, p.y, .right)
    _ = mouse(.otherMouseUp, p.x, p.y, .center)
    for c: UInt16 in [49, 56, 55] { _ = keyEvent(c, false, []) }
    return ["released_at": [p.x, p.y]]
}

func seq(_ json: String) -> [String: Any] {
    let evs = try! JSONSerialization.jsonObject(with: json.data(using: .utf8)!) as! [[String: Any]]
    var rows: [[String: Any]] = []
    var last: CGPoint? = nil
    var t0: UInt64 = 0
    for (i, ev) in evs.enumerated() {
        let kind = ev["ev"] as! String
        let t = (ev["t"] as? Double) ?? 0
        if i > 0 {
            let due = t0 + UInt64(t * 1e6)
            while uptime() < due { usleep(500) }
            let c = cursor()
            if let l = last, abs(c.x - l.x) > 1.5 || abs(c.y - l.y) > 1.5 {
                return ["aborted": "cursor moved by someone else before event \(i): at [\(c.x), \(c.y)], expected [\(l.x), \(l.y)]",
                        "events": rows, "release": releaseAll()]
            }
        }
        let x = (ev["x"] as? Double) ?? 0, y = (ev["y"] as? Double) ?? 0
        let before = uptime()
        if i == 0 { t0 = before }
        var ts: UInt64 = 0
        switch kind {
        case "move": ts = mouse(.mouseMoved, x, y)
        case "ldown": ts = mouse(.leftMouseDown, x, y)
        case "ldrag": ts = mouse(.leftMouseDragged, x, y)
        case "lup": ts = mouse(.leftMouseUp, x, y)
        case "rdown": ts = mouse(.rightMouseDown, x, y, .right)
        case "rup": ts = mouse(.rightMouseUp, x, y, .right)
        case "mdown": ts = mouse(.otherMouseDown, x, y, .center)
        case "mdrag": ts = mouse(.otherMouseDragged, x, y, .center)
        case "mup": ts = mouse(.otherMouseUp, x, y, .center)
        case "wheel":
            let e = CGEvent(scrollWheelEvent2Source: src, units: .line, wheelCount: 1,
                            wheel1: Int32(ev["lines"] as! Int), wheel2: 0, wheel3: 0)!
            e.location = CGPoint(x: x, y: y)
            e.post(tap: .cghidEventTap)
            ts = e.timestamp
        case "key": ts = key(UInt16(ev["code"] as! Int), (ev["mods"] as? [String]) ?? [])
        case "keydown": ts = keyEvent(UInt16(ev["code"] as! Int), true, [])
        case "keyup": ts = keyEvent(UInt16(ev["code"] as! Int), false, [])
        case "shot":
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            p.arguments = ["-x", "-o", "-l\(ev["win"] as! Int)", ev["path"] as! String]
            try! p.run()
            p.waitUntilExit()
        case "activate":
            _ = NSRunningApplication(processIdentifier: Int32(ev["pid"] as! Int))?.activate(options: [])
        default: return ["aborted": "unknown event \(kind)", "events": rows, "release": releaseAll()]
        }
        if kind.hasPrefix("key") || ["wheel", "shot", "activate"].contains(kind) {
            if last == nil { last = cursor() }
        } else {
            last = CGPoint(x: x, y: y)
        }
        rows.append(["i": i, "ev": kind, "x": x, "y": y, "t_plan_ms": t, "uptime_ns": before,
                     "t_actual_ms": Double(before - t0) / 1e6, "cg_timestamp": ts,
                     "done_ms": Double(uptime() - t0) / 1e6])
        usleep(8_000)
    }
    let c = cursor()
    return ["events": rows, "cursor_end": [c.x, c.y]]
}

func ocr(_ path: String) -> [[String: Any]] {
    let img = NSImage(contentsOfFile: path)!
    var rect = CGRect(origin: .zero, size: img.size)
    let cg = img.cgImage(forProposedRect: &rect, context: nil, hints: nil)!
    let W = Double(cg.width), H = Double(cg.height)
    let req = VNRecognizeTextRequest()
    req.recognitionLevel = .accurate
    req.recognitionLanguages = ["zh-Hans", "en-US"]
    req.usesLanguageCorrection = false
    try! VNImageRequestHandler(cgImage: cg, options: [:]).perform([req])
    var rows: [[String: Any]] = []
    for r in req.results ?? [] {
        guard let c = r.topCandidates(1).first else { continue }
        let b = r.boundingBox
        rows.append(["text": c.string, "conf": Double(c.confidence),
                     "x": b.minX * W, "y": (1 - b.maxY) * H, "w": b.width * W, "h": b.height * H])
    }
    return rows
}

let a = CommandLine.arguments
switch a[1] {
case "windows": out(windows(Int32(a[2])!))
case "front": out(["pid": Int(frontPid())])
case "activate":
    let ok = NSRunningApplication(processIdentifier: Int32(a[2])!)?.activate(options: [.activateAllWindows]) ?? false
    usleep(300_000)
    out(["activated": ok, "front": Int(frontPid())])
case "cursor": let p = cursor(); out(["x": p.x, "y": p.y])
case "seq": out(seq(a[2]))
case "release": out(releaseAll())
case "idle":
    let any = CGEventType(rawValue: ~0)!
    out(["hid_idle_s": hidIdle(),
         "cg_hid_any_s": CGEventSource.secondsSinceLastEventType(.hidSystemState, eventType: any),
         "cg_session_any_s": CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: any),
         "uptime_ns": uptime()])
case "mono": out(["uptime_ns": uptime()])
case "screens":
    out(NSScreen.screens.map { s in ["x": s.frame.minX, "y": s.frame.minY, "w": s.frame.width, "h": s.frame.height,
                                     "scale": s.backingScaleFactor] })
case "ocr": out(ocr(a[2]))
case "locked":
    let s = CGSessionCopyCurrentDictionary() as? [String: Any] ?? [:]
    out(["locked": (s["CGSSessionScreenIsLocked"] as? Bool) ?? false, "onConsole": (s["kCGSSessionOnConsoleKey"] as? Bool) ?? false,
         "user": (s["kCGSSessionUserNameKey"] as? String) ?? ""])
default: fatalError("unknown command")
}
