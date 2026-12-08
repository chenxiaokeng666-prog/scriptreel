// Prints an MP4's duration and tracks, and extracts frames for a visual check (AVFoundation, built into macOS).
// usage: probe <in.mp4> <outDir> [comma,separated,times]   (default: 12 evenly spaced frames)
import AVFoundation
import ImageIO
import UniformTypeIdentifiers
let a = CommandLine.arguments
let asset = AVURLAsset(url: URL(fileURLWithPath: a[1]))
let dur = CMTimeGetSeconds(asset.duration)
print(String(format: "duration %.2fs", dur))
for t in asset.tracks { print(" track", t.mediaType.rawValue, t.naturalSize, String(format: "%.0f fps", t.nominalFrameRate), String(format: "%.0f kbps", t.estimatedDataRate / 1000)) }
if !asset.tracks.contains(where: { $0.mediaType == .audio }) { print("WARNING: no audio track") }
let times: [Double] = a.count > 3 ? a[3].split(separator: ",").map { Double($0)! } : (0..<12).map { (Double($0) + 0.5) * dur / 12 }
let g = AVAssetImageGenerator(asset: asset); g.requestedTimeToleranceBefore = .zero; g.requestedTimeToleranceAfter = .zero
for (i, s) in times.enumerated() {
  let img = try g.copyCGImage(at: CMTime(seconds: s, preferredTimescale: 600), actualTime: nil)
  let u = URL(fileURLWithPath: a[2] + "/" + String(format: "t_%02d_%.2f.png", i, s))
  let d = CGImageDestinationCreateWithURL(u as CFURL, UTType.png.identifier as CFString, 1, nil)!
  CGImageDestinationAddImage(d, img, nil); CGImageDestinationFinalize(d)
}
