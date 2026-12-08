// Pitch-preserving time stretch with AVAudioUnitTimePitch (offline render). rate < 1 = slower.
// usage: stretch <in.wav> <out.wav> <rate>
import AVFoundation
let a = CommandLine.arguments
let file = try AVAudioFile(forReading: URL(fileURLWithPath: a[1]))
let rate = Float(a[3])!
let fmt = file.processingFormat
let engine = AVAudioEngine(), player = AVAudioPlayerNode(), tp = AVAudioUnitTimePitch()
tp.rate = rate; tp.overlap = 16
engine.attach(player); engine.attach(tp)
engine.connect(player, to: tp, format: fmt); engine.connect(tp, to: engine.mainMixerNode, format: fmt)
try engine.enableManualRenderingMode(.offline, format: fmt, maximumFrameCount: 4096)
try engine.start(); player.scheduleFile(file, at: nil); player.play()
var out: AVAudioFile? = try AVAudioFile(forWriting: URL(fileURLWithPath: a[2]), settings: [AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: fmt.sampleRate, AVNumberOfChannelsKey: 1, AVLinearPCMBitDepthKey: 32, AVLinearPCMIsFloatKey: true], commonFormat: .pcmFormatFloat32, interleaved: false)
let buf = AVAudioPCMBuffer(pcmFormat: engine.manualRenderingFormat, frameCapacity: 4096)!
let total = AVAudioFramePosition(Double(file.length) / Double(rate)) + AVAudioFramePosition(fmt.sampleRate * 0.3)
while engine.manualRenderingSampleTime < total {
  let n = AVAudioFrameCount(min(Int64(4096), total - engine.manualRenderingSampleTime))
  let st = try engine.renderOffline(n, to: buf)
  if st == .success { try out!.write(from: buf) } else if st == .error { break }
}
out = nil
print("ok")
