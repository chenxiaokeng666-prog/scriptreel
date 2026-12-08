// Encodes a folder of JPEG frames + a WAV into an H.264/AAC MP4 with AVFoundation (built into macOS).
// usage: encode <framesDir> <audio.wav> <out.mp4> [fps=30] [videoBitrate=14000000]
import AVFoundation
import CoreImage
import ImageIO

let args = CommandLine.arguments
let framesDir = URL(fileURLWithPath: args[1]), audioURL = URL(fileURLWithPath: args[2]), outURL = URL(fileURLWithPath: args[3])
let fps = Int32(args.count > 4 ? Int(args[4])! : 30)
let W = 1920, H = 1080

let frames = try FileManager.default.contentsOfDirectory(atPath: framesDir.path).filter { $0.hasPrefix("f_") && $0.hasSuffix(".jpg") }.sorted()
try? FileManager.default.removeItem(at: outURL)
let writer = try AVAssetWriter(outputURL: outURL, fileType: .mp4)

let vIn = AVAssetWriterInput(mediaType: .video, outputSettings: [
  AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: W, AVVideoHeightKey: H,
  AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: (args.count > 5 ? Int(args[5])! : 14_000_000), AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel,
                                    AVVideoExpectedSourceFrameRateKey: fps, AVVideoMaxKeyFrameIntervalKey: Int(fps) * 2],
  AVVideoColorPropertiesKey: [AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2, AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2, AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2]])
vIn.expectsMediaDataInRealTime = false
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: vIn, sourcePixelBufferAttributes: [
  kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA, kCVPixelBufferWidthKey as String: W, kCVPixelBufferHeightKey as String: H])
writer.add(vIn)

let asset = AVURLAsset(url: audioURL)
let aTrack = asset.tracks(withMediaType: .audio).first!
let reader = try AVAssetReader(asset: asset)
let aOut = AVAssetReaderTrackOutput(track: aTrack, outputSettings: [AVFormatIDKey: kAudioFormatLinearPCM, AVLinearPCMBitDepthKey: 16,
  AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false, AVLinearPCMIsNonInterleaved: false, AVSampleRateKey: 48000, AVNumberOfChannelsKey: 2])
reader.add(aOut)
let aIn = AVAssetWriterInput(mediaType: .audio, outputSettings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 48000,
  AVNumberOfChannelsKey: 2, AVEncoderBitRateKey: 192_000])
aIn.expectsMediaDataInRealTime = false
writer.add(aIn)

writer.startWriting(); reader.startReading(); writer.startSession(atSourceTime: .zero)
let ctx = CIContext(options: [.workingColorSpace: CGColorSpace(name: CGColorSpace.sRGB)!])
let group = DispatchGroup()

group.enter()
var idx = 0
vIn.requestMediaDataWhenReady(on: DispatchQueue(label: "v")) {
  while vIn.isReadyForMoreMediaData {
    if idx >= frames.count { vIn.markAsFinished(); group.leave(); return }
    autoreleasepool {
      let url = framesDir.appendingPathComponent(frames[idx])
      let src = CGImageSourceCreateWithURL(url as CFURL, nil)!
      let img = CGImageSourceCreateImageAtIndex(src, 0, nil)!
      var pb: CVPixelBuffer?
      CVPixelBufferPoolCreatePixelBuffer(nil, adaptor.pixelBufferPool!, &pb)
      ctx.render(CIImage(cgImage: img), to: pb!, bounds: CGRect(x: 0, y: 0, width: W, height: H), colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!)
      adaptor.append(pb!, withPresentationTime: CMTime(value: CMTimeValue(idx), timescale: fps))
    }
    idx += 1
  }
}
group.enter()
aIn.requestMediaDataWhenReady(on: DispatchQueue(label: "a")) {
  while aIn.isReadyForMoreMediaData {
    if let sb = aOut.copyNextSampleBuffer() { aIn.append(sb) } else { aIn.markAsFinished(); group.leave(); return }
  }
}
group.wait()
let sem = DispatchSemaphore(value: 0)
writer.finishWriting { sem.signal() }
sem.wait()
if writer.status != .completed { print("FAILED:", writer.error ?? "unknown"); exit(1) }
print("wrote \(outURL.path): \(frames.count) frames @ \(fps) fps")
