// A working example of a tall Short: the subject in the first picture, one picture for each idea, the full answer at the end
// Facts: Datta and Bajpai (2024), Scientific Reports 14, 8054
//== KIT documentary
//== KIT short
//== TOP
//== FRAME
 u.wStar=0 // space scenes go here. X runs from -1 to 1 and Y from -1.78 to 1.78
//== OVERLAY
 begin(c,t)
 let c1=A(1)-0.12,c2=A(1,1)-0.12,c3=A(2)-0.12,c4=A(2,1)-0.12,c5=A(3)-0.12
 // the snake, a bus and a person at one scale. len is metres. m is pixels for one metre
 func scale(_ grow:Double,_ bus:Double,_ q:Double){night(0x0A1A2A,0x03060B);floorGrid(700,0x4A86B4,0.22,t);let m=61.0,x0=70.0;let V=profile(x0,1130,m*15.0-60,92,t);C.saveGState();C.clip(to:CGRect(x:0,y:0,width:x0+m*16*grow,height:1920));giant(V.0,V.1,moonlit,10,rim:1.35);let e=V.0.end;giantHead((e.0+24,e.1),0,0.74,moonlit,t:t,tongue:flick(t,0.3));C.restoreGState()
  fill(CGPath(roundedRect:CGRect(x:x0,y:760,width:m*12*bus,height:120),cornerWidth:18,cornerHeight:18,transform:nil),0xE8A21E,bus);for i in 0..<9{fill(CGPath(roundedRect:CGRect(x:x0+30+Double(i)*74,y:815,width:54,height:42),cornerWidth:6,cornerHeight:6,transform:nil),0x1A2A36,0.85*bus*(Double(i) < 9*bus ? 1:0))};for X in [150.0,620]{fill(oval(x0+X,760,30,30),0x10161C,bus);fill(oval(x0+X,760,12,12),0x8A949C,bus)};txt("Bus, about 12 m",38,"DemiBold",x0,664,.l,bus,col:nsc(0xFFC46A));person(x0+m*13.1,742,m*1.7,0xE8EEF2,1)}
 // 1 the subject fills the first picture: no title card, no fade. slice() shows a strip of a wide film shot. Then the size, on the words "school bus"
 let cut=mixT(0,0,0.52)
 shot(-1,cut){q in slice(1010+40*q,1.0+0.06*q){night(0x0B1B24,0x010304);add{glowOval(1300,900,800,520,0x3E7C92,0.34)};giant(Spine([(-620,150),(-340,350),(-60,440),(250,456),(735,542)],150),{u in 232-20*ss(0.55,1,u)},moonlit,34);giantHead((1080,560),0.02,8.7,moonlit,t:t,tongue:0.55*flick(t,0.2));mist(t,60,0x16323C,0.32,60)};dust(t,40,0x9FD8E8,0.30);edgeDark(0.45);txt("Illustration",28,"Medium",70,520,.l,0.75);hookText("WE ONLY HAVE ITS BACK",1610)}
 shot(cut,c1){q in view(1.02+0.05*q,540,960){scale(1,1,q)};edgeDark(0.45);hookText("WE ONLY HAVE ITS BACK",1610)}
 // 2 the head goes missing
 shot(c1,c2){q in night(0x07131F,0x02050A);view(1.35+0.12*q,620,960){let V=profile(-640,960,1200,120,t);giant(V.0,V.1,moonlit,11,rim:1.35);let e=V.0.end;C.saveGState();C.setLineDash(phase:t*20,lengths:[16,13]);stroke(oval(e.0+96,e.1+4,120,74),0xFFC46A,5,0.55+0.35*sin(t*5));C.restoreGState();txt("?",120,"Heavy",e.0+96,e.1-78,.c,1,col:gold)};mist(t,520,0x16323C,0.30,60);edgeDark(0.6);hookText("NEVER FOUND",1420,ss(mixT(1,0,0.55),mixT(1,0,0.72),t),0xFFC46A)}
 // 3 the twenty-seven bones, lit one after another
 shot(c2,c3){q in night(0x07131F,0x02050A);let S=Spine([(300,110),(470,370),(760,600),(700,860),(380,1030),(420,1260),(760,1440)],240),k=ss(c2,mixT(1,1,0.8),t);view(1.0+0.04*q,540,960){bones(S,{u in 74+40*sin(Double.pi*u)},27,0x6CC4F2,1){u in u<k ? 1:0.14}};edgeDark(0.55);shout("27 BONES",130,490,1560,ss(mixT(1,1,0.45),mixT(1,1,0.62),t),0xFFC46A,4)}
 // 4 the question, then the comparison with a living snake
 shot(c3,c4){q in night(0x081422,0x03060B);vertebra(540,960,2.7+0.3*q);edgeDark(0.55);hookText("HOW BIG?",1480)}
 shot(c4,c5){q in night(0x081422,0x03060B);let g=ss(c4,c4+0.5,t),h=ss(mixT(2,1,0.50),mixT(2,1,0.72),t);let a=profile(70,1270,500,46,t);giant(a.0,a.1,boa,8);let e=a.0.end;giantHead((e.0+10,e.1),0,0.32,boa,t:t);vertebra(850,1270,0.72);txt("Living snake",44,"DemiBold",70,1380,.l,g)
  let b=profile(70,860,570,100,t);C.saveGState();C.setAlpha(h);giant(b.0,b.1,moonlit,10,rim:1.3);C.restoreGState();vertebra(850,860,1.15);txt("Vasuki",44,"DemiBold",70,1020,.l,g);for y in [1270.0,860]{glowLine(poly([(735,y),(690,y)],false),0xFFC46A,4,0.8*g)};txt("Illustration, not to scale",28,"Medium",70,660,.l,0.75);edgeDark(0.45)}
 // 5 the answer, complete, over the first picture, so the Short runs back into its start
 shot(c5,DUR+1){q in view(1.0+0.05*(1-q),540,960){scale(ss(c5-0.1,mixT(3,0,0.5),t),1,q)};edgeDark(0.45);shout("11 to 15 m",150,490,1400,ss(mixT(3,0,0.42),mixT(3,0,0.58),t),0xFFC46A,2)}
//== END
