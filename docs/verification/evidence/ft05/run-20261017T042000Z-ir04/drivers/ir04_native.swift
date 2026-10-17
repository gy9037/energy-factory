// FT05-IR-04 native input / observation helper (evidence tool, not product code). Public macOS APIs only:
// CoreGraphics CGEvent posted at the HID event tap for mouse / wheel / keyboard (the same path as a real
// device), CGWindowList for window bounds, NSRunningApplication for activation / frontmost, Vision OCR
// for screenshots taken with /usr/sbin/screencapture. Every command prints one JSON line.
// Build: swiftc -O -o ir04_native ir04_native.swift
import AppKit
import CoreGraphics
import Foundation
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

func mouse(_ type: CGEventType, _ x: Double, _ y: Double, _ button: CGMouseButton = .left, clicks: Int64 = 1) {
    let e = CGEvent(mouseEventSource: CGEventSource(stateID: .hidSystemState), mouseType: type,
                    mouseCursorPosition: CGPoint(x: x, y: y), mouseButton: button)!
    e.setIntegerValueField(.mouseEventClickState, value: clicks)
    e.post(tap: .cghidEventTap)
}

func key(_ code: UInt16, _ flags: CGEventFlags = []) {
    let src = CGEventSource(stateID: .hidSystemState)
    // With Cmd: press and release the Command key itself around the key (kVK_Command = 55), as a keyboard does.
    // (The first revision only set the Cmd flag on the Q events; the app did not quit on that.)
    let cmd = flags.contains(.maskCommand)
    if cmd {
        let e = CGEvent(keyboardEventSource: src, virtualKey: 55, keyDown: true)!
        e.flags = .maskCommand
        e.post(tap: .cghidEventTap)
        usleep(60_000)
    }
    for down in [true, false] {
        let e = CGEvent(keyboardEventSource: src, virtualKey: code, keyDown: down)!
        e.flags = flags
        e.post(tap: .cghidEventTap)
        usleep(40_000)
    }
    if cmd {
        usleep(20_000)
        let e = CGEvent(keyboardEventSource: src, virtualKey: 55, keyDown: false)!
        e.flags = []
        e.post(tap: .cghidEventTap)
    }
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
let d = { (i: Int) in Double(a[i])! }
switch a[1] {
case "windows": out(windows(Int32(a[2])!))
case "front": out(["pid": Int(frontPid())])
case "activate":
    let ok = NSRunningApplication(processIdentifier: Int32(a[2])!)?.activate(options: [.activateAllWindows]) ?? false
    usleep(300_000)
    out(["activated": ok, "front": Int(frontPid())])
case "cursor": let p = CGEvent(source: nil)!.location; out(["x": p.x, "y": p.y])
case "move": mouse(.mouseMoved, d(2), d(3)); out(["move": [d(2), d(3)]])
case "click":
    mouse(.mouseMoved, d(2), d(3)); usleep(80_000)
    mouse(.leftMouseDown, d(2), d(3)); usleep(60_000)
    mouse(.leftMouseUp, d(2), d(3)); out(["click": [d(2), d(3)]])
case "rclick":
    mouse(.mouseMoved, d(2), d(3)); usleep(80_000)
    mouse(.rightMouseDown, d(2), d(3), .right); usleep(60_000)
    mouse(.rightMouseUp, d(2), d(3), .right); out(["rclick": [d(2), d(3)]])
case "scroll":
    // scroll x y lines: move there, then one line-unit wheel event (positive = wheel up / away from user).
    mouse(.mouseMoved, d(2), d(3)); usleep(80_000)
    let e = CGEvent(scrollWheelEvent2Source: CGEventSource(stateID: .hidSystemState), units: .line,
                    wheelCount: 1, wheel1: Int32(a[4])!, wheel2: 0, wheel3: 0)!
    e.location = CGPoint(x: d(2), y: d(3))
    e.post(tap: .cghidEventTap)
    out(["scroll": [d(2), d(3)], "lines": Int(a[4])!])
case "key":
    // key <virtual keycode> [cmd]
    let cmd = a.count > 3 && a[3] == "cmd"
    key(UInt16(a[2])!, cmd ? [.maskCommand] : [])
    out(["key": Int(a[2])!, "cmd": cmd])
case "ocr": out(ocr(a[2]))
case "locked":
    let s = CGSessionCopyCurrentDictionary() as? [String: Any] ?? [:]
    out(["locked": (s["CGSSessionScreenIsLocked"] as? Bool) ?? false, "onConsole": (s["kCGSSessionOnConsoleKey"] as? Bool) ?? false])
default: fatalError("unknown command")
}
