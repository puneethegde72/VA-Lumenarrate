import AVFoundation
import AppKit
let a=AVURLAsset(url:URL(fileURLWithPath:CommandLine.arguments[1]));let sem=DispatchSemaphore(value:0)
Task{do{let d=try await a.load(.duration).seconds;print("duration",d)
 for t in try await a.load(.tracks){let f=try await t.load(.formatDescriptions)[0];let sz=try await t.load(.naturalSize),r=try await t.load(.nominalFrameRate),b=try await t.load(.estimatedDataRate);print(t.mediaType.rawValue,f.mediaSubType,sz,r,"fps",Int(b/1000),"kbps")}
 let g=AVAssetImageGenerator(asset:a);g.requestedTimeToleranceBefore = .zero;g.requestedTimeToleranceAfter = .zero;g.maximumSize=CGSize(width:640,height:360)
 let ts=CommandLine.arguments.dropFirst(2).map{Double($0)!};let c=CGContext(data:nil,width:1920,height:((CommandLine.arguments.count-2)+2)/3*360,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue)!
 for (i,t) in ts.enumerated(){let im=try await g.image(at:CMTime(seconds:t,preferredTimescale:600)).image;c.draw(im,in:CGRect(x:(i%3)*640,y:((ts.count+2)/3-1-i/3)*360,width:640,height:360))}
 try NSBitmapImageRep(cgImage:c.makeImage()!).representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"sheet.png"))
 let rd=try AVAssetReader(asset:a);let at=try await a.loadTracks(withMediaType:.audio)[0];let o=AVAssetReaderTrackOutput(track:at,outputSettings:[AVFormatIDKey:kAudioFormatLinearPCM,AVLinearPCMBitDepthKey:32,AVLinearPCMIsFloatKey:true,AVLinearPCMIsNonInterleaved:false,AVNumberOfChannelsKey:2,AVSampleRateKey:48000]);rd.add(o);rd.startReading()
 var s=[Float]();while let b=o.copyNextSampleBuffer(){let bb=b.dataBuffer!;s+=try bb.dataBytes().withUnsafeBytes{Array($0.bindMemory(to:Float.self))}}
 print("audio peak",s.map{abs($0)}.max()!);var line="";for k in 0..<Int(d){let q=s[(k*96000)..<min((k+1)*96000,s.count)];line+=String(format:"%d:%.0f ",k,20*log10(sqrt(q.reduce(0){$0+$1*$1}/Float(q.count))+1e-6))};print("dB RMS per second",line)
 }catch{print("check error",error);exit(1)};sem.signal()}
sem.wait()
