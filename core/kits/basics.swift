// ---------- drawing basics for the kits: soft shapes and colours written as 0xRRGGBB. Left out when a project brings its own
typealias Pt=(Double,Double)
var C:CGContext!
var TT=0.0
// call this first in OVERLAY
func begin(_ c:CGContext,_ t:Double){C=c;TT=t}
func rgb(_ h:Int,_ a:Double=1)->CGColor{CGColor(srgbRed:Double((h>>16)&255)/255,green:Double((h>>8)&255)/255,blue:Double(h&255)/255,alpha:a)}
func nsc(_ h:Int,_ a:Double=1)->NSColor{NSColor(srgbRed:Double((h>>16)&255)/255,green:Double((h>>8)&255)/255,blue:Double(h&255)/255,alpha:a)}
func comps(_ h:Int)->(Double,Double,Double){(Double((h>>16)&255)/255,Double((h>>8)&255)/255,Double(h&255)/255)}
func mix(_ a:Int,_ b:Int,_ k:Double)->Int{let p=comps(a),q=comps(b);func f(_ x:Double,_ y:Double)->Int{max(0,min(255,Int((x+(y-x)*k)*255+0.5)))};return f(p.0,q.0)<<16|f(p.1,q.1)<<8|f(p.2,q.2)}
// lighter, darker
func lt(_ a:Int,_ k:Double)->Int{mix(a,0xFFF4DC,k)}
func dk(_ a:Int,_ k:Double)->Int{mix(a,0x1A0A08,k)}
// a path through points: smooth is rounded, poly is straight. closed:false gives an open line
func smooth(_ p:[Pt],_ closed:Bool=true)->CGMutablePath{let g=CGMutablePath(),n=p.count;func P(_ i:Int)->Pt{closed ? p[(i+n)%n]:p[max(0,min(n-1,i))]};g.move(to:CGPoint(x:p[0].0,y:p[0].1));for i in 0..<(closed ? n:n-1){let a=P(i-1),b=P(i),c=P(i+1),d=P(i+2);g.addCurve(to:CGPoint(x:c.0,y:c.1),control1:CGPoint(x:b.0+(c.0-a.0)/6,y:b.1+(c.1-a.1)/6),control2:CGPoint(x:c.0-(d.0-b.0)/6,y:c.1-(d.1-b.1)/6))};if closed{g.closeSubpath()};return g}
func poly(_ p:[Pt],_ closed:Bool=true)->CGMutablePath{let g=CGMutablePath();g.move(to:CGPoint(x:p[0].0,y:p[0].1));for q in p.dropFirst(){g.addLine(to:CGPoint(x:q.0,y:q.1))};if closed{g.closeSubpath()};return g}
func oval(_ x:Double,_ y:Double,_ a:Double,_ b:Double)->CGPath{CGPath(ellipseIn:CGRect(x:x-a,y:y-b,width:2*a,height:2*b),transform:nil)}
func fill(_ p:CGPath,_ c:CGColor){C.addPath(p);C.setFillColor(c);C.fillPath()}
func fill(_ p:CGPath,_ h:Int,_ a:Double=1){fill(p,rgb(h,a))}
func stroke(_ p:CGPath,_ h:Int,_ w:Double,_ a:Double=1){C.addPath(p);C.setStrokeColor(rgb(h,a));C.setLineWidth(w);C.setLineCap(.round);C.setLineJoin(.round);C.strokePath()}
func vgrad(_ x:Double,_ y:Double,_ w:Double,_ h:Double,_ bot:CGColor,_ top:CGColor){C.saveGState();C.clip(to:CGRect(x:x,y:y,width:w,height:h));C.drawLinearGradient(CGGradient(colorsSpace:srgb,colors:[bot,top] as CFArray,locations:[0,1])!,start:CGPoint(x:x,y:y),end:CGPoint(x:x,y:y+h),options:[]);C.restoreGState()}
