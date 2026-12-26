import AVFoundation
// mux out.mp4 audio.m4a part0.mp4 part1.mp4 ...
let a=CommandLine.arguments;let c=AVMutableComposition();let sem=DispatchSemaphore(value:0)
Task{do{let vt=c.addMutableTrack(withMediaType:.video,preferredTrackID:1)!,at=c.addMutableTrack(withMediaType:.audio,preferredTrackID:2)!;var t=CMTime.zero
 for p in a.dropFirst(3){let v=AVURLAsset(url:URL(fileURLWithPath:p));let k=try await v.loadTracks(withMediaType:.video)[0];let r=try await k.load(.timeRange);try vt.insertTimeRange(r,of:k,at:t);t=t+r.duration}
 let s=AVURLAsset(url:URL(fileURLWithPath:a[2]));let k=try await s.loadTracks(withMediaType:.audio)[0];let d=try await s.load(.duration);try at.insertTimeRange(CMTimeRange(start:.zero,duration:min(d,t)),of:k,at:.zero)
 let u=URL(fileURLWithPath:a[1]);try? FileManager.default.removeItem(at:u);let e=AVAssetExportSession(asset:c,presetName:AVAssetExportPresetPassthrough)!;e.shouldOptimizeForNetworkUse=true;try await e.export(to:u,as:.mp4);print("mux ok",t.seconds)}catch{print("mux error",error);exit(1)};sem.signal()}
sem.wait()
