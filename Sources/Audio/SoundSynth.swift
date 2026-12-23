import Foundation

enum SoundEffect: CaseIterable, Hashable {
    case flow
    case growth
    case pulse
    case buy
    case move
    case surge
    case send
    case unlock
    case island
    case travel
}

/// Computes every sound, so there are no audio files. `SOUNDS` in Web/index.html holds the same recipes.
enum SoundSynth {
    static let sampleRate = 44_100.0

    private enum Wave {
        case sine
        case triangle
        case noise
    }

    /// `start` and `end` are pitches in hertz, or brightness from 0 to 1 for noise.
    /// `decay` is the time after which about a third of the volume is left.
    private struct Layer {
        let wave: Wave
        let start: Double
        let end: Double
        var delay = 0.0
        let seconds: Double
        let decay: Double
        let level: Double
    }

    static func samples(for effect: SoundEffect) -> [Float] {
        switch effect {
        case .flow:
            render([
                Layer(wave: .sine, start: 880, end: 880, seconds: 0.16, decay: 0.05, level: 1),
                Layer(wave: .sine, start: 1760, end: 1760, seconds: 0.09, decay: 0.025, level: 0.3)
            ], peak: 0.07)
        case .growth:
            render([
                Layer(wave: .sine, start: 587.33, end: 587.33, seconds: 0.3, decay: 0.09, level: 1),
                Layer(wave: .sine, start: 880, end: 880, delay: 0.05, seconds: 0.25, decay: 0.08, level: 0.6)
            ], peak: 0.11)
        case .pulse:
            render([
                Layer(wave: .sine, start: 110, end: 220, seconds: 0.5, decay: 0.18, level: 1),
                Layer(wave: .noise, start: 0.5, end: 0.08, seconds: 0.35, decay: 0.1, level: 0.6),
                Layer(wave: .sine, start: 659.25, end: 659.25, delay: 0.04, seconds: 0.4, decay: 0.13, level: 0.5)
            ], peak: 0.24)
        case .buy:
            render([
                Layer(wave: .triangle, start: 440, end: 660, seconds: 0.09, decay: 0.035, level: 1),
                Layer(wave: .sine, start: 990, end: 990, delay: 0.04, seconds: 0.14, decay: 0.04, level: 0.6)
            ], peak: 0.2)
        case .move:
            render([
                Layer(wave: .sine, start: 420, end: 700, seconds: 0.14, decay: 0.06, level: 1),
                Layer(wave: .noise, start: 0.6, end: 0.6, seconds: 0.03, decay: 0.01, level: 0.2)
            ], peak: 0.2)
        case .surge:
            render([
                Layer(wave: .sine, start: 440, end: 880, seconds: 0.3, decay: 0.12, level: 1),
                Layer(wave: .sine, start: 1108.73, end: 1108.73, delay: 0.12, seconds: 0.3, decay: 0.1, level: 0.6),
                Layer(wave: .sine, start: 1318.51, end: 1318.51, delay: 0.2, seconds: 0.35, decay: 0.12, level: 0.6)
            ], peak: 0.28)
        case .send:
            render([
                Layer(wave: .sine, start: 330, end: 990, seconds: 0.7, decay: 0.4, level: 1),
                Layer(wave: .noise, start: 0.2, end: 0.7, seconds: 0.6, decay: 0.3, level: 0.3)
            ], peak: 0.22)
        case .unlock:
            render([
                Layer(wave: .sine, start: 523.25, end: 523.25, seconds: 0.3, decay: 0.1, level: 1),
                Layer(wave: .sine, start: 659.25, end: 659.25, delay: 0.09, seconds: 0.3, decay: 0.1, level: 1),
                Layer(wave: .sine, start: 783.99, end: 783.99, delay: 0.18, seconds: 0.45, decay: 0.16, level: 1)
            ], peak: 0.28)
        case .island:
            render([
                Layer(wave: .sine, start: 392, end: 392, seconds: 0.9, decay: 0.35, level: 1),
                Layer(wave: .sine, start: 493.88, end: 493.88, delay: 0.07, seconds: 0.9, decay: 0.35, level: 0.9),
                Layer(wave: .sine, start: 587.33, end: 587.33, delay: 0.14, seconds: 0.9, decay: 0.35, level: 0.9),
                Layer(wave: .sine, start: 783.99, end: 783.99, delay: 0.21, seconds: 1, decay: 0.4, level: 0.9)
            ], peak: 0.34)
        case .travel:
            render([
                Layer(wave: .sine, start: 196, end: 392, seconds: 1.2, decay: 0.6, level: 1),
                Layer(wave: .noise, start: 0.1, end: 0.5, seconds: 1, decay: 0.5, level: 0.4),
                Layer(wave: .sine, start: 587.33, end: 587.33, delay: 0.5, seconds: 1, decay: 0.4, level: 0.7),
                Layer(wave: .sine, start: 783.99, end: 783.99, delay: 0.65, seconds: 1.1, decay: 0.45, level: 0.7)
            ], peak: 0.36)
        }
    }

    private static func render(_ layers: [Layer], peak: Double) -> [Float] {
        let total = layers.map { $0.delay + $0.seconds }.max() ?? 0
        var mix = [Double](repeating: 0, count: Int(total * sampleRate))
        for layer in layers { add(layer, to: &mix) }
        let loudest = mix.reduce(0) { max($0, abs($1)) }
        guard loudest > 0 else { return [] }
        return mix.map { Float($0 / loudest * peak) }
    }

    private static func add(_ layer: Layer, to mix: inout [Double]) {
        let first = Int(layer.delay * sampleRate)
        var turn = 0.0
        var smooth = 0.0
        for index in 0..<Int(layer.seconds * sampleRate) where first + index < mix.count {
            let time = Double(index) / sampleRate
            let glide = layer.start + (layer.end - layer.start) * time / layer.seconds
            let value: Double
            switch layer.wave {
            case .noise:
                smooth += (Double.random(in: -1..<1) - smooth) * glide
                value = smooth
            case .sine:
                turn = (turn + glide / sampleRate).truncatingRemainder(dividingBy: 1)
                value = sin(2 * Double.pi * turn)
            case .triangle:
                turn = (turn + glide / sampleRate).truncatingRemainder(dividingBy: 1)
                value = 4 * abs(turn - 0.5) - 1
            }
            // The short ramps at both ends avoid clicks.
            let fadeIn = min(time / 0.002, 1)
            let fadeOut = min((layer.seconds - time) / 0.006, 1)
            mix[first + index] += value * layer.level * exp(-time / layer.decay) * fadeIn * fadeOut
        }
    }
}
