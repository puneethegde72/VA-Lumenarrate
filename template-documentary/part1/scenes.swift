// A working example of the documentary look. About one shot for every sentence, each cut on the voice
// Facts: Datta and Bajpai (2024), Scientific Reports 14, 8054
//== KIT documentary
//== TOP
//== FRAME
 if on(A(1),A(1,1)){u.birth=1;u.gs=1.08;u.wP=Float(1.15*w(A(1),A(1,1)-0.1));u.lon=Float((62+10*ss(A(1)-0.5,A(1)+3,t))*Double.pi/180);u.wStar=0.35}
//== OVERLAY
 begin(c,t)
 let c1=A(1)-0.3,c2=A(1,1)-0.3,c3=A(2)-0.3,c4=A(2,1)-0.2,c5=A(3)-0.4,c6=A(3,1)-0.35
 // 1 an eye comes out of the dark, then the date
 shot(0,c1){q in eyeOpens(ss(0.3,2.2,t),30+8*q,moonlit);shout("47 MILLION YEARS AGO",84,960,90,ss(mixT(0,0,0.10),mixT(0,0,0.25),t),0xFFC46A,8)}
 // 2 the globe is drawn in FRAME. Only the words are here
 shot(c1,c2){q in shout("WESTERN INDIA",90,960,70,ss(mixT(1,0,0.45),mixT(1,0,0.62),t),0xFFC46A,8)}
 // 3 the backbone, lit by a scan
 shot(c2,c3){q in night(0x07131F,0x02050A);floorGrid(280,0x3A6C92,0.20,t);let S=Spine([(-260,300),(120,430),(480,690),(880,740),(1240,560),(1580,440),(2180,660)],240),x = -100+2200*q;view(1.02+0.05*q,960,560){bones(S,{u in 110+70*sin(Double.pi*u)},44,0x6CC4F2,1){u in S.pos(u*S.len,0,{_ in 1}).0<x ? 1:0.16}};glowLine(poly([(x,-10),(x,1090)],false),0xFFA83A,4,0.95);edgeDark(0.6);lower("Snake backbone","Illustration",c2+0.4,c3-0.2)}
 // 4 to scale
 shot(c3,c5){q in night(0x081422,0x03060B);floorGrid(330,0x4A86B4,0.26,t);let m=104.0,x0=170.0,y0=250.0,g=ss(c3,mixT(2,0,0.8),t),b=ss(c4,c4+0.5,t);ruler(x0,y0,m,16);C.saveGState();C.clip(to:CGRect(x:0,y:0,width:x0+m*16*g,height:1080));let V=profile(x0,690,m*15.2-94,118,t);giant(V.0,V.1,moonlit,11,rim:1.35);let e=V.0.end;giantHead((e.0+36,e.1),0,0.98,moonlit,t:t);C.restoreGState();shout("11 to 15 METRES",130,960,836,ss(mixT(2,0,0.55),mixT(2,0,0.75),t),0xFFC46A,6);rangeMark(x0+m*10.9,x0+m*15.2,470,770,g);fill(CGPath(roundedRect:CGRect(x:x0,y:y0+30,width:m*12*b,height:70),cornerWidth:14,cornerHeight:14,transform:nil),0xE8A21E,b);txt("School bus, about 12 m",32,"Bold",x0+30,y0+48,.l,b,col:nsc(0x1A1410));person(x0+m*13.2,y0+2,m*1.7,0xE8EEF2,g);edgeDark(0.42)}
 // 5 its world, then the wait and the end
 shot(c5,c6){q in view(1.10-0.06*q,960,540){swamp(t,-60+60*q)};edgeDark(0.6);words2("a patient","HUNTER",880,ss(mixT(3,0,0.5),mixT(3,0,0.7),t),0xFFC46A)}
 shot(c6,DUR+1){q in night(0x0B1B24,0x010304);add{glowOval(1500,900,900,620,0x3E7C92,0.24)};view(1.02+0.05*q,960,540){giant(Spine([(-620,150),(-340,350),(-60,440),(250,456),(735,542)],150),{u in 232-20*ss(0.55,1,u)},moonlit,34);giantHead((1080,560),0.02+0.008*sin(t*0.7),8.7,moonlit,t:t,tongue:0.55*flick(t,0.4))};mist(t,60,0x16323C,0.32,60);dust(t,50,0x9FD8E8,0.30);edgeDark(0.72);whole(0x000000,ss(DUR-1.1,DUR-0.15,t))}
//== END
