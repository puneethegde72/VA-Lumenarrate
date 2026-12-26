events()
// soft pulse keeps the pace
for (a,b,v) in pulses{var t=a;while t<b{for (o,w) in [(0.0,1.0),(0.22,0.6)]{var ph=0.0;add(t+o,0.34,0.08){x in ph+=(44+42*exp(-x*32))/SR;let y=v*w*sin(tau*ph)*exp(-x*13)*ss(0,0.004,x);return(y,y)}};t+=0.92}}
// reverb
func rev(_ x:[Double],_ sp:Int)->[Double]{var o=[Double](repeating:0,count:N);for (d,fb) in [(1687,0.86),(1601,0.865),(2053,0.85),(2251,0.845),(2399,0.84),(2647,0.835)]{let n=d+sp;var b=[Double](repeating:0,count:n),p=0,lp=0.0;for i in 0..<N{let y=b[p];lp+=0.38*(y-lp);b[p]=x[i]+lp*fb;p+=1;if p==n{p=0};o[i]+=y/6}}
 for d in [556,441,341]{var b=[Double](repeating:0,count:d+sp),p=0;for i in 0..<N{let y=b[p];let v=o[i]+0.5*y;b[p]=v;o[i]=y-0.5*v;p+=1;if p==b.count{p=0}}};return o}
let lk=NSLock();var rl=[Double](),rr=[Double]();let grp=DispatchGroup();for ch in 0..<2{DispatchQueue.global().async(group:grp){let r=rev(ch==0 ? wL:wR,ch*37);lk.lock();if ch==0{rl=r}else{rr=r};lk.unlock()}};grp.wait()
var voice=[Double](repeating:0,count:N);let args=CommandLine.arguments;var k=2
while k+1<args.count{let f=try! AVAudioFile(forReading:URL(fileURLWithPath:args[k]));let b=AVAudioPCMBuffer(pcmFormat:f.processingFormat,frameCapacity:AVAudioFrameCount(f.length))!;try! f.read(into:b);let o=Int(Double(args[k+1])!*SR);for i in 0..<Int(b.frameLength) where o+i<N{voice[o+i]+=Double(b.floatChannelData![0][i])};k+=2}
let hasV=args.count>3;let vp=voice.map{abs($0)}.max()!;var en=0.0
let fmt=AVAudioFormat(standardFormatWithSampleRate:SR,channels:2)!;let out=AVAudioPCMBuffer(pcmFormat:fmt,frameCapacity:AVAudioFrameCount(N))!;out.frameLength=AVAudioFrameCount(N)
var pk=0.0;for i in 0..<N{let t=Double(i)/SR;let v=hasV ? voice[i]*0.92/max(vp,1e-6):0;en+=(abs(v)>en ? 0.002:0.00006)*(abs(v)-en);let duck=1-min(0.78,en*8);let f=1-ss(ending.0,ending.1,t)
 let a=tanh(((L[i]+0.55*rl[i])*1.5*duck)*f+v)*0.94,b=tanh(((R[i]+0.55*rr[i])*1.5*duck)*f+v)*0.94;pk=max(pk,abs(a),abs(b));out.floatChannelData![0][i]=Float(a);out.floatChannelData![1][i]=Float(b)}
do{let o=try AVAudioFile(forWriting:URL(fileURLWithPath:args[1]),settings:[AVFormatIDKey:kAudioFormatLinearPCM,AVSampleRateKey:SR,AVNumberOfChannelsKey:2,AVLinearPCMBitDepthKey:16]);try o.write(from:out)}catch{print(error);exit(1)};print("audio ok peak",pk)
