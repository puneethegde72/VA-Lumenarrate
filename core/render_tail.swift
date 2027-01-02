let ehtB=tex(1438,838,.rgba16Float),hdr=tex(W,H,.rgba16Float),b1=tex(W,H,.rgba16Float),b2=tex(W,H,.rgba16Float),ov=[tex(W,H,.rgba8Unorm),tex(W,H,.rgba8Unorm)],oc=ctx(W,H),pgT=tex(1600,1600,.rgba8Unorm),pc=ctx(1600,1600)
let bl1=MPSImageGaussianBlur(device:dev,sigma:9),bl2=MPSImageGaussianBlur(device:dev,sigma:52);bl1.edgeMode = .clamp;bl2.edgeMode = .clamp
let jit:[(Float,Float)]=[(0.375,0.125),(0.875,0.375),(0.125,0.625),(0.625,0.875)]
func encode(_ real:Double,_ outs:[MTLTexture],_ cb:MTLCommandBuffer){let t=design(real)
 penTip=nil;let pk=pageFor(t);if pk>0{drawPage(pc,pk,t);pgT.replace(region:MTLRegionMake2D(0,0,1600,1600),mipmapLevel:0,withBytes:pc.data!,bytesPerRow:6400)};overlay(oc,t);ov[0].replace(region:MTLRegionMake2D(0,0,W,H),mipmapLevel:0,withBytes:oc.data!,bytesPerRow:W*4)
 let grp=MTLSize(width:16,height:16,depth:1),full=MTLSize(width:W,height:H,depth:1)
 for s in 0..<4{let td=t+Double(s)*0.5/4/Double(FPS);var (u,x,y)=frame(td);u.t=Float(td);u.sub=Float(s);u.jx=jit[s].0;u.jy=jit[s].1;u.seed=Float((t*30).rounded())*4.7+Float(s)*1.3
  let e=cb.makeComputeCommandEncoder()!;e.setComputePipelineState(pScene);e.setTexture(hdr,index:0);e.setTexture(pgT,index:1);e.setBytes(&y,length:MemoryLayout<Y>.stride,index:3);e.setBytes(&u,length:MemoryLayout<U>.stride,index:0);e.setBytes(&x,length:MemoryLayout<X>.stride,index:2);e.dispatchThreads(full,threadsPerThreadgroup:grp);e.endEncoding()
  let d=MTLRenderPassDescriptor();d.colorAttachments[0].texture=hdr;d.colorAttachments[0].loadAction = .load;d.colorAttachments[0].storeAction = .store
  do{let r=cb.makeRenderCommandEncoder(descriptor:d)!;r.setVertexBytes(&u,length:MemoryLayout<U>.stride,index:1);r.setVertexBytes(&x,length:MemoryLayout<X>.stride,index:2);r.setVertexBytes(&y,length:MemoryLayout<Y>.stride,index:3)
   if y.wLs>0{r.setRenderPipelineState(pLs);r.drawPrimitives(type:.point,vertexStart:0,vertexCount:5_200)}
   if y.wSn>0{r.setRenderPipelineState(pSn);r.drawPrimitives(type:.point,vertexStart:0,vertexCount:5_000)}
   if y.elW>0{r.setRenderPipelineState(pEl);r.drawPrimitives(type:.point,vertexStart:0,vertexCount:1500)}
   if y.clW>0{r.setRenderPipelineState(pCl);r.drawPrimitives(type:.point,vertexStart:0,vertexCount:70_000)}
   if x.wDf>0{r.setRenderPipelineState(pDf);r.drawPrimitives(type:.point,vertexStart:0,vertexCount:2600)}
   if x.wGr>0{r.setRenderPipelineState(pGrid);r.drawPrimitives(type:.line,vertexStart:0,vertexCount:97*2*240*2)}
   if x.wSw>0{r.setRenderPipelineState(pSw);r.drawPrimitives(type:.point,vertexStart:0,vertexCount:160_000)}
   if x.wFo>0{r.setRenderPipelineState(pFo);r.drawPrimitives(type:.point,vertexStart:0,vertexCount:60_000)}
   if x.wOr>0{r.setRenderPipelineState(pOr);r.drawPrimitives(type:.line,vertexStart:0,vertexCount:26*220*2);r.setRenderPipelineState(pOh);r.drawPrimitives(type:.point,vertexStart:0,vertexCount:26)}
   if x.wGa>0{r.setRenderPipelineState(pGa);r.drawPrimitives(type:.point,vertexStart:0,vertexCount:300_000)}
   if u.wStar>0{r.setRenderPipelineState(pStar);r.drawPrimitives(type:.line,vertexStart:0,vertexCount:14000)}
   if u.wP>0{r.setRenderPipelineState(pPart);r.setVertexBuffer(pbuf,offset:0,index:0);r.drawPrimitives(type:.point,vertexStart:0,vertexCount:NP)};r.endEncoding()}}
 var (u,x,_)=frame(t);u.t=Float(t);u.seed=Float((t*30).rounded());let sg=Float(0)
 if sg>0.4{let b=MPSImageGaussianBlur(device:dev,sigma:sg);b.edgeMode = .clamp;b.encode(commandBuffer:cb,sourceTexture:eht8,destinationTexture:ehtB)}
 bl1.encode(commandBuffer:cb,sourceTexture:hdr,destinationTexture:b1);bl2.encode(commandBuffer:cb,sourceTexture:hdr,destinationTexture:b2)
 for (i,o) in outs.enumerated(){let e=cb.makeComputeCommandEncoder()!;e.setComputePipelineState(pComp);for(k,x) in [o,hdr,b1,b2,sg>0.4 ? ehtB:eht8,ov[i]].enumerated(){e.setTexture(x,index:k)};e.setBytes(&u,length:MemoryLayout<U>.stride,index:0);e.setBytes(&x,length:MemoryLayout<X>.stride,index:2);e.dispatchThreads(full,threadsPerThreadgroup:grp);e.endEncoding()}}
let args=CommandLine.arguments
if args[1]=="sheet"{let ts=args.dropFirst(3).map{a->Double in let p=a.split(separator:"/");return p.count==3 ? A(Int(p[0])!,Int(p[1])!)+(B(Int(p[0])!,Int(p[1])!)-A(Int(p[0])!,Int(p[1])!))*Double(p[2])!:Double(a)!};let cols=W<H ? 6:3,cw=1920/cols,ch=cw*H/W,rows=(ts.count+cols-1)/cols;let sc=ctx(1920,rows*ch);var gpu=0.0
 for (i,t) in ts.enumerated(){let o=tex(W,H,.rgba8Unorm);let cb=q.makeCommandBuffer()!;encode(t,[o],cb);cb.commit();cb.waitUntilCompleted();if let e=cb.error{print(e)};gpu=max(gpu,cb.gpuEndTime-cb.gpuStartTime)
  let c=ctx(W,H);o.getBytes(c.data!,bytesPerRow:W*4,from:MTLRegionMake2D(0,0,W,H),mipmapLevel:0);sc.interpolationQuality = .high;sc.draw(c.makeImage()!,in:CGRect(x:(i%cols)*cw,y:(rows-1-i/cols)*ch,width:cw,height:ch))}
 try! NSBitmapImageRep(cgImage:sc.makeImage()!).representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:args[2]));print("sheet ok, slowest frame gpu",gpu,"land dots",dots.count);exit(0)}
class Out{let w:AVAssetWriter,i:AVAssetWriterInput,ad:AVAssetWriterInputPixelBufferAdaptor
 init(_ p:String){let u=URL(fileURLWithPath:p);try? FileManager.default.removeItem(at:u);w=try! AVAssetWriter(outputURL:u,fileType:.mp4)
  i=AVAssetWriterInput(mediaType:.video,outputSettings:[AVVideoCodecKey:AVVideoCodecType.h264,AVVideoWidthKey:W,AVVideoHeightKey:H,AVVideoColorPropertiesKey:[AVVideoColorPrimariesKey:AVVideoColorPrimaries_ITU_R_709_2,AVVideoTransferFunctionKey:AVVideoTransferFunction_ITU_R_709_2,AVVideoYCbCrMatrixKey:AVVideoYCbCrMatrix_ITU_R_709_2],AVVideoCompressionPropertiesKey:[AVVideoAverageBitRateKey:22_000_000,AVVideoProfileLevelKey:AVVideoProfileLevelH264HighAutoLevel]])
  ad=AVAssetWriterInputPixelBufferAdaptor(assetWriterInput:i,sourcePixelBufferAttributes:[kCVPixelBufferPixelFormatTypeKey as String:kCVPixelFormatType_32BGRA,kCVPixelBufferWidthKey as String:W,kCVPixelBufferHeightKey as String:H,kCVPixelBufferMetalCompatibilityKey as String:true]);w.add(i);w.startWriting();w.startSession(atSourceTime:.zero)}}
let outs=[Out(args[2])];var cache:CVMetalTextureCache?;CVMetalTextureCacheCreate(nil,nil,dev,nil,&cache)
let N=Int(DUR*Double(FPS)),t0=Date();let part=Int(args[3])!,of=Int(args[4])!;let f0=N*part/of,f1=N*(part+1)/of
for f in f0..<f1{autoreleasepool{var pbs=[CVPixelBuffer](),cts=[CVMetalTexture]();for o in outs{while !o.i.isReadyForMoreMediaData{usleep(300)};var pb:CVPixelBuffer?;CVPixelBufferPoolCreatePixelBuffer(nil,o.ad.pixelBufferPool!,&pb);var ct:CVMetalTexture?;CVMetalTextureCacheCreateTextureFromImage(nil,cache!,pb!,[kCVMetalTextureUsage as String:MTLTextureUsage([.shaderWrite,.shaderRead]).rawValue] as CFDictionary,.bgra8Unorm,W,H,0,&ct);pbs.append(pb!);cts.append(ct!)}
 let cb=q.makeCommandBuffer()!;encode(Double(f)/Double(FPS),cts.map{CVMetalTextureGetTexture($0)!},cb);cb.commit();cb.waitUntilCompleted();if let e=cb.error{print("GPU error",f,e);exit(1)}
 for (o,p) in zip(outs,pbs){if !o.ad.append(p,withPresentationTime:CMTime(value:CMTimeValue(f-f0),timescale:CMTimeScale(FPS))){print("append failed",o.w.error as Any);exit(1)}}}}
let g=DispatchGroup();for o in outs{o.i.markAsFinished();g.enter();o.w.finishWriting{g.leave()}};g.wait();print("video",outs.map{$0.w.status.rawValue},"frames",f1-f0,"secs",Date().timeIntervalSince(t0))
