import AppKit

func check(_ condition: @autoclosure () -> Bool, _ message: String) {
    guard condition() else { fatalError(message) }
}

let origin = NSPoint(x: 500, y: 500)
let expected: [(IdleAction, Double, Double)] = [
    (.sway, 1, 1), (.tailWave, 1, 1), (.turn, 1, 1), (.roll, 1, 1),
    (.jump, 1.9, 1.3), (.bubbles, 1.2, 1.1), (.sleep, 1, 1), (.flutter, 1, 1)]
check(IdleAction.allCases.count == expected.count, "Only the eight selected actions belong in the pool")
for (action, amplitude, speed) in expected {
    check(action.amplitude == amplitude && action.speed == speed, "Parameters match the approved preview")
    check(abs(action.duration - 4 / speed) < 0.000001, "Speed changes the approved four-second cycle")
}
var life = WhaleLife(seed: 41)
life.advance(point: origin, at: 0, scrolling: false)
life.advance(point: origin, at: 2.99, scrolling: false)
check(life.idleAction == nil, "Idle must wait three seconds")
life.advance(point: origin, at: 3, scrolling: false)
check(life.idleAction != nil, "Idle starts after three seconds")
var seen: Set<IdleAction> = []
var previous: IdleAction?
var started = -Double.infinity
var count = 0
for tick in 90...18000 {
    let time = Double(tick) / 30
    life.advance(point: origin, at: time, scrolling: false)
    if let action = life.idleAction, life.idleStarted != started {
        check(action != previous, "Adjacent idle actions must differ")
        started = life.idleStarted
        seen.insert(action)
        count += 1
        let delay = life.nextIdle - life.idleStarted - action.duration
        check((8...15).contains(delay), "Idle delay must stay in 8–15 seconds")
        previous = action
    }
    let pose = life.pose(at: time)
    check(pose.blink >= 0 && pose.blink <= 1, "Blink stays bounded")
    check(abs(pose.bob) < 30 && abs(pose.tail) <= 11.01, "Selected motion stays within the animation margin")
    check([pose.mirror, pose.angle, pose.phase, pose.bob, pose.stretchX, pose.stretchY].allSatisfy { $0.isFinite }, "Animation geometry stays finite")
}
check(seen.count == IdleAction.allCases.count && count > 20, "All eight actions must be reachable")
func start(_ action: IdleAction) -> WhaleLife {
    for seed in 1...1000 {
        var model = WhaleLife(seed: UInt64(seed))
        model.advance(point: origin, at: 0, scrolling: false)
        model.advance(point: origin, at: 3, scrolling: false)
        if model.idleAction == action { return model }
    }
    fatalError("Missing action seed")
}
var samples: [IdleAction: [WhalePose]] = [:]
for action in IdleAction.allCases {
    var model = start(action)
    var poses: [WhalePose] = []
    for frame in 0...Int(ceil(action.duration * 120)) {
        let time = 3 + Double(frame) / 120
        model.advance(point: origin, at: time, scrolling: false)
        poses.append(model.pose(at: time))
    }
    samples[action] = poses
    model.advance(point: origin, at: 3 + action.duration + 0.01, scrolling: false)
    check(model.idleAction == nil, "Action ends at its selected speed")
    // Input must settle every action, including an active turn or roll.
    for interruptedBy in ["move", "click", "scroll"] {
        var interrupted = start(action)
        for frame in 1...60 { interrupted.advance(point: origin, at: 3 + Double(frame) / 60, scrolling: false) }
        interrupted.noteInput(at: 4)
        for frame in 1...24 {
            let point = interruptedBy == "move" ? NSPoint(x: 500 + frame * 2, y: 500) : origin
            interrupted.advance(point: point, at: 4 + Double(frame) / 60, scrolling: interruptedBy == "scroll")
        }
        check(interrupted.idleAction == nil, "Every input interrupts \(action.name)")
        let settled = interrupted.pose(at: 4.4)
        check(settled.sleep == 0 && settled.splash == 0 && settled.bubbles == 0, "Idle decorations clear on interruption")
    }
}
check(samples[.sway]!.map { abs($0.angle) }.max()! > 19.5, "Sway reaches the approved visible angle")
check(samples[.tailWave]!.map { $0.tail }.max()! > 10.9, "Tail greeting stays visibly stronger than cruise")
check(samples[.turn]!.map { $0.mirror }.min()! < -0.99, "Turn looks to the other side")
check(samples[.turn]!.last!.mirror > 0.99, "Turn returns to the original side")
var rotation = 0.0
let angles = samples[.roll]!.map { $0.angle }
for pair in zip(angles, angles.dropFirst()) {
    let difference = (pair.1 - pair.0) * .pi / 180
    rotation += atan2(sin(difference), cos(difference)) * 180 / .pi
}
check(abs(rotation + 360) < 1, "Roll completes one continuous revolution")
check(samples[.jump]!.map { $0.bob }.max()! > 28, "Jump uses the selected 1.9 amplitude")
check(abs(samples[.bubbles]![120].bubblePhase - 1.1 * 0.42) < 0.000001, "Bubble timing uses the selected 1.1 speed")
check(abs(samples[.bubbles]![120].bubbles - 1.2) < 0.000001, "Bubble size uses the selected 1.2 amplitude")
check(samples[.sleep]!.map { $0.blink }.max()! > 0.97 && samples[.sleep]!.map { $0.sleep }.max()! > 0.99, "Sleep closes the eye and shows its symbol")
check(samples[.flutter]!.map { $0.splash }.max()! > 0.99 && samples[.flutter]!.map { $0.tail }.max()! > 7.9, "Flutter shows water and a strong tail beat")
let interruptedAt = 600.01
life.advance(point: NSPoint(x: 510, y: 500), at: interruptedAt, scrolling: false)
for frame in 1...15 {
    life.advance(point: NSPoint(x: 510 + frame, y: 500), at: interruptedAt + Double(frame) / 60, scrolling: false)
}
check(life.idleAction == nil, "Movement must exit idle smoothly")
var interrupted = WhaleLife(seed: 9)
interrupted.advance(point: origin, at: 0, scrolling: false)
interrupted.advance(point: origin, at: 3, scrolling: false)
check(interrupted.idleAction != nil, "Interruption test starts with an active action")
interrupted.noteInput(at: 3.1)
for frame in 0...18 {
    interrupted.advance(point: origin, at: 3.1 + Double(frame) / 60, scrolling: false)
}
check(interrupted.idleAction == nil, "Click interrupts an active idle action without movement")

var moving = WhaleLife(seed: 1)
moving.advance(point: origin, at: 0, scrolling: false)
for frame in 1...60 {
    moving.advance(point: NSPoint(x: 500 - frame * 3, y: 500), at: Double(frame) / 60, scrolling: false)
}
check(moving.facing > 0.95 && moving.speed > 100, "Left movement faces left and cruises")
let leftFacing = moving.facing
moving.advance(point: NSPoint(x: 325, y: 500), at: 1 + 1.0 / 60, scrolling: false)
check(moving.facing < leftFacing && moving.facing > -0.95, "Reversal must not snap")
for frame in 2...60 {
    moving.advance(point: NSPoint(x: 320 + frame * 5, y: 500), at: 1 + Double(frame) / 60, scrolling: false)
}
check(moving.facing < -0.95, "Right movement faces right")
for frame in 1...60 {
    moving.advance(point: NSPoint(x: 620, y: 500 + frame * 3), at: 2 + Double(frame) / 60, scrolling: false)
}
check(moving.pitch > 30, "Upward movement pitches the right-facing head up")
for frame in 1...60 {
    moving.advance(point: NSPoint(x: 620, y: 680 - frame * 3), at: 3 + Double(frame) / 60, scrolling: false)
}
check(moving.pitch < -30, "Downward movement pitches the head down")
for frame in 1...60 {
    moving.advance(point: NSPoint(x: 620, y: 500), at: 4 + Double(frame) / 60, scrolling: false)
}
check(moving.speed < 1 && abs(moving.pitch) < 1, "Stopping smoothly reduces speed and pitch")
check(moving.idleAction == nil, "Stopping does not trigger immediate idle")
moving.noteInput(at: 5)
moving.advance(point: NSPoint(x: 620, y: 500), at: 8, scrolling: true)
check(moving.idleAction == nil, "Scroll animation outranks idle")
moving.noteInput(at: 8)
moving.advance(point: NSPoint(x: 620, y: 500), at: 10.99, scrolling: false)
check(moving.idleAction == nil, "Click or scroll resets the idle timer")
moving.advance(point: NSPoint(x: 620, y: 500), at: 11, scrolling: false)
check(moving.idleAction != nil, "Idle resumes after the last input")
print("PASS: eight approved actions and parameters, full roll, visible motion, bounded geometry, 3s entry, 8–15s schedule, all-action interruption, smooth turning, vertical pitch, stopping, scroll priority")

let captainActions: [(CaptainIdle, CaptainSprite, Double)] = [
    (.scope, .scope, 3.8), (.map, .map, 4), (.gull, .gull, 3.3), (.anchor, .anchor, 3.8),
    (.flag, .flag, 3), (.tea, .tea, 3.6), (.swell, .helm, 2.4), (.sleep, .sleep, 4.2)
]
var captain = CaptainLife(seed: 41)
captain.advance(point: origin, at: 0, scrolling: false)
captain.advance(point: origin, at: 2.999, scrolling: false)
check(captain.idleAction == nil, "Captain waits three seconds")
var captainSeen = Set<CaptainIdle>()
var lastCaptainAction: CaptainIdle?
var nextStart = 3.0
for _ in 0..<80 {
    captain.advance(point: origin, at: nextStart, scrolling: false)
    guard let action = captain.idleAction, let entry = captainActions.first(where: { $0.0 == action }) else {
        fatalError("An approved idle action starts at its scheduled time")
    }
    check(action != lastCaptainAction && action.duration == entry.2, "Captain idle timing and no adjacent repeats")
    let middle = nextStart + action.duration / 2
    captain.advance(point: origin, at: middle, scrolling: false)
    let pose = captain.pose(at: middle, swimming: Swimming())
    check(pose.sprite == entry.1, "Approved artwork for each idle action")
    if action == .swell { check(pose.bob > 12 && pose.wake > 0.79, "Boat clears the crest") }
    for input in ["click", "wheel", "move"] {
        var interrupted = captain
        let now = middle + 0.01
        if input != "move" { interrupted.noteInput(at: now) }
        let point = input == "move" ? NSPoint(x: origin.x + 3, y: origin.y) : origin
        interrupted.advance(point: point, at: now, scrolling: input == "wheel")
        let sailing = interrupted.pose(at: now, swimming: Swimming())
        check(sailing.sprite == .helm && abs(sailing.bob) < 2, "Captain immediately leaves every idle pose on input")
    }
    captainSeen.insert(action)
    lastCaptainAction = action
    let end = nextStart + action.duration + 0.001
    captain.advance(point: origin, at: end, scrolling: false)
    check(captain.idleAction == nil, "Captain idle ends at its own duration")
    nextStart = captain.nextIdle
    check((8...15).contains(nextStart - end + 0.001), "Captain delay follows the action")
}
check(captainSeen == Set(CaptainIdle.allCases) && captainSeen.count == 8, "All eight approved boat idles are reachable")

for dx in [-6.0, 6.0] {
    var helm = CaptainLife(seed: 4)
    for frame in 0...60 {
        helm.advance(point: NSPoint(x: 500 + dx * Double(frame), y: 500), at: Double(frame) / 60, scrolling: false)
    }
    let cruise = helm.pose(at: 1, swimming: Swimming())
    check(cruise.mirror * dx < 0 && cruise.wake > 0.4, "Bow faces movement and wake follows the stern")
    for natural in [true, false] {
        for direction in [-1.0, 1.0] {
            var wheel = Swimming()
            for frame in 0...20 {
                let t = 1 + Double(frame) / 60
                wheel.push(deltaY: (natural ? 1 : -1) * direction * 16, inverted: natural, at: t)
                wheel.advance(to: t)
            }
            let boat = helm.pose(at: 1.34, swimming: wheel)
            let target = direction > 0 ? -24.0 : 18.0
            check(abs(boat.angle - target) < 1 && boat.bob * direction > 5 && boat.wake > 0.9,
                  "Up lifts and down lowers the bow under both scroll settings and facings")
            for frame in 21...180 { wheel.advance(to: 1 + Double(frame) / 60) }
            check(!wheel.isActive, "Wheel effort settles")
        }
    }
}
print("PASS: eight captain idles, approved durations and artwork, interruption, cruising and both wheel directions on both headings")

var cat = WhiteCatLife(seed: 41)
cat.advance(point: origin, at: 0, scrolling: false)
cat.advance(point: origin, at: 2.99, scrolling: false)
check(cat.idleAction == nil, "Cat waits three seconds")
var catSeen = Set<WhiteCatIdle>()
var lastCatAction: WhiteCatIdle?
var catStart = 3.0
for _ in 0..<80 {
    cat.advance(point: origin, at: catStart, scrolling: false)
    guard let action = cat.idleAction else { fatalError("Cat idle must start") }
    check(action != lastCatAction, "Cat must not repeat adjacent actions")
    for frame in 0...120 {
        let t = catStart + action.duration * Double(frame) / 120
        let pose = cat.pose(at: t, swimming: Swimming())
        check([pose.mirror, pose.angle, pose.bob, pose.stretchX, pose.stretchY, pose.blend].allSatisfy { $0.isFinite }, "Cat geometry must stay finite")
        check((0...1).contains(pose.blend) && abs(pose.bob) < 6, "Cat stays inside its animation margin")
    }
    let middle = catStart + action.duration / 2
    let pose = cat.pose(at: middle, swimming: Swimming())
    check(pose.sprite.rawValue == action.rawValue + 4 && pose.blend == 1, "Each cat idle uses its approved key pose")
    for input in ["click", "wheel", "move"] {
        var interrupted = cat
        let now = middle + 0.01
        if input != "move" { interrupted.noteInput(at: now) }
        interrupted.advance(point: input == "move" ? NSPoint(x: 504, y: 500) : origin,
                            at: now, scrolling: input == "wheel")
        check(interrupted.pose(at: now, swimming: Swimming()).sprite == .rest, "Every input interrupts cat idle immediately")
    }
    catSeen.insert(action); lastCatAction = action
    cat.advance(point: origin, at: catStart + action.duration + 0.001, scrolling: false)
    check(cat.idleAction == nil, "Cat idle finishes")
    check((8...15).contains(cat.nextIdle - catStart - action.duration), "Cat waits 8–15 seconds after an action")
    catStart = cat.nextIdle
}
check(catSeen.count == 8, "All eight cat idles are reachable")
for dx in [-5.0, 5.0] {
    var walking = WhiteCatLife(seed: 9)
    for frame in 0...60 {
        walking.advance(point: NSPoint(x: 500 + dx * Double(frame), y: 500), at: Double(frame) / 60, scrolling: false)
    }
    let pose = walking.pose(at: 1, swimming: Swimming())
    check(pose.mirror * dx < 0 && pose.stride > 0.6, "Cat faces movement and steps its paws")
    for natural in [true, false] {
        for direction in [-1.0, 1.0] {
            var wheel = Swimming()
            wheel.push(deltaY: (natural ? 1 : -1) * direction * 16, inverted: natural, at: 1)
            let scroll = walking.pose(at: 1, swimming: wheel)
            check(scroll.sprite == (direction > 0 ? .up : .down) && scroll.bob * direction > 0 && scroll.stride == 0,
                  "Cat scroll outranks walking and preserves up/down under both system settings")
        }
    }
}
print("PASS: eight cat idles, scheduling, all-input interruption, bounded geometry, walking and both scroll mappings/headings")

var bindings = ModifierBindings()
check(bindings.keys == [1, 2, 4], "Existing modifier defaults stay intact")
check(bindings.effect(for: [.control, .capsLock, .function]) == .highlighter, "Caps Lock and Fn do not affect matching")
check(bindings.effect(for: [.control, .shift]) == .none, "Unbound combinations do not fall back to a single key")
check(bindings.set(9, for: .highlighter), "Control + Shift can be assigned")
check(bindings.effect(for: [.control, .shift]) == .highlighter && bindings.effect(for: .control) == .none,
      "Custom combination replaces the old trigger")
let previousBindings = bindings.keys
check(!bindings.set(9, for: .laser) && bindings.keys == previousBindings, "Duplicate bindings leave settings unchanged")
check(bindings.set(0, for: .laser) && bindings.effect(for: .option) == .none, "Unbinding disables the effect")
for invalid in [[], [1, 1, 4], [1, 2, 16], [-1, 2, 4]] {
    check(ModifierBindings(stored: invalid).keys == [1, 2, 4], "Invalid stored bindings recover to defaults")
}
for mask in 1...15 {
    var single = ModifierBindings(stored: [0, 0, 0])
    check(single.set(mask, for: .spotlight), "Every supported combination can be assigned")
    for candidate in 0...15 {
        let flags = ModifierChord.flags.enumerated().reduce(NSEvent.ModifierFlags()) {
            candidate & (1 << $1.offset) == 0 ? $0 : $0.union($1.element)
        }
        check(single.effect(for: flags) == (mask == candidate ? .spotlight : .none), "Only the complete configured chord matches")
    }
}
print("PASS: all 15 modifier combinations, defaults, unbinding, duplicate rejection and invalid-data recovery")

var hamster = HamsterLife(seed: 17)
hamster.advance(point: origin, at: 0, scrolling: false)
hamster.advance(point: origin, at: 2.99, scrolling: false)
check(hamster.idleAction == nil, "Hamster waits three seconds")
var hamsterSeen = Set<HamsterIdle>()
var lastHamster: HamsterIdle?
var hamsterStart = 3.0
for _ in 0..<80 {
    hamster.advance(point: origin, at: hamsterStart, scrolling: false)
    guard let action = hamster.idleAction else { fatalError("Hamster idle must start") }
    check(action != lastHamster, "Hamster idles do not repeat consecutively")
    for frame in 0...120 {
        let now = hamsterStart + action.duration * Double(frame) / 120
        let pose = hamster.pose(at: now, swimming: Swimming())
        check([pose.mirror, pose.angle, pose.bob, pose.stretchX, pose.stretchY, pose.blend].allSatisfy(\.isFinite), "Hamster geometry remains finite")
        check((0...1).contains(pose.blend) && abs(pose.bob) <= 5 && pose.stretchX > 0 && pose.stretchY > 0, "Hamster stays in its motion bounds")
    }
    let middle = hamsterStart + action.duration / 2
    let pose = hamster.pose(at: middle, swimming: Swimming())
    check(pose.sprite.rawValue == action.rawValue + 4 && pose.blend == 1, "Each idle selects its dedicated artwork")
    for input in ["click", "wheel", "move"] {
        var interrupted = hamster
        if input != "move" { interrupted.noteInput(at: middle + 0.01) }
        interrupted.advance(point: input == "move" ? NSPoint(x: 504, y: 500) : origin, at: middle + 0.01, scrolling: input == "wheel")
        check(interrupted.pose(at: middle + 0.01, swimming: Swimming()).sprite == .rest, "Any input interrupts the hamster idle")
    }
    hamsterSeen.insert(action); lastHamster = action
    hamster.advance(point: origin, at: hamsterStart + action.duration + 0.001, scrolling: false)
    check(hamster.idleAction == nil && (8...15).contains(hamster.nextIdle - hamsterStart - action.duration), "Hamster finishes and waits 8–15 seconds")
    hamsterStart = hamster.nextIdle
}
check(hamsterSeen.count == 8, "All eight hamster idles are reachable")
for dx in [-5.0, 5.0] {
    var walking = HamsterLife(seed: 6)
    for frame in 0...60 {
        walking.advance(point: NSPoint(x: 500 + dx * Double(frame), y: 500), at: Double(frame) / 60, scrolling: false)
    }
    let pose = walking.pose(at: 1, swimming: Swimming())
    check(pose.mirror * dx < 0 && pose.stride > 0.6, "Hamster turns and walks with the pointer")
    for natural in [true, false] {
        for direction in [-1.0, 1.0] {
            var wheel = Swimming()
            wheel.push(deltaY: (natural ? 1 : -1) * direction * 16, inverted: natural, at: 1)
            let scroll = walking.pose(at: 1, swimming: wheel)
            check(scroll.sprite == (direction > 0 ? .up : .down) && scroll.bob * direction > 0 && scroll.stride == 0,
                  "Distinct up/down hamster actions override walking under both scrolling settings")
        }
    }
}
print("PASS: eight hamster idles, timing, interruption, walking and both wheel directions/headings")
