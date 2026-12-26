//== TOP
let names=["u.wS","u.wS sky","u.wP globe","u.wG","u.wStar","u.glow","x.wDf","x.wGa","x.wGr","x.wSw","x.wOr","x.wFo","x.d1w","star()","star() red","y.nvW","y.duW","y.sea","y.wHl 0","y.wHl 1","y.wSn","y.wCa","y.wWv","y.fbW","y.fwW","y.clW","y.elW","y.hsW","y.pzW","y.wLs","page 1","page 2","ball earth","clock probe suit","medal","quote","bars","curve card"]
func pageFor(_ t:Double)->Int{let s=Int(t/2);return s==30 ? 1:s==31 ? 2:0}
func drawPage(_ c:CGContext,_ k:Int,_ t:Double){c.setFillColor(CGColor(gray:k==2 ? 0:1,alpha:1));c.fill(CGRect(x:0,y:0,width:1600,height:1600));let ns=NSGraphicsContext(cgContext:c,flipped:false);NSGraphicsContext.saveGraphicsState();NSGraphicsContext.current=ns;defer{NSGraphicsContext.restoreGraphicsState()}
 if k==1{_=ptext("A letter",  "SnellRoundhand-Bold",130,600,1300,.c,ink);for i in 0..<9{_=scrawl(c,130,1150-Double(i)*90,900,70,i+3,1)}}else{_=ptext("E = mc\u{00B2}","Chalkduster",190,800,1050,.c,NSColor(white:0.93,alpha:1))}}
//== FRAME
 let s=Int(t/2);let d=Double.pi/180
 switch s{
 case 0:u.wS=1.2;u.dist=25;u.inc=Float(80*d);u.az=1.1;u.roll=0.10
 case 1:u.wS=1;u.u1=0;u.u2=1.25;u.fov=1.25;u.dist=6000;u.inc=1.25;u.az=1.02;u.look=0.62;u.roll=0.10
 case 2:u.birth=1;u.gs=1;u.wP=1;u.lon=Float(-40*d);u.u2=0;u.wStar=0.25
 case 3:u.wG=1;u.gs=1.2;u.wStar=0.25
 case 4:u.wStar=1
 case 5:u.glow=0.8
 case 6:x.wDf=1;x.dfTr=30;x.dfRed=0.1
 case 7:x.wGa=1.15;x.gaS=1.15;x.gaA=2;x.tilt=1.02;x.cam=4.5
 case 8:x.wGr=1;x.grDepth=1.1;x.tilt=0.62;x.yaw=0.1;x.cam=5.7;let c=pj(x,SIMD3(0,-1.0,0));x.d1w=1;x.d1x=Float(c.0);x.d1y=Float(c.1);x.d1r=Float(0.42*c.2)
 case 9:x.wSw=1.2;x.swP=1;x.swR=0.21;x.d1w=1;x.d1r=0.2
 case 10:x.wOr=1;x.orT=Float(t);x.tilt=0.4;x.cam=3.6
 case 11:x.wFo=1;x.foT=Float(t)
 case 12:x.d1w=1;x.d1r=0.3;x.rim=1
 case 13:star(1,0,0,0.35,0);star2(1,0.9,0.2,0.15,1)
 case 14:star(1,0,0,0.5,0);y.red=0.7;y.lump=0.1
 case 15:y.nvW=1.1;y.nvR=0.5
 case 16:y.duW=1;y.duR=0.9
 case 17:y.sea=1
 case 18:y.wHl=1;y.hlKind=0;y.hlX=3
 case 19:y.wHl=1;y.hlKind=0.93;y.hlX=11;y.hlF=0.75
 case 20:y.wSn=0.8
 case 21:y.wCa=1;y.caI=1;y.cs=1
 case 22:y.wWv=1
 case 23:y.fbW=1;y.fbS=1;y.fbY = -0.3
 case 24:y.fwW=1.1;y.fwR=0.34;x.d1w=1;x.d1r=0.34
 case 25:y.clW=1.1;y.clR=0.55;y.clT=0.6;y.clC=0.6;x.cam=4.6;x.tilt=0.4
 case 26:y.elW=1.3;y.elR=0.6;y.elJ=0.4
 case 27:y.hsW=1
 case 28:y.pzW=1;y.pzT=1
 case 29:y.wLs=1;y.lsG=0.35;y.lsR=0.14;x.d1w=1;x.d1r=0.14
 case 30:y.wPg=1;y.pgKind=1;y.pgTilt=0.3;y.pgZ=2.2;y.pgX=0.3;y.lx=1;y.ly=0.9;y.lz=0.95;y.lI=2.7
 case 31:y.wPg=1;y.pgKind=2;y.pgW=1.75;y.pgH=1.09;y.pgU=1;y.pgV=0.625;y.pgYaw=0.1;y.pgZ=2.4;y.lx = -0.5;y.ly=0.9;y.lz=1.5;y.lI=3.4
 default:break}
//== OVERLAY
 let s=Int(t/2);if s<names.count{txt(names[s],64,"Bold",60,60,.l,1)}
 switch s{case 32:ball(600,600,170,CGColor(srgbRed:0.95,green:0.95,blue:0.9,alpha:1),CGColor(srgbRed:0.3,green:0.3,blue:0.35,alpha:1),1);earth(1300,600,170,1)
 case 33:clock(400,600,170,2,1,ice);probe(960,600,1.3,1,0);suit(1500,600,1.4,1.4,1)
 case 34:medal(1,0,0)
 case 35:quote(["\u{201C}A quote on two","lines.\u{201D}"],60,80,300,620,80)
 case 36:bars([("One",0.3,"30"),("Two",0.6,"60"),("Three",1,"100")],460,360,1000,480,1,1)
 case 37:card(960,600,1300,760,1);curve({u in u*u},480,380,900,420,0.8,1,"Time","Growth")
 default:break}
 lower("lower()","Its second line",74.5,75.9)
//== END
