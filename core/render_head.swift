import AVFoundation
import AppKit
import Metal
import MetalPerformanceShaders
import simd
let W=1920,H=1080,FPS=30,DUR0=1e6
// the frame in pixels, for drawing that must fit a wide or a tall video
var frameW=Double(W),frameH=Double(H),midX=Double(W)/2,midY=Double(H)/2
struct U{var t:Float=0,sub:Float=0,jx:Float=0,jy:Float=0,glow:Float=0,wP:Float=0,birth:Float=0,morph:Float=0,lon:Float=0,relief:Float=0,yaw:Float=0,zoom:Float=1,wE:Float=0,rad:Float=0,wS:Float=0,dist:Float=10,inc:Float=0,az:Float=0,roll:Float=0,wG:Float=0,gs:Float=1,wStar:Float=0,tr:Float=0,trp:Float=0,flash:Float=0,fade:Float=1,partK:Float=0.1,seed:Float=0,fov:Float=2.5,look:Float=0,u1:Float=1,u2:Float=0}
struct Y{var wPg:Float=0,pgTilt:Float=0,pgRot:Float=0,pgYaw:Float=0,pgX:Float=0,pgY:Float=0,pgZ:Float=2.4,pgW:Float=0.75,pgH:Float=1,pgU:Float=0.75,pgV:Float=1,lx:Float=0,ly:Float=0,lz:Float=1,lI:Float=1,pgKind:Float=1,wLs:Float=0,lsG:Float=0,lsX:Float=0,lsY:Float=0,lsR:Float=0.1,sx:Float=0,sy:Float=0,sr:Float=0.1,sw:Float=0,sTemp:Float=0,wWv:Float=0,wHl:Float=0,hlKind:Float=0,hlX:Float=0,hlF:Float=0,wSn:Float=0,wCa:Float=0,caI:Float=1,cx:Float=0,cy:Float=0,cs:Float=1,fs:Float=1,sb:Float=1,sea:Float=0,s2x:Float=0,s2y:Float=0,s2r:Float=0.1,s2w:Float=0,s2T:Float=0,s2b:Float=1,red:Float=0,red2:Float=0,lump:Float=0,lump2:Float=0,spin:Float=0,spin2:Float=0,elW:Float=0,elR:Float=0.6,elJ:Float=0.2,twist:Float=0,nvW:Float=0,nvR:Float=0.1,duW:Float=0,duR:Float=0.5,clW:Float=0,clR:Float=0.6,clT:Float=0,clC:Float=0,hsW:Float=0,pzW:Float=0,pzT:Float=0,ex1:Float=0,fbW:Float=0,fbX:Float=0,fbY:Float=0,fbS:Float=1,fwW:Float=0,fwX:Float=0,fwY:Float=0,fwR:Float=0.3}
struct Sent{let p:Int,k:Int,a:Double,b:Double}
let rows=try! String(contentsOfFile:"sent.txt",encoding:.utf8).split(separator:"\n").map{$0.split(separator:" ").map(String.init)}
let sents=rows.filter{$0[0] != "end"}.map{Sent(p:Int($0[0])!,k:Int($0[1])!,a:Double($0[2])!,b:Double($0[3])!)}
let partDur=Double(rows.last![2])!
func sentence(_ p:Int,_ k:Int)->Sent{if let s=sents.first(where:{$0.p==p&&$0.k==k}){return s};print("There is no sentence \(p)/\(k) in this part. See: lumen.py list");exit(1)}
func A(_ p:Int,_ k:Int=0)->Double{sentence(p,k).a}
func B(_ p:Int,_ k:Int)->Double{sentence(p,k).b}
func E(_ p:Int)->Double{sents.last{$0.p==p}!.b}
struct X{var d1x:Float=0,d1y:Float=0,d1r:Float=0,d1w:Float=0,d2x:Float=0,d2y:Float=0,d2r:Float=0,d2w:Float=0,wSw:Float=0,swP:Float=0,swR:Float=0,wGr:Float=0,grDepth:Float=0,grAmp:Float=0,grTc:Float=0,grT:Float=0,tilt:Float=0,yaw:Float=0,cam:Float=5,wFo:Float=0,foT:Float=0,wOr:Float=0,orT:Float=0,wGa:Float=0,gaS:Float=1,gaA:Float=0,gaTilt:Float=0,wDf:Float=0,dfTr:Float=0,dfTrp:Float=0,dfRed:Float=0,rim:Float=1}
// timing.txt holds "design actual" pairs so the picture can follow a recorded voice
let anchors:[(Double,Double)]={guard let s=try? String(contentsOfFile:"timing.txt",encoding:.utf8) else{return[(0,0),(DUR0,DUR0)]};return s.split(separator:"\n").map{let p=$0.split(separator:" ").map{Double($0)!};return(p[0],p[1])}}()
let DUR=partDur
func design(_ t:Double)->Double{for i in 1..<anchors.count where t<=anchors[i].1{let a=anchors[i-1],b=anchors[i];return a.0+(t-a.1)/(b.1-a.1)*(b.0-a.0)};return anchors.last!.0}
let dev=MTLCreateSystemDefaultDevice()!,q=dev.makeCommandQueue()!
let lib:MTLLibrary;do{lib=try dev.makeLibrary(source:String(contentsOfFile:"shaders.metal",encoding:.utf8),options:nil)}catch{print("shader error:",error);exit(1)}
func pso(_ n:String)->MTLComputePipelineState{try! dev.makeComputePipelineState(function:lib.makeFunction(name:n)!)}
func rps(_ v:String,_ f:String)->MTLRenderPipelineState{let d=MTLRenderPipelineDescriptor();d.vertexFunction=lib.makeFunction(name:v);d.fragmentFunction=lib.makeFunction(name:f);let a=d.colorAttachments[0]!;a.pixelFormat = .rgba16Float;a.isBlendingEnabled=true;a.sourceRGBBlendFactor = .one;a.destinationRGBBlendFactor = .one;return try! dev.makeRenderPipelineState(descriptor:d)}
let pScene=pso("scene"),pComp=pso("comp"),pPart=rps("pv","pf"),pStar=rps("sv","sf"),pGrid=rps("gv","lf"),pSw=rps("swv","lf"),pFo=rps("fov","lf"),pOr=rps("orv","lf"),pOh=rps("orh","qf"),pGa=rps("gav","lf"),pDf=rps("dfv","qf"),pLs=rps("lsv","qf"),pSn=rps("snv","snf"),pEl=rps("elv","qf"),pCl=rps("clv","qf")
func tex(_ w:Int,_ h:Int,_ f:MTLPixelFormat)->MTLTexture{let d=MTLTextureDescriptor.texture2DDescriptor(pixelFormat:f,width:w,height:h,mipmapped:false);d.usage=[.shaderRead,.shaderWrite,.renderTarget];return dev.makeTexture(descriptor:d)!}
let srgb=CGColorSpace(name:CGColorSpace.sRGB)!
func ctx(_ w:Int,_ h:Int)->CGContext{CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:srgb,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!}
// source picture
let ic=ctx(1438,838);if let im=NSImage(contentsOfFile:"image.jpg")?.cgImage(forProposedRect:nil,context:nil,hints:nil){ic.draw(im,in:CGRect(x:0,y:0,width:1438,height:838))}else{let g=CGGradient(colorsSpace:srgb,colors:[CGColor(srgbRed:1,green:0.80,blue:0.45,alpha:1),CGColor(srgbRed:0.95,green:0.42,blue:0.10,alpha:1),CGColor(srgbRed:0,green:0,blue:0,alpha:1)] as CFArray,locations:[0,0.45,1])!;ic.drawRadialGradient(g,startCenter:CGPoint(x:719,y:419),startRadius:0,endCenter:CGPoint(x:719,y:419),endRadius:400,options:[.drawsAfterEndLocation])}
let eht8=tex(1438,838,.rgba8Unorm);eht8.replace(region:MTLRegionMake2D(0,0,1438,838),mipmapLevel:0,withBytes:ic.data!,bytesPerRow:1438*4)
// simplified coastlines drawn by hand (lon,lat)
let land:[[(Double,Double)]]=[
[(-168,66),(-156,71),(-128,70),(-110,68),(-95,72),(-82,70),(-94,60),(-88,57),(-82,55),(-79,52),(-79,58),(-77,62),(-70,61),(-64,59),(-56,53),(-60,47),(-65,44),(-70,42),(-75,37),(-81,31),(-80,26),(-83,29),(-90,30),(-97,27),(-97,21),(-91,18),(-87,21),(-88,16),(-83,14),(-82,9),(-78,8),(-85,10),(-92,14),(-100,17),(-106,22),(-112,30),(-110,23),(-115,30),(-121,35),(-124,41),(-124,48),(-132,55),(-145,60),(-152,59),(-162,55),(-158,59),(-166,62),(-162,64)],
[(-44,60),(-52,65),(-55,70),(-68,76),(-60,82),(-30,83),(-18,78),(-22,71),(-38,66)],[(-62,66),(-72,71),(-85,74),(-78,69),(-68,63)],[(-78,76),(-90,80),(-65,83),(-75,79)],
[(-78,8),(-72,12),(-62,10),(-51,4),(-44,-2),(-35,-6),(-39,-14),(-41,-22),(-48,-27),(-54,-34),(-58,-38),(-65,-43),(-69,-52),(-74,-52),(-73,-40),(-71,-30),(-70,-18),(-77,-12),(-81,-5),(-79,1)],
[(-6,35),(10,37),(11,33),(20,31),(32,31),(35,27),(38,19),(43,12),(51,12),(46,2),(40,-5),(40,-15),(35,-21),(32,-28),(26,-34),(18,-34),(14,-23),(12,-15),(13,-6),(9,1),(8,4),(-2,5),(-8,4),(-13,8),(-17,14),(-16,22),(-10,30)],[(49,-12),(50,-16),(47,-25),(44,-23),(44,-17)],
[(-9,37),(-9,43),(-2,44),(-5,48),(2,51),(8,54),(9,57),(12,54),(20,55),(23,59),(30,60),(22,61),(25,65),(18,61),(16,56),(11,59),(5,60),(12,66),(20,70),(30,70),(41,67),(60,69),(70,73),(82,73),(104,78),(113,74),(140,72),(160,70),(180,69),(178,63),(163,60),(163,56),(157,51),(156,58),(143,59),(136,54),(141,49),(131,43),(127,39),(129,35),(126,35),(125,40),(118,39),(122,37),(119,35),(122,31),(120,26),(114,22),(108,21),(109,13),(105,9),(100,13),(103,2),(99,8),(98,16),(94,17),(91,22),(86,20),(80,15),(78,8),(74,15),(72,21),(67,25),(57,26),(50,30),(52,25),(59,22),(52,16),(43,13),(39,21),(35,28),(34,31),(36,36),(28,37),(27,41),(41,41),(39,47),(31,46),(28,43),(23,40),(23,37),(19,42),(13,45),(18,40),(16,38),(12,42),(8,44),(3,43),(0,39),(-5,36)],
[(-5,50),(1,51),(0,53),(-2,56),(-3,58.5),(-6,57),(-3,54),(-5,52)],[(-10,52),(-6,52),(-6,55),(-9,54)],[(-24,65),(-18,66.5),(-14,65),(-19,63.4)],
[(130,32),(135,34),(140,35),(142,39),(141,41),(139,38),(133,35.5)],[(140,42),(145,43),(142,45.5)],[(120,23),(121,22),(122,25),(121,25)],[(95,5),(104,-2),(106,-6),(101,-3)],[(105,-6),(114,-7),(114,-8.5),(106,-7.5)],[(109,1),(117,7),(119,5),(116,-4),(110,-3)],[(120,1),(125,1),(121,-5),(119,-3)],[(120,18),(122,18),(124,12),(126,7),(122,8),(120,14)],[(131,-1),(141,-3),(150,-10),(143,-9),(138,-8),(133,-4)],
[(114,-22),(122,-17),(129,-15),(136,-12),(136,-15),(140,-17),(142,-11),(146,-19),(153,-26),(150,-37),(140,-38),(131,-31),(118,-35),(115,-33)],[(173,-35),(178,-38),(175,-41),(173,-39)],[(172,-41),(174,-42),(168,-46.5),(167,-45)]]
func isLand(_ x:Double,_ y:Double)->Bool{if y < -72{return true};for p in land{var c=false;var j=p.count-1;for i in 0..<p.count{let a=p[i],b=p[j];if (a.1>y) != (b.1>y) && x<(b.0-a.0)*(y-a.1)/(b.1-a.1)+a.0{c.toggle()};j=i};if c{return true}};return false}
func sph(_ lon:Double,_ lat:Double)->SIMD3<Float>{let a=lon*Double.pi/180,b=lat*Double.pi/180;return SIMD3(Float(cos(b)*sin(a)),Float(sin(b)),Float(cos(b)*cos(a)))}
var seed:UInt64=42;func rnd()->Float{seed=seed &* 6364136223846793005 &+ 1442695040888963407;return Float((seed>>33)&0xffffff)/16777216}
var dots=[SIMD3<Float>]();let ND=26000
for i in 0..<ND{let y=1-2*(Double(i)+0.5)/Double(ND);let lat=asin(y)*180/Double.pi;let lon=(Double(i)*137.50776405).truncatingRemainder(dividingBy:360)-180;if isLand(lon,lat){dots.append(sph(lon,lat))}}
struct P{var a:SIMD4<Float>,b:SIMD4<Float>,c:SIMD4<Float>}
let NP=480_000;var ps=[P]();ps.reserveCapacity(NP);let ib=ic.data!.assumingMemoryBound(to:UInt8.self)
while ps.count<NP{let x=rnd()*1438,y=rnd()*838;let o=(Int(y)*1438+Int(x))*4;let r=Float(ib[o])/255-0.04,g=Float(ib[o+1])/255-0.016,b=Float(ib[o+2])/255-0.012;let l=max(0,0.5*r+0.4*g+0.1*b);if l<0.012||rnd()>pow(l,0.55){continue}
 let k=pow(l,0.45);let d=dots[Int(rnd()*Float(dots.count))%dots.count]+SIMD3(rnd()-0.5,rnd()-0.5,rnd()-0.5)*0.004
 ps.append(P(a:SIMD4(d,rnd()),b:SIMD4((x-722)*1.3352/540,-(y-385)*1.3352/540,l,rnd()),c:SIMD4(max(r,0)*k,max(g,0)*k*0.8,max(b,0)*k*0.7,rnd())))}
let pbuf=dev.makeBuffer(bytes:ps,length:NP*MemoryLayout<P>.stride,options:.storageModeShared)!
// timing
func ss(_ a:Double,_ b:Double,_ x:Double)->Double{let t=min(max((x-a)/(b-a),0),1);return t*t*(3-2*t)}
func lin(_ a:Double,_ b:Double,_ x:Double)->Double{min(max((x-a)/(b-a),0),1)}
func pulse(_ a:Double,_ d:Double,_ x:Double)->Double{x<a ? 0:exp(-(x-a)/d)}
func font(_ n:String,_ s:CGFloat)->NSFont{let f=NSFont(name:"AvenirNext-"+n,size:s)!;return NSFont(descriptor:f.fontDescriptor.addingAttributes([.featureSettings:[[NSFontDescriptor.FeatureKey.typeIdentifier:kNumberSpacingType,NSFontDescriptor.FeatureKey.selectorIdentifier:kMonospacedNumbersSelector]]]),size:s)!}
enum Al{case l,c,r}
func txt(_ s:String,_ size:CGFloat,_ w:String,_ x:Double,_ y:Double,_ al:Al,_ a:Double,kern:Double=0.5,col:NSColor=NSColor(srgbRed:1,green:0.965,blue:0.91,alpha:1)){if a<=0.003{return}
 let sh=NSShadow();sh.shadowColor=NSColor(white:0,alpha:0.75*a);sh.shadowBlurRadius=14
 let t=NSAttributedString(string:s,attributes:[.font:font(w,size),.kern:kern,.foregroundColor:col.withAlphaComponent(a),.shadow:sh]);let q=t.size();t.draw(at:NSPoint(x:al == .l ? x:al == .c ? x-(q.width-kern)/2:x-q.width,y:y))}
func env(_ a:Double,_ b:Double,_ t:Double)->Double{ss(a,a+0.45,t)*(1-ss(b-0.4,b,t))}
func rise(_ a:Double,_ t:Double)->Double{(1-(1-pow(1-lin(a,a+0.7,t),3)))*(-34)}
func seg(_ a:Double,_ b:Double,_ t:Double,_ i:Double=0.35,_ o:Double=0.35)->Double{ss(a,a+i,t)*(1-ss(b-o,b,t))}
let amber=NSColor(srgbRed:1,green:0.62,blue:0.22,alpha:1)
