for (k,(a,fs)) in chords.enumerated(){let b=k+1<chords.count ? chords[k+1].0:DUR;let s=max(0,a-0.5),d=b-s+0.9
 for (j,f) in fs.enumerated(){for det in [-0.997,1.0,1.004]{var ph=Double.random(in:0..<1,using:&g),lp=0.0,l2=0.0;let pan=0.5+0.32*(Double(j)/3-0.5)*2*(det<0 ? -1:1),ff=f*abs(det)
  add(s,d,0.45){t in ph+=ff/SR;if ph>=1{ph-=1};let T=s+t;let c=min(0.35,tau*(260+bright(T)+90*sin(T*0.6+Double(j)))/SR);lp+=c*((2*ph-1)-lp);l2+=c*(lp-l2);let e=ss(0,1.0,t)*(1-ss(d-1.0,d,t))*0.030/(1+0.25*Double(j));return(l2*e*(1-pan)*1.6,l2*e*pan*1.6)}}}}
// sub drone
add(0,DUR,0){t in let e=0.10*ss(0,2,t)*(1-ss(DUR-2,DUR-0.1,t));let v=e*(sin(tau*36.71*t)+0.5*sin(tau*73.6*t));return(v,v)}
func impact(_ a0:Double,_ v:Double){let a=act(a0);var ph=0.0,lp=0.0;add(a,3.2,0.55){t in ph+=(34+62*exp(-t*9))/SR;lp+=0.05*(nz()-lp);let x=v*(0.55*sin(tau*ph)*exp(-t*1.7)+0.9*lp*exp(-t*5)+0.16*nz()*exp(-t*60));return(x,x)}}
func riser(_ a0:Double,_ d0:Double,_ v:Double){let a=act(a0),d=act(a0+d0)-act(a0);var l=0.0,b=0.0,l2=0.0,b2=0.0;add(a,d,0.35){t in let p=t/d,f=2*sin(Double.pi*(180+3600*p*p*p)/SR);let n=nz(),m=nz();l+=f*b;b+=f*(n-l-0.35*b);l2+=f*b2;b2+=f*(m-l2-0.35*b2);let e=v*pow(p,2.2)*(1-ss(0.985,1,p));return(b*e,b2*e)}}
func whoosh(_ a0:Double,_ d:Double,_ v:Double,_ dir:Double){let a=act(a0);var l=0.0,b=0.0;add(a,d,0.4){t in let p=t/d,e=pow(sin(Double.pi*p),2);let f=2*sin(Double.pi*(250+1700*e)/SR);l+=f*b;b+=f*(nz()-l-0.5*b);let pan=0.5+0.42*dir*(2*p-1);return(b*e*v*(1-pan)*1.5,b*e*v*pan*1.5)}}
func tick(_ a0:Double,_ v:Double,_ f:Double){let a=act(a0);add(a,0.09,0.25){t in let x=v*(sin(tau*f*t)*exp(-t*75)+0.35*nz()*exp(-t*300));return(x,x)}}
func ping(_ a0:Double,_ v:Double,_ f:Double,_ pan:Double){let a=act(a0);add(a,1.6,0.7){t in let x=v*ss(0,0.004,t)*(sin(tau*f*t)+0.35*sin(tau*2.01*f*t))*exp(-t*3.6);return(x*(1-pan)*1.4,x*pan*1.4)}}
func pluck(_ a:Double,_ f:Double,_ v:Double,_ pan:Double){add(a,2.6,0.6){t in var x=0.0;for n in 1...6{let d=Double(n);x+=sin(tau*f*d*t*(1+0.0004*d*d))/pow(d,1.35)*exp(-t*(1.5+1.1*d))};x*=v*ss(0,0.003,t);return(x*(1-pan)*1.4,x*pan*1.4)}}
func bell(_ a:Double,_ f:Double,_ v:Double){add(a,6,0.8){t in var x=0.0;for (r,g,d) in [(0.5,0.5,0.5),(1.0,1.0,0.7),(1.19,0.6,1.0),(1.5,0.4,1.3),(2.0,0.6,1.6),(2.74,0.3,2.6)]{x+=g*sin(tau*f*r*t)*exp(-t*d)};x*=v*ss(0,0.004,t);return(x,x)}}
func wind(_ a:Double,_ b:Double,_ v:Double){var l=0.0,bd=0.0,l2=0.0,b2=0.0;add(a,b-a,0.2){t in let f=2*sin(Double.pi*(330+190*sin(t*0.7)+90*sin(t*1.9+1))/SR);l+=f*bd;bd+=f*(nz()-l-0.22*bd);l2+=f*1.13*b2;b2+=f*1.13*(nz()-l2-0.22*b2);let e=v*ss(0,1.5,t)*(1-ss(b-a-1.5,b-a,t))*(0.65+0.35*sin(t*0.9+0.5));return(bd*e,b2*e)}}
func scratch(_ a:Double,_ b:Double,_ v:Double,_ hz:Double){var l=0.0,bd=0.0;add(a,b-a,0.12){t in let f=2*sin(Double.pi*hz/SR);l+=f*bd;bd+=f*(nz()-l-0.5*bd);let s=pow(max(0,sin(t*17+2.2*sin(t*3.1))),1.6)*(sin(t*1.7)>(-0.75) ? 1:0);let x=bd*v*s*ss(0,0.1,t)*(1-ss(b-a-0.1,b-a,t));return(x*0.8,x)}}
func arp(_ a:Double,_ b:Double,_ n:[Double],_ v:Double,_ st:Double){var t=a,i=0;while t<b{pluck(t,n[i%n.count],v*(i%4==0 ? 1.15:0.85),0.35+0.3*Double(i%3)/2);t+=st;i+=1}}
func applause(_ a:Double,_ b:Double,_ v:Double){var l=0.0,bd=0.0;add(a,b-a,0.35){t in let f=2*sin(Double.pi*1500/SR);l+=f*bd;bd+=f*(nz()-l-0.7*bd);let e=v*ss(0,0.6,t)*(1-ss(b-a-0.8,b-a,t))*(0.55+0.45*abs(sin(t*21+3*sin(t*7))));return(bd*e,bd*e*0.9)}}
// a small "clock" run whenever the timeline moves to a new age
func dial(_ a:Double,_ b:Double,_ up:Bool=true){let n=max(6,Int((b-a)*7));for i in 0..<n{let k=Double(i)/Double(n);tick(a+(b-a)*(1-pow(1-k,1.6)),0.060,up ? 1100+900*k:2000-900*k)};ping(b,0.050,880,0.6)}
// crackling flames
func fireS(_ a:Double,_ b:Double,_ v:Double){var l=0.0,bd=0.0,cr=0.0;add(a,b-a,0.15){t in let f=2*sin(Double.pi*(420+120*sin(t*2.3))/SR);l+=f*bd;bd+=f*(nz()-l-0.8*bd);if abs(nz())>0.99985{cr=1};cr*=0.9965;let e=v*ss(0,0.8,t)*(1-ss(b-a-0.8,b-a,t));let x=e*(l*0.55*(0.7+0.3*sin(t*3.7+sin(t*9)))+cr*nz()*0.9);return(x,x*0.9)}}
// particles leaving a horizon: soft high notes at a given rate
func leak(_ a:Double,_ b:Double,_ r0:Double,_ r1:Double,_ v:Double,_ up:Double=1){var q=a,i=0;let sc=[587.33,698.46,880,1046.5,1174.66,1396.9];while q<b{let k=(q-a)/(b-a);ping(q,v,sc[(i*5+i/3)%6]*(1+(up-1)*k),0.12+0.76*Double((i*7)%11)/10);q+=1/(r0+(r1-r0)*k);i+=1}}
