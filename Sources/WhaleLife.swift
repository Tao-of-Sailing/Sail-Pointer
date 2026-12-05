import AppKit

protocol SkinIdleAction: CaseIterable, Equatable {
    var duration: Double { get }
}

struct Swimming {
    var direction: CGFloat = 0
    var strength: Double = 0
    var lean: Double = 0
    var phase: Double = 0
    private var effort: Double = 0
    private var lastScroll = -Double.infinity
    private var lastFrame: TimeInterval?
    var isActive: Bool { strength > 0.001 || abs(lean) > 0.05 }
    @discardableResult
    mutating func push(deltaY: CGFloat, inverted: Bool, at time: TimeInterval) -> Bool {
        let wheel = inverted ? deltaY : -deltaY
        guard abs(wheel) > 0.01 else { return false }
        direction = wheel > 0 ? 1 : -1
        effort = min(1, max(strength, 0.35 + abs(Double(wheel)) / 14) + 0.08)
        strength = effort
        lastScroll = time
        if lastFrame == nil { lastFrame = time }
        return true
    }
    @discardableResult
    mutating func advance(to time: TimeInterval) -> Bool {
        let wasActive = isActive
        let dt = min(0.05, max(0, time - (lastFrame ?? time)))
        lastFrame = time
        let fade = min(1, max(0, (time - lastScroll - 0.12) / 0.65))
        strength = effort * pow(1 - fade, 2)
        lean += (-Double(direction) * 28 * strength - lean) * (1 - exp(-12 * dt))
        phase = (phase + (12 + 10 * strength) * dt).truncatingRemainder(dividingBy: 2 * .pi)
        if !isActive { strength = 0; lean = 0 }
        return wasActive || isActive
    }
}

enum IdleAction: Int, SkinIdleAction {
    case sway, tailWave, turn, roll, jump, bubbles, sleep, flutter
    var name: String {
        switch self {
        case .sway: return "左右摇摆"
        case .tailWave: return "甩尾招手"
        case .turn: return "转身回望"
        case .roll: return "整圈翻滚"
        case .jump: return "轻轻跃起"
        case .bubbles: return "大口吐泡"
        case .sleep: return "打个瞌睡"
        case .flutter: return "开心扑腾"
        }
    }
    var amplitude: Double { self == .jump ? 1.9 : self == .bubbles ? 1.2 : 1 }
    var speed: Double { self == .jump ? 1.3 : self == .bubbles ? 1.1 : 1 }
    var duration: Double { 4 / speed }
}

struct WhalePose {
    var mirror: Double = 1
    var angle: Double = 0
    var phase: Double = 0
    var tail: Double = 0
    var bob: Double = 0
    var stretchX: Double = 1
    var stretchY: Double = 1
    var blink: Double = 0
    var bubbles: Double = 0
    var bubblePhase: Double = 0
    var sleep: Double = 0
    var splash: Double = 0
    var scrollDirection: CGFloat = 0
}

typealias WhaleLife = SkinMotion<IdleAction>

struct SkinMotion<Action: SkinIdleAction> {
    private(set) var speed: Double = 0
    private(set) var facing: Double = 1
    private(set) var pitch: Double = 0
    private(set) var phase: Double = 0
    private(set) var idleAction: Action?
    private(set) var lastIdleAction: Action?
    private(set) var nextIdle: Double = 0
    private(set) var idleStarted: Double = 0
    private var idleWeight: Double = 0
    private var position: NSPoint?
    private var lastFrame: Double?
    private(set) var lastInput: Double = 0
    private var targetFacing: Double = 1
    private var randomState: UInt64

    init(seed: UInt64 = UInt64.random(in: 1...UInt64.max)) { randomState = seed }

    mutating func noteInput(at time: Double) {
        lastInput = time
        nextIdle = time + 3
    }

    private mutating func random() -> Double {
        randomState = randomState &* 6364136223846793005 &+ 1442695040888963407
        return Double(randomState >> 11) / 9007199254740992
    }

    mutating func advance(point: NSPoint, at time: Double, scrolling: Bool) {
        guard let previous = position, let frame = lastFrame else {
            position = point; lastFrame = time; noteInput(at: time)
            return
        }
        let dt = min(0.05, max(0, time - frame))
        let dx = Double(point.x - previous.x)
        let dy = Double(point.y - previous.y)
        let distance = hypot(dx, dy)
        let moving = distance >= 0.5
        let smoothing = 1 - exp(-10 * dt)
        speed += ((moving ? min(1600, distance / max(dt, 0.001)) : 0) - speed) * smoothing
        var targetPitch = 0.0
        if moving {
            if abs(dx) > 0.5 { targetFacing = dx > 0 ? -1 : 1 }
            targetPitch = -targetFacing * max(-42, min(42, atan2(dy, abs(dx)) * 180 / .pi))
        }
        facing += (targetFacing - facing) * smoothing
        pitch += (targetPitch - pitch) * smoothing
        phase = (phase + (5 + min(1, speed / 600) * 5) * dt).truncatingRemainder(dividingBy: 2 * .pi)
        if moving { noteInput(at: time) }
        let idle = !scrolling && time - lastInput >= 3
        if let action = idleAction, time - idleStarted >= action.duration { idleAction = nil }
        if idle && idleAction == nil && time >= nextIdle {
            let choices = Action.allCases.filter { $0 != lastIdleAction }
            let selected = choices[min(choices.count - 1, Int(random() * Double(choices.count)))]
            idleAction = selected
            lastIdleAction = selected
            idleStarted = time
            nextIdle = time + selected.duration + 8 + random() * 7
        }
        idleWeight += ((idle && idleAction != nil ? 1.0 : 0.0) - idleWeight) * (1 - exp(-18 * dt))
        if !idle && idleWeight < 0.01 { idleAction = nil }
        position = point
        lastFrame = time
    }
}

extension SkinMotion where Action == IdleAction {
    func pose(at time: Double) -> WhalePose {
        let cruise = min(1, speed / 600)
        var pose = WhalePose()
        pose.mirror = (facing >= 0 ? 1 : -1) * max(0.2, abs(facing))
        pose.angle = pitch
        pose.phase = phase
        pose.tail = 0.25 + cruise * 1.15
        pose.bob = sin(time * 1.8) * (0.35 + cruise * 0.5)
        pose.stretchY = 1 + sin(time * 1.8) * 0.008
        guard let action = idleAction else { return pose }
        let elapsed = max(0, time - idleStarted) * action.speed
        let progress = min(1, elapsed / 4)
        let wave = sin(2 * .pi * progress)
        let envelope = pow(sin(.pi * progress), 2)
        let amount = action.amplitude * idleWeight
        switch action {
        case .sway:
            pose.angle -= 20 * amount * wave
            pose.bob += 2 * amount * envelope
        case .tailWave:
            pose.tail += (11 * action.amplitude - pose.tail) * idleWeight
            pose.phase = -elapsed * 12
            pose.angle -= 3 * amount * wave
        case .turn:
            let mirror = 1 + (cos(.pi * envelope) - 1) * idleWeight
            pose.mirror *= (mirror >= 0 ? 1 : -1) * max(0.18, abs(mirror))
            pose.angle -= 10 * amount * wave
        case .roll:
            let angle = -2 * .pi * (progress * progress * (3 - 2 * progress))
            // Blend the shortest angle back to cruise when input interrupts a roll.
            pose.angle += atan2(sin(angle), cos(angle)) * 180 / .pi * idleWeight
            pose.bob += 5 * amount * envelope
            pose.stretchX -= 0.1 * idleWeight
            pose.stretchY -= 0.1 * idleWeight
        case .jump:
            pose.bob += 15 * amount * envelope
            pose.angle += 18 * amount * wave
        case .bubbles:
            pose.bubbles = amount
            pose.bubblePhase = elapsed * 0.42
            pose.stretchY += 0.1 * amount * wave
        case .sleep:
            pose.angle -= 15 * amount * envelope
            pose.bob -= 4 * amount * envelope
            pose.blink = 0.98 * idleWeight
            pose.sleep = idleWeight
        case .flutter:
            pose.angle -= 10 * amount * sin(progress * 10 * .pi) * envelope
            pose.tail += (8 * action.amplitude * envelope - pose.tail) * idleWeight
            pose.phase = -elapsed * 18
            pose.bob += 4 * amount * envelope
            pose.splash = envelope * idleWeight
        }
        return pose
    }
}

enum CaptainIdle: SkinIdleAction {
    case scope, map, gull, anchor, flag, tea, swell, sleep

    var duration: Double {
        switch self {
        case .scope, .anchor: return 3.8
        case .map: return 4
        case .gull: return 3.3
        case .flag: return 3
        case .tea: return 3.6
        case .swell: return 2.4
        case .sleep: return 4.2
        }
    }
}

enum CaptainSprite: Equatable {
    case helm, salute, scope, map, sleep, gull, anchor, flag, tea
}

struct CaptainPose {
    var sprite = CaptainSprite.helm
    var mirror = 1.0
    var angle = 0.0       // Rotation before mirroring. Negative raises the left-facing bow.
    var bob = 0.0
    var wake = 0.0
    var phase = 0.0

    mutating func idle(_ action: CaptainIdle, progress: Double) {
        let wave = sin(2 * .pi * progress)
        let amount = sin(.pi * progress)
        switch action {
        case .scope:
            sprite = .scope
            angle = -6 * wave
        case .map:
            sprite = .map
            bob = -1.4 * amount
            angle = 4 * amount
        case .gull:
            sprite = .gull
            angle = -8 * wave
            bob = 3.6 * amount
        case .anchor:
            sprite = .anchor
            angle = -10 * amount
            bob = -4.9 * amount
        case .flag:
            sprite = .flag
            angle = -7 * sin(6 * .pi * progress) * amount
        case .tea:
            sprite = .tea
            angle = 5 * amount
            bob = 1.7 * amount
        case .swell:
            angle = -19 * wave
            bob = 12.2 * amount * amount
            wake = 0.8 * amount
        case .sleep:
            sprite = .sleep
            angle = 7 * amount
            bob = -2 * sin(4 * .pi * progress)
        }
        if progress < 0.07 || progress > 0.95 { sprite = .helm }
    }
}

typealias CaptainLife = SkinMotion<CaptainIdle>

extension SkinMotion where Action == CaptainIdle {
    func pose(at time: Double, swimming: Swimming) -> CaptainPose {
        let facingSign = facing < 0 ? -1.0 : 1.0
        var pose = CaptainPose()
        pose.mirror = facingSign * max(0.28, abs(facing))
        pose.phase = phase / (2 * .pi)
        if swimming.isActive {
            let lean = swimming.lean / 28
            pose.angle = lean * (lean < 0 ? 24 : 18)
            pose.bob = -9.1 * lean + 2 * swimming.strength * sin(swimming.phase)
            pose.wake = swimming.strength
            pose.phase = swimming.phase / (2 * .pi)
        } else if let idleAction, time - lastInput >= 3 {
            let progress = min(1, max(0, (time - idleStarted) / idleAction.duration))
            pose.idle(idleAction, progress: progress)
        } else {
            let cruise = min(1, speed / 600)
            pose.angle = max(-14, min(14, pitch * facingSign)) + 4 * cruise * sin(phase)
            pose.bob = 1.7 * cruise * sin(phase)
            pose.wake = 0.75 * cruise
        }
        return pose
    }
}

enum WhiteCatIdle: Int, SkinIdleAction {
    case look, wave, groom, scratch, stretch, roll, chase, sleep

    var duration: Double { self == .sleep ? 4.2 : self == .roll ? 3.2 : 3.6 }
}

enum WhiteCatSprite: Int, CaseIterable {
    case rest, click, up, down, look, wave, groom, scratch, stretch, roll, chase, sleep
}

struct WhiteCatPose {
    var sprite = WhiteCatSprite.rest
    var blend = 0.0
    var mirror = 1.0
    var angle = 0.0
    var bob = 0.0
    var stretchX = 1.0
    var stretchY = 1.0
    var stride = 0.0
    var phase = 0.0

    mutating func idle(_ action: WhiteCatIdle, progress: Double) {
        let wave = sin(2 * .pi * progress)
        let amount = pow(sin(.pi * progress), 2)
        blend = min(1, progress / 0.10, (1 - progress) / 0.12)
        switch action {
        case .look:
            sprite = .look
            angle = 7 * wave
            mirror *= 1 - 0.14 * amount
        case .wave:
            sprite = .wave
            bob = 3 * sin(6 * .pi * progress) * amount
            angle = 6 * wave
        case .groom:
            sprite = .groom
            angle = 5 * sin(8 * .pi * progress) * amount
            stretchY += 0.025 * sin(8 * .pi * progress) * amount
        case .scratch:
            sprite = .scratch
            angle = 4 * sin(18 * .pi * progress) * amount
            bob = 0.8 * sin(18 * .pi * progress) * amount
        case .stretch:
            sprite = .stretch
            stretchX += 0.08 * amount
            stretchY -= 0.06 * amount
            bob = -2 * amount
        case .roll:
            sprite = .roll
            angle = -360 * progress * progress * (3 - 2 * progress)
            bob = 4 * amount
        case .chase:
            sprite = .chase
            let turn = cos(.pi * amount)
            mirror *= (turn >= 0 ? 1 : -1) * max(0.28, abs(turn))
            angle = 9 * wave
            bob = 2 * sin(4 * .pi * progress) * amount
        case .sleep:
            sprite = .sleep
            stretchY += 0.025 * sin(4 * .pi * progress) * amount
            bob = -2 * amount
        }
    }
}

typealias WhiteCatLife = SkinMotion<WhiteCatIdle>

extension SkinMotion where Action == WhiteCatIdle {
    func pose(at time: Double, swimming: Swimming) -> WhiteCatPose {
        let sign = facing < 0 ? -1.0 : 1.0
        var pose = WhiteCatPose()
        pose.mirror = sign * max(0.28, abs(facing))
        pose.phase = phase
        if swimming.isActive {
            pose.sprite = swimming.direction > 0 ? .up : .down
            pose.blend = min(1, swimming.strength * 2)
            pose.bob = Double(swimming.direction) * 5 * swimming.strength
            pose.angle = -Double(swimming.direction) * 7 * swimming.strength
            pose.stretchY += 0.035 * swimming.strength * sin(swimming.phase)
        } else if let idleAction, time - lastInput >= 3 {
            let progress = min(1, max(0, (time - idleStarted) / idleAction.duration))
            pose.idle(idleAction, progress: progress)
        } else {
            pose.stride = min(1, speed / 450)
            pose.angle = max(-10, min(10, pitch * sign)) + 2.5 * pose.stride * sin(phase)
            pose.bob = 1.4 * pose.stride * abs(sin(phase))
            pose.stretchY += 0.012 * pose.stride * cos(2 * phase)
        }
        return pose
    }
}

enum HamsterIdle: Int, SkinIdleAction {
    case wheel, cheeks, seed, sleep, curl, wave, groom, stretch
    var duration: Double { self == .sleep ? 4.6 : self == .wheel ? 4.2 : 3.6 }
}

enum HamsterSprite: Int, CaseIterable {
    case rest, click, up, down, wheel, cheeks, seed, sleep, curl, wave, groom, stretch
}

struct HamsterPose {
    var sprite = HamsterSprite.rest
    var blend = 0.0
    var mirror = 1.0
    var angle = 0.0
    var bob = 0.0
    var stretchX = 1.0
    var stretchY = 1.0
    var stride = 0.0
    var phase = 0.0

    mutating func idle(_ action: HamsterIdle, progress: Double) {
        let amount = pow(sin(.pi * progress), 2)
        let wave = sin(2 * .pi * progress)
        sprite = HamsterSprite(rawValue: action.rawValue + 4)!
        blend = min(1, progress / 0.10, (1 - progress) / 0.12)
        switch action {
        case .wheel:
            bob = 1.5 * abs(sin(20 * .pi * progress)) * amount
            angle = 2 * sin(20 * .pi * progress) * amount
            stretchY += 0.025 * sin(20 * .pi * progress) * amount
        case .cheeks:
            stretchX += 0.09 * (0.6 + 0.4 * sin(8 * .pi * progress)) * amount
            angle = 4 * wave
        case .seed:
            bob = 0.9 * sin(16 * .pi * progress) * amount
            stretchY += 0.035 * sin(16 * .pi * progress) * amount
        case .sleep:
            stretchY += 0.05 * sin(4 * .pi * progress) * amount
            bob = -2 * amount
        case .curl:
            angle = -360 * progress * progress * (3 - 2 * progress)
            bob = 4 * amount
        case .wave:
            angle = 8 * sin(6 * .pi * progress) * amount
            bob = 2 * abs(sin(6 * .pi * progress)) * amount
        case .groom:
            angle = 5 * sin(12 * .pi * progress) * amount
            stretchX += 0.025 * sin(12 * .pi * progress) * amount
        case .stretch:
            stretchY += 0.1 * amount
            stretchX -= 0.06 * amount
            bob = 3 * amount
        }
    }
}

typealias HamsterLife = SkinMotion<HamsterIdle>

extension SkinMotion where Action == HamsterIdle {
    func pose(at time: Double, swimming: Swimming) -> HamsterPose {
        let sign = facing < 0 ? -1.0 : 1.0
        var pose = HamsterPose()
        pose.mirror = sign * max(0.28, abs(facing))
        pose.phase = phase * 1.5
        if swimming.isActive {
            pose.sprite = swimming.direction > 0 ? .up : .down
            pose.blend = min(1, swimming.strength * 2)
            pose.bob = Double(swimming.direction) * 5 * swimming.strength
            pose.angle = -Double(swimming.direction) * 9 * swimming.strength
            pose.stretchY += 0.05 * swimming.strength * sin(swimming.phase)
        } else if let idleAction, time - lastInput >= 3 {
            pose.idle(idleAction, progress: min(1, max(0, (time - idleStarted) / idleAction.duration)))
        } else {
            pose.stride = min(1, speed / 420)
            pose.angle = max(-9, min(9, pitch * sign)) + 3 * pose.stride * sin(pose.phase)
            pose.bob = 1.8 * pose.stride * abs(sin(pose.phase))
            pose.stretchY += 0.025 * pose.stride * cos(2 * pose.phase)
        }
        return pose
    }
}
