// ---------- the documentary look: near-black pictures, moonlit edges, glowing lines, big gold words, real photographs
// a smooth line through points, cut into equal steps
struct Spine{var p:[Pt]=[],n:[Pt]=[],at:[Double]=[],len=0.0
 init(_ k:[Pt],_ N:Int=170){var d=[Pt]();for i in 0..<k.count-1{let a=k[max(0,i-1)],b=k[i],c=k[i+1],e=k[min(k.count-1,i+2)];for j in 0..<24{let u=Double(j)/24,u2=u*u,u3=u2*u;func f(_ q:(Pt)->Double)->Double{0.5*(2*q(b)+(q(c)-q(a))*u+(2*q(a)-5*q(b)+4*q(c)-q(e))*u2+(3*q(b)-q(a)-3*q(c)+q(e))*u3)};d.append((f{$0.0},f{$0.1}))}};d.append(k.last!)
  var L=[0.0];for i in 1..<d.count{L.append(L[i-1]+hypot(d[i].0-d[i-1].0,d[i].1-d[i-1].1))};len=L.last!;var j=0;for i in 0...N{let s=len*Double(i)/Double(N);while j<L.count-2&&L[j+1]<s{j+=1};let u=(s-L[j])/max(1e-6,L[j+1]-L[j]);p.append((d[j].0+(d[j+1].0-d[j].0)*u,d[j].1+(d[j+1].1-d[j].1)*u));at.append(s)}
  for i in 0...N{let a=p[max(0,i-2)],b=p[min(N,i+2)],m=max(1e-6,hypot(b.0-a.0,b.1-a.1));n.append((-(b.1-a.1)/m,(b.0-a.0)/m))}}
 func pos(_ s:Double,_ v:Double,_ W:(Double)->Double)->Pt{let x=max(0,min(0.99999,s/len))*Double(p.count-1),i=Int(x),f=x-Double(i),q:Pt=(p[i].0+(p[i+1].0-p[i].0)*f,p[i].1+(p[i+1].1-p[i].1)*f),m:Pt=(n[i].0+(n[i+1].0-n[i].0)*f,n[i].1+(n[i+1].1-n[i].1)*f),w=W(s/len)*v;return(q.0+m.0*w,q.1+m.1*w)}
 var end:Pt{p.last!}
 var dir:Double{let a=p[p.count-6],b=p.last!;return atan2(b.1-a.1,b.0-a.0)}}
func glowOval(_ x:Double,_ y:Double,_ rx:Double,_ ry:Double,_ c:Int,_ a:Double){C.saveGState();C.translateBy(x:x,y:y);C.scaleBy(x:1,y:ry/rx);let q=comps(c),g=CGGradient(colorsSpace:srgb,colors:[CGColor(srgbRed:q.0,green:q.1,blue:q.2,alpha:a),CGColor(srgbRed:q.0,green:q.1,blue:q.2,alpha:a*0.6),CGColor(srgbRed:q.0,green:q.1,blue:q.2,alpha:0)] as CFArray,locations:[0,0.5,1])!;C.drawRadialGradient(g,startCenter:.zero,startRadius:0,endCenter:.zero,endRadius:rx,options:[]);C.restoreGState()}
// a camera: zoom z on the point x,y, turned by tilt degrees
func view(_ z:Double,_ x:Double,_ y:Double,_ tilt:Double=0,_ f:()->Void){C.saveGState();C.translateBy(x:960,y:540);if tilt != 0{C.rotate(by:tilt*Double.pi/180)};C.scaleBy(x:z,y:z);C.translateBy(x:-x,y:-y);f();C.restoreGState()}
// a tongue that comes and goes, from 0 to 1. Snakes have no eyelids, so never make them blink
func flick(_ t:Double,_ sd:Double)->Double{let u=(t+sd).truncatingRemainder(dividingBy:2.3);return u<0.62 ? sin(Double.pi*u/0.62):0}
// one shot. q runs from 0 to 1 between the times a and b
func shot(_ a:Double,_ b:Double,_ f:(Double)->Void){if TT>=a&&TT<b{f((TT-a)/max(0.01,b-a))}}
func whole(_ c:Int,_ a:Double){fill(CGPath(rect:CGRect(x:0,y:0,width:1920,height:1080),transform:nil),c,a)}
let gold=nsc(0xFFC46A),icy=nsc(0xBFE4FF)
// light added on top of light
func add(_ f:()->Void){C.saveGState();C.setBlendMode(.plusLighter);f();C.restoreGState()}
// the background: colour at the top, colour at the bottom
func night(_ top:Int,_ bot:Int){vgrad(0,0,1920,1080,rgb(bot),rgb(top))}
// darkens the edges. Call it last, before the words
func edgeDark(_ a:Double){let g=CGGradient(colorsSpace:srgb,colors:[rgb(0,0),rgb(0,0),rgb(0,a)] as CFArray,locations:[0,0.45,1])!;C.saveGState();C.translateBy(x:960,y:540);C.scaleBy(x:1.78,y:1);C.drawRadialGradient(g,startCenter:.zero,startRadius:0,endCenter:.zero,endRadius:690,options:[.drawsAfterEndLocation]);C.restoreGState()}
// drifting specks
func dust(_ t:Double,_ n:Int,_ col:Int,_ a:Double){add{for i in 0..<n{let z=0.4+hs(i,3),x=(hs(i,1)*2100+t*14*z).truncatingRemainder(dividingBy:2100)-90,y=(hs(i,2)*1100+t*7*z).truncatingRemainder(dividingBy:1100);glowOval(x,y,3+7*z*hs(i,5),3+7*z*hs(i,5),col,a*(0.3+0.7*hs(i,4))*(0.6+0.4*sin(t*0.9+Double(i))))}}}
// a bank of mist at height y
func mist(_ t:Double,_ y:Double,_ col:Int,_ a:Double,_ sd:Int){for i in 0..<9{let x=(hs(i,sd)*2600+t*(10+14*hs(i,sd+1))).truncatingRemainder(dividingBy:2600)-340;glowOval(x,y+90*(hs(i,sd+2)-0.5),420+260*hs(i,sd+3),70+60*hs(i,sd+4),col,a*(0.5+0.5*hs(i,sd+5)))}}
// a floor of lines running to the horizon at height hy
func floorGrid(_ hy:Double,_ col:Int,_ a:Double,_ t:Double){for i in -30...30{let x=960+Double(i)*230;stroke(poly([(960+Double(i)*46,hy),(x+Double(i)*60,-20)],false),col,1.5,a*(1-abs(Double(i))/34))};for j in 0..<15{let u=(Double(j)+(t*0.10).truncatingRemainder(dividingBy:1))/15,y=hy-(hy+20)*u*u;stroke(poly([(-10,y),(1930,y)],false),col,1.5,a*min(1,u*2.4))};vgrad(0,hy-70,1920,90,rgb(0x04070C,0),rgb(0x04070C,1))}
// a line that glows
func glowLine(_ p:CGPath,_ col:Int,_ w:Double,_ a:Double){add{stroke(p,col,w*7,a*0.07);stroke(p,col,w*3.4,a*0.16)};stroke(p,mix(col,0xFFFFFF,0.35),w,a)}
// small words, then one big one: words2("only","27 BONES",900,e,0xFFC46A)
func words2(_ a0:String,_ b0:String,_ y:Double,_ a:Double,_ col:Int){if a<=0{return};let f1=NSFont(name:"AvenirNext-DemiBold",size:54)!,f2=NSFont(name:"AvenirNext-Heavy",size:104)!;let w1=Double((a0 as NSString).size(withAttributes:[.font:f1]).width),w2=Double((b0 as NSString).size(withAttributes:[.font:f2]).width)+Double(b0.count)*2,x=960-(w1+w2+26)/2;C.saveGState();C.setShadow(offset:.zero,blur:34,color:rgb(col,0.55*a));txt(b0,104,"Heavy",x+w1+26,y,.l,a,kern:2,col:nsc(col));C.restoreGState();txt(a0,54,"DemiBold",x,y+17,.l,a,kern:0)}
// one strong line, centred on x
func shout(_ s:String,_ z:Double,_ x:Double,_ y:Double,_ a:Double,_ col:Int,_ sp:Double=4){if a<=0.01{return};C.saveGState();C.setShadow(offset:.zero,blur:40,color:rgb(col,0.6*a));txt(s,CGFloat(z),"Heavy",x,y,.c,a,kern:sp,col:nsc(mix(col,0xFFFFFF,0.12)));C.restoreGState()}
// the source of a picture, bottom right. Show it as long as the picture shows
func credit(_ s:String,_ a:Double){txt(s,24,"Medium",1880,30,.r,a*0.80)}
// a real object cut out of its background with "lumen.py cutout", lit by a light that crosses it. sweep runs from 0 to 1
func relic(_ im:CGImage,_ x:Double,_ y:Double,_ h:Double,_ rot:Double,_ sweep:Double,_ a:Double=1,_ glow:Double=1){let s=h/Double(im.height),w=Double(im.width)*s,R=CGRect(x:-w/2,y:-h/2,width:w,height:h);add{glowOval(x,y,h*0.95,h*0.80,0xD88A3A,0.20*glow*a);glowOval(x-h*0.3,y+h*0.3,h*0.6,h*0.5,0x4A8AB0,0.16*glow*a)}
 C.saveGState();C.setAlpha(a);C.translateBy(x:x,y:y);C.rotate(by:rot);C.interpolationQuality = .high;C.beginTransparencyLayer(auxiliaryInfo:nil);C.draw(im,in:R);C.setBlendMode(.plusLighter);C.setAlpha(0.42);C.draw(im,in:R);C.setAlpha(1);C.setBlendMode(.sourceAtop)
 C.drawLinearGradient(CGGradient(colorsSpace:srgb,colors:[rgb(0x02060A,0.74),rgb(0x02060A,0.05),rgb(0xFFD9A0,0.30),rgb(0x02060A,0.05),rgb(0x02060A,0.74)] as CFArray,locations:[0,0.32,0.5,0.68,1])!,start:CGPoint(x:-w*1.1+w*sweep*1.6-w*0.3,y:h*0.35),end:CGPoint(x:w*0.6+w*sweep*1.6-w*0.3,y:-h*0.35),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation]);C.endTransparencyLayer();C.restoreGState()}
// a photograph that fills the screen, darkened to sit with the drawn shots. z 1 or more, dx dy move it
func photo(_ im:CGImage,_ z:Double=1.1,_ dx:Double=0,_ dy:Double=0,dark:Double=0.34){let k=max(1920/Double(im.width),1080/Double(im.height))*z,w=Double(im.width)*k,h=Double(im.height)*k;C.saveGState();C.interpolationQuality = .high;C.draw(im,in:CGRect(x:960-w/2+dx,y:540-h/2+dy,width:w,height:h));C.restoreGState();whole(0x1A1410,dark);vgrad(0,560,1920,520,rgb(0x0A1018,0),rgb(0x060A12,0.90))}
// a scale in metres (or any unit): x0 is zero, m is pixels for one unit
func ruler(_ x0:Double,_ y0:Double,_ m:Double,_ n:Int,_ unit:String="m",step:Int=5){stroke(poly([(x0,y0),(x0+m*Double(n),y0)],false),0xFFFFFF,3,0.8);for i in 0...n{let X=x0+m*Double(i),B=i%step==0;stroke(poly([(X,y0),(X,y0+(B ? 26:13))],false),0xFFFFFF,B ? 3:2,0.8);if B{txt("\(i) \(unit)",32,"DemiBold",X,y0-54,.c,0.95)}}}
// the uncertain part of a measurement, between a and b
func rangeMark(_ a:Double,_ b:Double,_ y:Double,_ top:Double,_ e:Double){C.saveGState();C.setLineDash(phase:0,lengths:[10,9]);for X in [a,b]{stroke(poly([(X,y-90),(X,top)],false),0xFFB02E,3,0.9*e)};C.restoreGState();glowLine(poly([(a,y),(a+(b-a)*e,y)],false),0xFFB02E,5,e)}
// a swamp at sunset. d slides the trees past, nearer ones faster
func swamp(_ t:Double,_ d:Double){night(0x1A1420,0x0A0606);vgrad(0,430,1920,520,rgb(0xD8742E,0.75),rgb(0x2A1A2A,0));add{glowOval(1330,560,560,330,0xFFB060,0.55);glowOval(1330,590,120,120,0xFFE2A8,0.9)};fill(oval(1330,590,62,62),0xFFE9C0)
 for l in 0..<4{let c0=[0x7A3E24,0x4A2820,0x2A1A18,0x140E0E][l],y=[560.0,520,480,440][l];for i in 0..<16{let x=Double(i)*140-90+70*hs(i,l+3)+Double(l)*4*sin(t*0.1)-d*[0.02,0.05,0.09,0.16][l],h=[190.0,270,370,520][l]*(0.7+0.6*hs(i,l+7)),r=[52.0,72,96,130][l]*(0.8+0.5*hs(i,l+12));if l==3&&x>420&&x<1580{continue};stroke(smooth([(x,y-40),(x+12*(hs(i,l+20)-0.5),y+h*0.5),(x+26*(hs(i,l+22)-0.5),y+h)],false),c0,[7.0,11,16,24][l]);for q in 0..<4{let a=0.5+Double(q)*0.75;stroke(smooth([(x,y+h*0.10),(x+r*0.35*cos(a)*1.4,y+h*0.02),(x+r*0.55*cos(a)*1.6,y-50)],false),c0,[2.0,3,5,7][l])};for q in 0..<7{let a=Double(q)*0.9+hs(i,q);fill(oval(x+r*0.8*cos(a),y+h+r*0.45*sin(a),r*0.72,r*0.46),c0)}};fill(CGPath(rect:CGRect(x:0,y:y-60,width:1920,height:70),transform:nil),c0)};mist(t,470,0xE89050,0.10,70)
 vgrad(0,0,1920,430,rgb(0x0A0708),rgb(0x5A3020));add{for i in 0..<46{let y=420-pow(hs(i,1),1.6)*400,w=(30+150*hs(i,2))*(1.4-y/600),x=1330+(hs(i,3)-0.5)*(260+(430-y)*1.1)+6*sin(t*1.4+Double(i));fill(oval(x,y,w,2.0+2.5*hs(i,4)),0xFFB868,0.20+0.30*hs(i,5))}}
 dust(t,40,0xFFC07A,0.4)}
// a wall of museum drawers, 300 by 170 each. Call night() first, then lamp()
func drawers(_ cols:Int,_ rows:Int,_ t:Double){for i in 0..<cols{for j in 0..<rows{let x=Double(i)*300,y=Double(j)*170,k=0.85+0.3*hs(i*7+j,3);fill(CGPath(roundedRect:CGRect(x:x+7,y:y+7,width:286,height:156),cornerWidth:6,cornerHeight:6,transform:nil),dk(0x5A3E26,1-0.55*k));C.saveGState();C.addPath(CGPath(roundedRect:CGRect(x:x+7,y:y+7,width:286,height:156),cornerWidth:6,cornerHeight:6,transform:nil));C.clip();for g in 0..<9{stroke(smooth([(x,y+18*Double(g)+10*hs(i+j,g)),(x+150,y+18*Double(g)+16*hs(i+j,g+9)),(x+300,y+18*Double(g)+10*hs(i,g+4))],false),0x1C110A,2,0.30)};stroke(poly([(x+8,y+160),(x+292,y+160)],false),0xC89A62,3,0.5);C.restoreGState()
  fill(CGPath(rect:CGRect(x:x+88,y:y+76,width:124,height:54),transform:nil),0x8A6A3A);fill(CGPath(rect:CGRect(x:x+94,y:y+82,width:112,height:42),transform:nil),0xD8C8A4);for g in 0..<3{fill(CGPath(rect:CGRect(x:x+102,y:y+90+Double(g)*11,width:40+48*hs(i*3+j,g),height:3),transform:nil),0x4A3A2A,0.55)};fill(oval(x+150,y+44,24,9),0x1A100A,0.8);fill(oval(x+150,y+49,24,8),0xB08A4A)}}}
// a brass label with a typed word. n letters show; light it with lamp
func label(_ small:String,_ word:String,_ n:Int){fill(CGPath(roundedRect:CGRect(x:180,y:60,width:1560,height:960),cornerWidth:26,cornerHeight:26,transform:nil),0x3A2716);for g in 0..<16{stroke(smooth([(180,100+60*Double(g)),(900,112+60*Double(g)+20*hs(g,2)),(1740,96+60*Double(g))],false),0x1C110A,4,0.4)};fill(CGPath(rect:CGRect(x:420,y:330,width:1080,height:420),transform:nil),0x6E5228);fill(CGPath(rect:CGRect(x:444,y:354,width:1032,height:372),transform:nil),0xD9C9A2);txt(small,40,"DemiBold",500,650,.l,1,kern:6,col:nsc(0x5A4630));stroke(poly([(500,636),(1420,636)],false),0x5A4630,2,0.6);var z=142.0;let f=NSFont(name:"AmericanTypewriter-Bold",size:142)!;let w=Double((word as NSString).size(withAttributes:[.font:f,.kern:4]).width);z=min(142,142*920/w);NSGraphicsContext.saveGraphicsState();NSGraphicsContext.current=NSGraphicsContext(cgContext:C,flipped:false);NSAttributedString(string:String(word.prefix(max(0,n))),attributes:[.font:NSFont(name:"AmericanTypewriter-Bold",size:z)!,.foregroundColor:nsc(0x241810),.kern:4]).draw(at:NSPoint(x:500,y:420+(142-z)*0.4));NSGraphicsContext.restoreGraphicsState()}
// a warm pool of light over what is already drawn; the rest falls into the dark
func lamp(_ x:Double,_ y:Double,_ r:Double=950){C.saveGState();C.setBlendMode(.multiply);C.drawRadialGradient(CGGradient(colorsSpace:srgb,colors:[rgb(0xFFE6B8),rgb(0x9A7048),rgb(0x100B09)] as CFArray,locations:[0,0.45,1])!,startCenter:CGPoint(x:x,y:y),startRadius:0,endCenter:CGPoint(x:x,y:y),endRadius:r,options:[.drawsAfterEndLocation]);C.restoreGState()}
// ---------- giant snakes: dark scales lit from above. Other animals can use Lit and the rim light in the same way
struct Lit{let deep:Int,base:Int,band:Int,belly:Int,rim:Int}
let moonlit=Lit(deep:0x050B0D,base:0x1E3A36,band:0x0B1A1B,belly:0x3E5548,rim:0x9FD8E8),dusk=Lit(deep:0x0A0806,base:0x33402C,band:0x141A12,belly:0x5E5238,rim:0xFFB568)
func giant(_ S:Spine,_ W:@escaping (Double)->Double,_ L:Lit,_ sc:Double,rim:Double=1,seedShift:Double=0){let N=S.p.count-1,M=14,box=C.boundingBoxOfClipPath.insetBy(dx:-sc*2,dy:-sc*2);func seen(_ p:Pt)->Bool{box.contains(CGPoint(x:p.0,y:p.1))}
 let P=CGMutablePath();for i in 0...N{let q=S.pos(S.at[i],1,W);i==0 ? P.move(to:CGPoint(x:q.0,y:q.1)):P.addLine(to:CGPoint(x:q.0,y:q.1))};for i in stride(from:N,through:0,by:-1){let q=S.pos(S.at[i],-1,W);P.addLine(to:CGPoint(x:q.0,y:q.1))};P.closeSubpath()
 C.saveGState();C.addPath(P);C.clip(using:.winding);let lx = -0.25,ly=0.97
 func shade(_ s:Double,_ n:Pt,_ v:Double)->(Int,Double,Double){let b=(n.0*lx+n.1*ly)*v,z=sqrt(max(0,1-v*v)),l=max(0,min(1,0.55*b+0.50*z-0.05));let k=0.5+0.5*sin((s+seedShift)/(sc*7.5)),saddle=ss(0.52,0.68,k)*ss(-0.15,0.25,b);var c=mix(L.deep,L.base,min(1,l*1.35));c=mix(c,L.band,saddle*0.72);c=mix(c,L.belly,ss(0.28,0.8,-b)*0.40*(0.4+z));return(c,b,z)}
 for i in 0..<N{let n=S.n[i];if !box.insetBy(dx:-W(S.at[i]/S.len)-20,dy:-W(S.at[i]/S.len)-20).contains(CGPoint(x:S.p[i].0,y:S.p[i].1)){continue};for j in 0..<M{let v0 = -1+2*Double(j)/Double(M),v1=v0+2/Double(M);let c=shade(S.at[i],n,(v0+v1)/2).0,i2=min(N,i+2);let a=S.pos(S.at[i],v0-0.02,W),e=S.pos(S.at[i],v1+0.02,W),f=S.pos(S.at[i2],v1+0.02,W),g=S.pos(S.at[i2],v0-0.02,W);C.setFillColor(rgb(c));C.beginPath();C.move(to:CGPoint(x:a.0,y:a.1));C.addLine(to:CGPoint(x:e.0,y:e.1));C.addLine(to:CGPoint(x:f.0,y:f.1));C.addLine(to:CGPoint(x:g.0,y:g.1));C.closePath();C.fillPath()}}
 // overlapping scales, squeezed towards the edges so the body looks round
 var s=S.len,row=0;while s>0{let u=s/S.len,w=W(u);let ni=min(N,Int(u*Double(N))),n=S.n[ni];if w>sc*0.9{let m=max(4,Int(Double.pi*w/(sc*1.02)));for j in 0...m{let th = -Double.pi/2+Double.pi*(Double(j)+(row%2==0 ? 0:0.5))/Double(m);if th>Double.pi/2{continue};let v=sin(th),q=cos(th);if q<0.12{continue};let h=sc*0.60*q/w;if !seen(S.pos(s,v,W)){continue};let (c,b,z)=shade(s,n,v);let a=S.pos(s-sc*0.72,v,W),d=S.pos(s-sc*0.05,v+h,W),e=S.pos(s+sc*0.60,v,W),f=S.pos(s-sc*0.05,v-h,W);let g=smooth([a,d,e,f]);fill(g,mix(c,L.rim,0.05+0.13*max(0,b)*z));let d2=S.pos(s,v+h*0.8,W),a2=S.pos(s-sc*0.5,v+h*0.25,W),e2=S.pos(s+sc*0.45,v+h*0.15,W);stroke(smooth([a2,d2,e2],false),L.rim,sc*0.07,(0.04+0.42*pow(max(0,b),1.5))*q);stroke(smooth([S.pos(s-sc*0.4,v-h*0.6,W),S.pos(s+sc*0.12,v-h*0.86,W),e],false),L.deep,sc*0.10,0.65)}};s -= sc*0.62;row+=1}
 // moonlight along the back
 func edge(_ v:Double)->CGPath{let g=CGMutablePath();for i in 0...N{let k=S.n[i].0*lx+S.n[i].1*ly>=0 ? v : -v,q=S.pos(S.at[i],k,W);i==0 ? g.move(to:CGPoint(x:q.0,y:q.1)):g.addLine(to:CGPoint(x:q.0,y:q.1))};return g}
 add{for (v,w,a) in [(0.86,0.42,0.05),(0.93,0.24,0.10),(0.975,0.10,0.26),(0.992,0.035,0.75)]{stroke(edge(v),L.rim,max(1.5,w*W(0.6)),a*rim)}}
 C.restoreGState()}
// the head from the side, facing right, about 130 units long. The body joins at the left
func giantHead(_ p:Pt,_ ang:Double,_ s:Double,_ L:Lit,t:Double,mirror:Bool=false,glow:Double=1,tongue:Double=0,lid:Double=0){C.saveGState();C.translateBy(x:p.0,y:p.1);C.rotate(by:ang);C.scaleBy(x:mirror ? -s:s,y:s);C.beginTransparencyLayer(auxiliaryInfo:nil)
 if tongue>0.02{let x=62+34*tongue,q=3*sin(t*24);let r=0x7A1E2A;stroke(smooth([(54,-6),(60+16*tongue,-7+q*0.4),(x,-8+q)],false),r,2.2);for d in [-1.0,1.0]{stroke(smooth([(x,-8+q),(x+8,-8+q+d*2.4),(x+15,-9+q*1.5+d*6.5)],false),r,1.4)}}
 let head=smooth([(-74,22),(-56,27),(-34,31),(-10,30),(10,27.5),(28,20),(46,12),(58,5),(61,-2),(58,-9),(46,-15),(22,-20),(-8,-25),(-36,-28),(-60,-25),(-76,-21),(-80,0)])
 C.saveGState();C.addPath(head);C.clip()
 C.drawLinearGradient(CGGradient(colorsSpace:srgb,colors:[rgb(L.deep),rgb(mix(L.deep,L.belly,0.38)),rgb(mix(L.deep,L.base,0.75)),rgb(mix(L.base,L.rim,0.12))] as CFArray,locations:[0,0.28,0.55,1])!,start:CGPoint(x:0,y:-30),end:CGPoint(x:-6,y:32),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
 // small scales on the cheek and neck, growing towards the back
 for r in 0..<11{for k in 0..<17{let x = -78+Double(k)*4.9+(r%2==0 ? 0:2.45),y = -23+Double(r)*4.7;if x>2+0.35*(y+20)||y<(-9+0.03*x)&&x > -38{continue};let e=ss(-24,30,y),q=2.9;let g=smooth([(x-q,y),(x,y+q*0.92),(x+q*0.95,y),(x,y-q*0.92)]);fill(g,mix(mix(L.deep,L.base,0.35+0.6*e),L.rim,0.03+0.09*e),0.92);stroke(smooth([(x-q*0.7,y+q*0.35),(x,y+q*0.80),(x+q*0.7,y+q*0.3)],false),L.rim,0.32,0.08+0.40*e*e);stroke(smooth([(x-q*0.6,y-q*0.5),(x,y-q*0.86),(x+q*0.8,y-q*0.2)],false),L.deep,0.45,0.7)}}
 // big plates on the crown and snout
 for g in [[(-14.0,30.0),(-15,22),(-2,18),(9,22),(10,29)],[(9,29),(10,22),(22,17),(31,19),(26,23)],[(24,23),(25,15.5),(36,10),(45,12.5),(40,16.5)],[(41,16),(42,9),(50,4.5),(58,6),(54,10)]]{let q=smooth(g);fill(q,mix(L.base,L.rim,0.13),0.85);stroke(q,L.deep,0.8,0.8)}
 // lip scales, above and below the mouth
 for i in 0..<12{let x = -34+Double(i)*7.6,y = -7.2+0.028*x,h=5.2-0.10*Double(i);let q=smooth([(x-3.4,y+0.4),(x-3.1,y+h),(x+3.1,y+h+0.1),(x+3.5,y+0.4)]);fill(q,mix(mix(L.base,L.belly,0.20),L.deep,0.34),0.9);stroke(q,L.deep,0.40,0.55);let z=smooth([(x-3.4,y-1.4),(x-3.0,y-h*0.95),(x+3.1,y-h*0.95),(x+3.5,y-1.4)]);if i<11{fill(z,mix(mix(L.base,L.belly,0.35),L.deep,0.58),0.9);stroke(z,L.deep,0.35,0.5)}}
 // the mouth line, with a slight downward corner
 stroke(smooth([(60,-5),(48,-6.2),(24,-6.7),(0,-7.6),(-22,-9.0),(-36,-10.5),(-43,-13)],false),0x010304,1.5,0.95)
 // cheek shadow behind the eye, light on the brow
 stroke(smooth([(24,9),(6,7),(-16,4),(-40,2),(-66,0)],false),L.deep,7,0.16);stroke(smooth([(24,9),(6,7),(-16,4),(-40,2),(-66,0)],false),L.deep,3.5,0.22)
 glowOval(-30,24,36,8,L.rim,0.10);glowOval(24,19,22,5,L.rim,0.12)
 fill(oval(52,1.6,1.9,1.3),0x010203);stroke(smooth([(50,2.6),(52,3.4),(54,2.2)],false),L.rim,0.35,0.5)
 C.restoreGState()
 // eye
 let ex=18.0,ey=9.2,r=6.0;glowOval(ex,ey,r*2.0,r*1.7,0x000000,0.85);add{glowOval(ex,ey,34,26,0xFF8A1E,0.22*glow)};fill(oval(ex,ey,r+0.9,r+0.5),0x020304)
 C.saveGState();C.addPath(oval(ex,ey,r,r*0.95));C.clip();C.drawRadialGradient(CGGradient(colorsSpace:srgb,colors:[rgb(0xFFE79A),rgb(0xFFB02E),rgb(0xC45A0C),rgb(0x4A1A04)] as CFArray,locations:[0,0.38,0.78,1])!,startCenter:CGPoint(x:ex,y:ey-1),startRadius:0,endCenter:CGPoint(x:ex,y:ey),endRadius:r,options:[.drawsAfterEndLocation]);for i in 0..<40{let a=Double(i)*0.157;stroke(poly([(ex+1.5*cos(a),ey+2.6*sin(a)),(ex+r*0.95*cos(a),ey+r*0.95*sin(a))],false),i%2==0 ? 0x7A3206:0xFFE9A8,0.22,0.45)}
 fill(smooth([(ex,ey+r*0.86),(ex+1.15,ey),(ex,ey-r*0.86),(ex-1.15,ey)]),0x050302);C.setFillColor(rgb(0x02060A,0.55));C.fill(CGRect(x:ex-r,y:ey+r*(0.46-1.5*lid),width:2*r,height:r*2));C.restoreGState()
 fill(oval(ex-2.1,ey+1.8,0.95,0.8),0xFFFFFF,0.95)
 // heavy brow
 fill(smooth([(ex-10,ey+5.0),(ex-5,ey+8.4),(ex+3,ey+8.2),(ex+9.5,ey+3.4),(ex+7.5,ey+2.6),(ex+2,ey+5.0),(ex-4,ey+5.2),(ex-8.5,ey+3.2)]),mix(mix(L.base,L.belly,0.42),L.deep,0.16));stroke(smooth([(ex-10,ey+5.0),(ex-5,ey+8.4),(ex+3,ey+8.2),(ex+9.5,ey+3.4)],false),L.deep,0.7,0.7);for d in [-3.6,1.6]{stroke(smooth([(ex+d,ey+5.0),(ex+d-0.5,ey+8.3)],false),L.deep,0.5,0.6)};stroke(smooth([(ex-8.5,ey+3.4),(ex-4,ey+5.3),(ex+2,ey+5.1),(ex+7.5,ey+2.8)],false),0x020304,0.8,0.8)
 // moonlight along the top of the head
 C.saveGState();C.addPath(head);C.clip();let top=smooth([(-80,20),(-56,26.6),(-34,30.4),(-10,29.5),(10,27),(28,19.6),(46,11.6),(58,4.6),(61,-2)],false);add{for (w,a) in [(12.0,0.05),(6.0,0.09),(2.6,0.24),(0.9,0.85)]{stroke(top,L.rim,w,a)}};C.restoreGState()
 C.setBlendMode(.destinationIn);C.drawLinearGradient(CGGradient(colorsSpace:srgb,colors:[rgb(0,0),rgb(0,1)] as CFArray,locations:[0,1])!,start:CGPoint(x:-76,y:0),end:CGPoint(x:-44,y:0),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation]);C.endTransparencyLayer();C.restoreGState()}
// ---------- a backbone that glows like an x-ray
func bones(_ S:Spine,_ W:@escaping (Double)->Double,_ n:Int,_ col:Int,_ a:Double,_ lit:(Double)->Double){for i in 0..<n{let u=(Double(i)+0.5)/Double(n),s=u*S.len,k=W(u),st=S.len/Double(n),b=a*lit(u);if b<0.01{continue};func q(_ ds:Double,_ v:Double)->Pt{S.pos(s+ds*st,v,W)}
  // ribs, curved back and down
  for (f,al) in [(0.0,1.0),(0.22,0.38)]{let r=smooth([q(f,-0.10),q(f-0.10,-0.34),q(f-0.42,-0.72),q(f-1.05,-1.0)],false);if al==1{add{stroke(r,col,k*0.12,b*0.10)}};stroke(r,mix(col,0xFFFFFF,0.45*al),max(1.2,k*0.034),b*al*0.9)}
  let v=smooth([q(-0.40,-0.08),q(-0.44,0.08),q(-0.30,0.17),q(-0.26,0.30),q(-0.34,0.50),q(0.06,0.54),q(0.16,0.28),q(0.42,0.16),q(0.40,-0.06),q(0.20,-0.15),q(-0.18,-0.15)]);add{stroke(v,col,k*0.14,b*0.12)};fill(v,mix(col,0xFFFFFF,0.30),b*0.92);stroke(smooth([q(-0.20,0.20),q(-0.12,0.10),q(0.10,0.06),q(0.34,0.10)],false),0x0B2A40,max(1,k*0.022),b*0.6);stroke(smooth([q(0.27,0.17),q(0.30,0.04),q(0.26,-0.10)],false),0x0B2A40,max(1,k*0.018),b*0.45)}}
// one bone of the back, seen from the front (an illustration)
func vertebra(_ x:Double,_ y:Double,_ s:Double,glow:Double=1){C.saveGState();C.translateBy(x:x,y:y);C.scaleBy(x:s,y:s)
 let g=smooth([(0,100),(-13,92),(-17,66),(-34,54),(-66,58),(-96,40),(-101,20),(-80,8),(-62,4),(-74,-16),(-83,-40),(-66,-56),(-44,-46),(-36,-66),(-16,-84),(0,-87),(16,-84),(36,-66),(44,-46),(66,-56),(83,-40),(74,-16),(62,4),(80,8),(101,20),(96,40),(66,58),(34,54),(17,66),(13,92)])
 add{glowOval(0,0,190,170,0xE8A050,0.12*glow)};C.saveGState();C.addPath(g);C.clip();C.drawRadialGradient(CGGradient(colorsSpace:srgb,colors:[rgb(0xD6C3A4),rgb(0x8E7860),rgb(0x3A2E28)] as CFArray,locations:[0,0.5,1])!,startCenter:CGPoint(x:-28,y:48),startRadius:4,endCenter:CGPoint(x:6,y:-10),endRadius:128,options:[.drawsAfterEndLocation])
 for i in 0..<260{let px = -100+200*hs(i,1),py = -88+190*hs(i,2),r=0.8+3.6*pow(hs(i,3),3);fill(oval(px,py,r,r*0.8),hs(i,4)>0.55 ? 0xE9DCC2:0x2A1F1A,0.10+0.16*hs(i,5))}
 for d in [-1.0,1.0]{fill(oval(d*78,28,17,9),0x2A201B,0.45);fill(oval(d*78,32,17,7),0xD8C6A8,0.45);stroke(smooth([(d*24,50),(d*48,34),(d*60,8)],false),0x1E1613,5,0.35);stroke(smooth([(d*40,-44),(d*50,-20),(d*46,0)],false),0x1E1613,6,0.35)}
 C.restoreGState()
 fill(smooth([(0,36),(-19,28),(-22,10),(-11,1),(11,1),(22,10),(19,28)]),0x070504);glowOval(0,-42,42,38,0x1A120E,0.9);C.saveGState();C.addPath(oval(0,-42,33,29));C.clip();C.drawRadialGradient(CGGradient(colorsSpace:srgb,colors:[rgb(0x241A15),rgb(0x6A5644),rgb(0xB9A382)] as CFArray,locations:[0,0.72,1])!,startCenter:CGPoint(x:3,y:-39),startRadius:2,endCenter:CGPoint(x:0,y:-42),endRadius:34,options:[.drawsAfterEndLocation]);C.restoreGState()
 stroke(smooth([(-1,99),(-13,91),(-17,66),(-34,54),(-66,58),(-95,41)],false),0xFFE9C4,1.6,0.75);C.restoreGState()}
// a standing person, h tall, for scale
func person(_ x:Double,_ y:Double,_ h:Double,_ c:Int,_ a:Double){let s=h/170;C.saveGState();C.translateBy(x:x,y:y);C.scaleBy(x:s,y:s);let g=CGMutablePath();g.addPath(oval(0,157,11.5,13));g.addPath(smooth([(-8,142),(-24,136),(-29,112),(-31,78),(-25,76),(-19,108),(-18,84),(-19,44),(-17,2),(-4,2),(-2,44),(0,78),(2,44),(4,2),(17,2),(19,44),(18,84),(19,108),(25,76),(31,78),(29,112),(24,136),(8,142)]));fill(g,c,a);C.restoreGState()}
// a whole snake drawn to scale, lying on a line
// for a drawing to scale: let V=profile(x,y,length,thickness,t);giant(V.0,V.1,moonlit,11)
func profile(_ x:Double,_ y:Double,_ len:Double,_ th:Double,_ t:Double)->(Spine,(Double)->Double){let S=Spine((0...10).map{i in let u=Double(i)/10;return(x+len*u,y+th*0.10*sin(u*7-t*1.1))},200);return(S,{u in th*0.5*min(1,0.06+1.15*sin(Double.pi*min(0.5,u*0.62)))*(u>0.90 ? 1-0.48*ss(0.90,1,u):1)})}
let boa=Lit(deep:0x0C0604,base:0x553A24,band:0x1C100A,belly:0x7E6340,rim:0xFFC38A)
// an eye that comes out of the dark. o from 0 to 1 brings up the light, z is the size
func eyeOpens(_ o:Double,_ z:Double,_ L:Lit){night(0x03080B,0x010203);giantHead((960-18*z,540-9.2*z),0,z,L,t:TT,glow:o,lid:0.12);C.drawRadialGradient(CGGradient(colorsSpace:srgb,colors:[rgb(0,1-ss(0,0.55,o)),rgb(0,1-0.85*ss(0.25,1,o)),rgb(0,1)] as CFArray,locations:[0,0.42,1])!,startCenter:CGPoint(x:960,y:540),startRadius:0,endCenter:CGPoint(x:960,y:540),endRadius:560+620*o,options:[.drawsAfterEndLocation]);edgeDark(0.70)}
// coils that close on a red light. k from 0 (open) to 1 (tight), life is how bright the light still is
func coils(_ k:Double,_ life:Double,_ L:Lit){let t=TT,D=470-250*k;night(0x140808,0x020101);add{glowOval(960,540,560-200*k,500-190*k,0xFF3A1A,(0.85+0.25*sin(t*9))*life);glowOval(960,540,230-60*k,210-60*k,0xFFB060,(0.55+0.3*sin(t*9))*life)};for i in 0..<7{let a=0.35+Double(i)*0.8976+0.10*k,sg=i%2==0 ? 1.0 : -1.0,dd=D+Double((i*3)%4)*22;let P=Spine((0...10).map{j in let u = -1+Double(j)/5,al=1500*u,rd=dd+185-150*u*u+14*sin(u*5+Double(i)+t);return(960+rd*cos(a)-al*sin(a),540+rd*sin(a)+al*cos(a))},230);C.saveGState();C.setShadow(offset:.zero,blur:60,color:rgb(0,1));giant(P,{_ in 176},L,28,rim:0.8,seedShift:t*150*sg);C.restoreGState()};edgeDark(0.80)}
