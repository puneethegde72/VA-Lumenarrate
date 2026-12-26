import AVFoundation
let a=AVURLAsset(url:URL(fileURLWithPath:CommandLine.arguments[1]));let sem=DispatchSemaphore(value:0)
Task{do{let t=try await a.loadTracks(withMediaType:.video)[0];let r=try AVAssetReader(asset:a);let o=AVAssetReaderTrackOutput(track:t,outputSettings:[kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange]);o.alwaysCopiesSampleData=false;r.add(o);r.startReading();var p=[Double]();while let b=o.copyNextSampleBuffer(){if CMSampleBufferGetNumSamples(b)>0{p.append(b.presentationTimeStamp.seconds)}}
 let g=zip(p.dropFirst(),p).map{$0-$1};print("decoded frames",p.count,"last",p.last!,"irregular gaps",g.enumerated().filter{abs($0.element-1/30.0)>0.002}.map{(p[$0.offset],$0.element)})}catch{print(error)};sem.signal()};sem.wait()
