// ---------- real footage: a video file in assets, drawn like a photograph. Its own sound is not used
import CoreVideo
final class Footage{let name:String,asset:AVURLAsset,comp:AVMutableVideoComposition,length:Double,step:Double
 private var rd:AVAssetReader?,o:AVAssetReaderVideoCompositionOutput?,cur:CGImage?,curT = -1.0,next:CMSampleBuffer?
 init(_ n:String){name=n;guard FileManager.default.fileExists(atPath:n) else{print("There is no clip \(n) in assets");exit(1)};asset=AVURLAsset(url:URL(fileURLWithPath:n));guard let k=asset.tracks(withMediaType:.video).first else{print("\(n) has no picture that this Mac can read");exit(1)}
  length=asset.duration.seconds;comp=AVMutableVideoComposition(propertiesOf:asset);let f=max(1,min(30,Double(k.nominalFrameRate)));step=1/f;comp.frameDuration=CMTime(value:1000,timescale:CMTimeScale(f*1000))
  comp.colorPrimaries=AVVideoColorPrimaries_ITU_R_709_2;comp.colorTransferFunction=AVVideoTransferFunction_ITU_R_709_2;comp.colorYCbCrMatrix=AVVideoYCbCrMatrix_ITU_R_709_2}
 private func open(_ t:Double){rd?.cancelReading();let r=try! AVAssetReader(asset:asset);let q=AVAssetReaderVideoCompositionOutput(videoTracks:asset.tracks(withMediaType:.video),videoSettings:[kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_32BGRA]);q.videoComposition=comp;q.alwaysCopiesSampleData=false;r.add(q)
  let a=max(0,min(t,length-step*2));r.timeRange=CMTimeRange(start:CMTime(seconds:a,preferredTimescale:6000),duration:.positiveInfinity);guard r.startReading() else{print("cannot read \(name):",r.error as Any);exit(1)};rd=r;o=q;next=q.copyNextSampleBuffer();cur=nil;curT = -1}
 private func image(_ s:CMSampleBuffer)->CGImage?{guard let b=CMSampleBufferGetImageBuffer(s) else{return nil};CVPixelBufferLockBaseAddress(b,.readOnly);defer{CVPixelBufferUnlockBaseAddress(b,.readOnly)}
  return CGContext(data:CVPixelBufferGetBaseAddress(b),width:CVPixelBufferGetWidth(b),height:CVPixelBufferGetHeight(b),bitsPerComponent:8,bytesPerRow:CVPixelBufferGetBytesPerRow(b),space:srgb,bitmapInfo:CGImageAlphaInfo.premultipliedFirst.rawValue|CGBitmapInfo.byteOrder32Little.rawValue)?.makeImage()}
 // the picture at t seconds into the clip. Past the end, the last picture stays
 func at(_ t0:Double)->CGImage?{let t=max(0,min(t0,length-step));if rd==nil||t<curT-0.001||t>max(curT,0)+2{open(t)}
  while let n=next,cur==nil||CMSampleBufferGetPresentationTimeStamp(n).seconds<=t+0.001{curT=CMSampleBufferGetPresentationTimeStamp(n).seconds;if let i=image(n){cur=i};next=o!.copyNextSampleBuffer()};return cur}}
// play a clip over the whole frame: at time t0 of the part it shows second s of the clip. speed 0.5 is slow motion; z, dx and dy frame it, as in photo()
func footage(_ f:Footage,_ s:Double,_ t0:Double,speed:Double=1,_ z:Double=1,_ dx:Double=0,_ dy:Double=0,dark:Double=0.12){guard TT>=t0-1,let im=f.at(s+max(0,TT-t0)*speed) else{return};let k=max(frameW/Double(im.width),frameH/Double(im.height))*z,w=Double(im.width)*k,h=Double(im.height)*k
 C.saveGState();C.interpolationQuality = .high;C.draw(im,in:CGRect(x:midX-w/2+dx,y:midY-h/2+dy,width:w,height:h));C.restoreGState();if dark>0{fill(CGPath(rect:CGRect(x:0,y:0,width:frameW,height:frameH),transform:nil),0x05080C,dark)}}
