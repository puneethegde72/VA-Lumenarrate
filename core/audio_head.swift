import AVFoundation
// usage: audio out.wav [voice.wav startSeconds]...
let SR=48000.0,DUR0=120.0;struct Sent{let p:Int,k:Int,a:Double,b:Double}
let rows=try! String(contentsOfFile:"sent.txt",encoding:.utf8).split(separator:"\n").map{$0.split(separator:" ").map(String.init)}
let sents=rows.filter{$0[0] != "end"}.map{Sent(p:Int($0[0])!,k:Int($0[1])!,a:Double($0[2])!,b:Double($0[3])!)}
func sentence(_ p:Int,_ k:Int)->Sent{if let s=sents.first(where:{$0.p==p&&$0.k==k}){return s};print("There is no sentence \(p)/\(k) in this part. See: lumen.py list");exit(1)}
func A(_ p:Int,_ k:Int=0)->Double{sentence(p,k).a}
func B(_ p:Int,_ k:Int)->Double{sentence(p,k).b}
func act(_ d:Double)->Double{d}
func mixT(_ p:Int,_ k:Int,_ f:Double)->Double{A(p,k)+(B(p,k)-A(p,k))*f}
let DUR=Double(rows.last![2])!,N=Int(SR*DUR),tau=2*Double.pi
func ss(_ a:Double,_ b:Double,_ x:Double)->Double{let t=min(max((x-a)/(b-a),0),1);return t*t*(3-2*t)}
var g=SystemRandomNumberGenerator();func nz()->Double{Double.random(in:-1...1,using:&g)}
var L=[Double](repeating:0,count:N),R=L,wL=L,wR=L // dry bus, reverb send
func add(_ a:Double,_ d:Double,_ send:Double,_ f:(Double)->(Double,Double)){let s=max(0,Int(a*SR)),e=min(N,Int((a+d)*SR));if s>=e{return};for i in s..<e{let v=f(max(0,Double(i)/SR-a));precondition(v.0.isFinite&&v.1.isFinite,"bad sample at \(Double(i)/SR)");L[i]+=v.0;R[i]+=v.1;wL[i]+=v.0*send;wR[i]+=v.1*send}}
// pad: slow chord changes, low-passed saws
let Dm=[73.42,110,146.83,174.61],Bb=[58.27,116.54,146.83,174.61],F=[87.31,130.81,174.61,220.0],C=[65.41,130.81,164.81,196.0],Gm=[49.0,98.0,146.83,233.08],Am=[55.0,110,130.81,164.81],D5=[73.42,146.83,220,293.66]
