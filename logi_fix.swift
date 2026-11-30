// logi_fix: restarts the Logi Options+ agent each time Spotlight Effects ends.
//
// Why: on Logi Options+ 2.9 (macOS 27), using Spotlight Effects leaves the keyboard
// slow and unreliable until the agent is restarted. macOS relaunches the agent by
// itself within seconds, so stopping it is the whole fix.
//
// How it knows: while Spotlight Effects shows, the agent switches on a
// pointer-movement listener (an event tap with mask 0x600003e). When that listener
// switches off, the effect has ended.
//
// Usage: logi_fix            run until stopped
//        logi_fix <minutes>  run for that long, for a trial

import AppKit
import CoreGraphics
import Foundation

setvbuf(stdout, nil, _IOLBF, 0)

let spotlightMask: CGEventMask = 0x600003e
let agentSuffix = "/logioptionsplus_agent"
let minutes = CommandLine.arguments.dropFirst().first.flatMap(Double.init)
let end = minutes.map { Date().addingTimeInterval($0 * 60) } ?? Date.distantFuture

let stamp = DateFormatter()
stamp.dateFormat = "yyyy-MM-dd HH:mm:ss"
func say(_ message: String) { print("\(stamp.string(from: Date())) \(message)") }

func path(_ pid: pid_t) -> String {
  var buffer = [CChar](repeating: 0, count: 4096)
  proc_pidpath(pid, &buffer, 4096)
  return String(cString: buffer)
}

func isAgent(_ pid: pid_t) -> Bool { path(pid).hasSuffix(agentSuffix) }

func taps() -> [CGEventTapInformation] {
  var count: UInt32 = 0
  CGGetEventTapList(0, nil, &count)
  var list = [CGEventTapInformation](repeating: CGEventTapInformation(), count: Int(count) + 8)
  CGGetEventTapList(UInt32(list.count), &list, &count)
  return Array(list.prefix(Int(count)))
}

let seen = Set(taps().map(\.tappingProcess).filter(isAgent))
say("started; Logi Options+ agent \(seen.isEmpty ? "not running" : "running")"
  + (minutes.map { ", stopping after \(Int($0)) minutes" } ?? ""))

var active: Set<pid_t> = []
while Date() < end {
  var on: Set<pid_t> = []
  for tap in taps() where tap.eventsOfInterest == spotlightMask && tap.enabled && isAgent(tap.tappingProcess) {
    on.insert(tap.tappingProcess)
  }
  for pid in on.subtracting(active) { say("Spotlight Effects on (agent \(pid))") }
  for pid in active.subtracting(on) {
    usleep(300_000)
    guard isAgent(pid) else { say("Spotlight Effects ended: agent \(pid) already gone"); continue }
    kill(pid, SIGTERM)
    usleep(1_500_000)
    if isAgent(pid) {
      kill(pid, SIGKILL)
      say("Spotlight Effects ended: agent \(pid) force-stopped")
    } else {
      say("Spotlight Effects ended: agent \(pid) stopped")
    }
  }
  active = on
  usleep(200_000)
}
say("stopped after \(Int(minutes ?? 0)) minutes")
