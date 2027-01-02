func frame(_ t:Double)->(U,X,Y){var u=U(),x=X(),y=Y();u.gs=1;u.fade=W<H ? 1:Float(ss(0,0.5,t)*(1-ss(DUR-1.6,DUR-0.1,t)));u.tr=Float(0.35*t);u.trp=Float(0.35*(t-0.03));var fl=0.0
 func hit(_ c:Double,_ a:Double,_ d:Double){fl+=a*pulse(c,d,t)*ss(c-0.06,c,t)}
 func on(_ a:Double,_ b:Double)->Bool{t>=a-0.35&&t<b}
 func w(_ a:Double,_ b:Double,_ i:Double=0.5,_ o:Double=0.4)->Double{seg(a-0.3,b,t,i,o)}
 func star(_ o:Double,_ X:Double,_ Y0:Double,_ r:Double,_ T:Double,_ b:Double=1){y.sw=Float(o);y.sx=Float(X);y.sy=Float(Y0);y.sr=Float(max(0.002,r));y.sTemp=Float(T);y.sb=Float(b)}
 func star2(_ o:Double,_ X:Double,_ Y0:Double,_ r:Double,_ T:Double,_ b:Double=1){y.s2w=Float(o);y.s2x=Float(X);y.s2y=Float(Y0);y.s2r=Float(max(0.002,r));y.s2T=Float(T);y.s2b=Float(b)}
