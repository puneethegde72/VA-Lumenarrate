import AVFoundation
// stretch in.wav out.wav rate : changes pace without changing pitch, writes 48 kHz mono float
func go() {
let a = CommandLine.arguments
let f = try! AVAudioFile(forReading: URL(fileURLWithPath: a[1]))
let rate = Float(a[3])!
let eng = AVAudioEngine(), pl = AVAudioPlayerNode(), tp = AVAudioUnitTimePitch()
tp.rate = rate; tp.overlap = 16
let fmt = AVAudioFormat(standardFormatWithSampleRate: 48000, channels: 1)!
eng.attach(pl); eng.attach(tp)
eng.connect(pl, to: tp, format: f.processingFormat)
eng.connect(tp, to: eng.mainMixerNode, format: f.processingFormat)
try! eng.enableManualRenderingMode(.offline, format: fmt, maximumFrameCount: 4096)
try! eng.start(); pl.scheduleFile(f, at: nil); pl.play()
let total = Int(Double(f.length) / f.processingFormat.sampleRate / Double(rate) * 48000) + 4800
let out = try! AVAudioFile(forWriting: URL(fileURLWithPath: a[2]), settings: [AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 48000, AVNumberOfChannelsKey: 1, AVLinearPCMBitDepthKey: 32, AVLinearPCMIsFloatKey: true])
let b = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: 4096)!
var n = 0
while n < total {
    let c = AVAudioFrameCount(min(4096, total - n))
    guard try! eng.renderOffline(c, to: b) == .success else { break }
    try! out.write(from: b); n += Int(b.frameLength)
}
}
go()
