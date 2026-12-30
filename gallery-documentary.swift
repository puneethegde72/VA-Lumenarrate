// The values that drew gallery-documentary.png: one shot every 2 seconds
//== KIT documentary
//== TOP
let names=["eyeOpens","giant + giantHead","giant: boa colours","coils","bones + floorGrid","ruler + profile + rangeMark","swamp","drawers + lamp","label + lamp","relic (a cutout)","vertebra","words2 + shout"]
let demo:CGImage={let g=ctx(700,640),k=C;C=g;vertebra(350,310,2.9,glow:0);C=k;return g.makeImage()!}()
//== FRAME
 _=0
//== OVERLAY
 begin(c,t)
 let s=Int(t/2)
 func at(_ i:Int,_ f:(Double)->Void){shot(Double(i)*2,Double(i)*2+2,f)}
 at(0){q in eyeOpens(0.45+0.55*q,32,moonlit)}
 at(1){q in night(0x0B1B24,0x020507);add{glowOval(1500,900,900,620,0x3E7C92,0.24)};giant(Spine([(-620,120),(-340,330),(-60,420),(250,436),(735,522)],150),{u in 232-20*ss(0.55,1,u)},moonlit,34);giantHead((1080,540),0.02,8.7,moonlit,t:t,tongue:0.5);mist(t,60,0x16323C,0.32,60);dust(t,50,0x9FD8E8,0.3);edgeDark(0.7)}
 at(2){q in night(0x24140A,0x050201);giant(Spine([(2560,60),(2300,300),(2020,450),(1760,470),(1310,560)],150),{u in 262-24*ss(0.55,1,u)},boa,36);giantHead((960,560),-0.03,9.4,boa,t:t,mirror:true);dust(t,50,0xFFC38A,0.4);edgeDark(0.7)}
 at(3){q in coils(q,1-0.6*q,moonlit)}
 at(4){q in night(0x07131F,0x02050A);floorGrid(280,0x3A6C92,0.2,t);let S=Spine([(-260,300),(120,430),(480,690),(880,740),(1240,560),(1580,440),(2180,660)],240);bones(S,{u in 110+70*sin(Double.pi*u)},44,0x6CC4F2,1){u in u<0.62 ? 1:0.16};glowLine(poly([(1330,-10),(1330,1090)],false),0xFFA83A,4,0.95);edgeDark(0.6)}
 at(5){q in night(0x081422,0x03060B);floorGrid(330,0x4A86B4,0.26,t);ruler(170,250,104,16);let V=profile(170,640,1486,118,t);giant(V.0,V.1,moonlit,11,rim:1.35);giantHead((V.0.end.0+36,V.0.end.1),0,0.98,moonlit,t:t);rangeMark(170+104*10.9,170+104*15.2,420,760,1);person(230,252,177,0xE8EEF2,1);edgeDark(0.42)}
 at(6){q in swamp(t,0);edgeDark(0.6)}
 at(7){q in night(0x0A0705,0x040302);C.saveGState();C.translateBy(x:-300,y:-60);drawers(9,8,t);C.restoreGState();lamp(980,620);dust(t,40,0xFFD8A0,0.45);edgeDark(0.6)}
 at(8){q in night(0x1A110A,0x060403);label("SPECIMEN","CROCODILE",9);lamp(930,560,1050)}
 at(9){q in night(0x0A141C,0x020406);relic(demo,960,560,700,-0.05,0.25+0.4*q);dust(t,40,0xFFC88A,0.35);edgeDark(0.72);credit("Name the photographer and the licence here",1)}
 at(10){q in night(0x08111D,0x020408);vertebra(960,570,3.6);edgeDark(0.45)}
 at(11){q in night(0x0B1B24,0x020507);words2("only","27 BONES",640,1,0xFFC46A);shout("TITANOBOA",150,960,360,1,0xFFB060,14);edgeDark(0.6)}
 if s<names.count{txt(names[s],44,"Bold",50,40,.l,1)}
//== END
