// A(p,k) and B(p,k): start and end of sentence k in paragraph p. mixT(p,k,f): a point inside it. t: seconds. DUR: length.
//== TOP      top-level functions and images
let spectrum:[(Double,Double,Double)]=[(1,0.16,0.10),(1,0.52,0.12),(1,0.88,0.22),(0.25,0.85,0.35),(0.22,0.55,1),(0.45,0.28,0.95)]
//== FRAME    GPU scenes: set fields of u, x, y. on(a,b) says when, w(a,b) gives a fade in and out
 if t<A(1){let o=ss(0,1.0,t)*(1-ss(A(1)-0.4,A(1),t));let k=ss(A(0)-0.4,A(0)+1.2,t);star(o,-1.15*k,0.10,0.34-0.12*k,0.0,1.1);u.wStar=Float(0.35*o);hit(1.0,0.4,0.25)}
 if on(A(1),A(2)){let o=w(A(1),A(2));u.wStar=Float(0.25*o)}
 if on(A(2),A(2,1)){u.wStar=Float(0.25*w(A(2),A(2,1)))}
 if t>=A(2,1)-0.35{y.sea=Float(1.25*ss(A(2,1)-0.3,A(2,1)+0.6,t))}
//== OVERLAY  drawing on top, 1920x1080, y up. vis(a,b) fades, lower(title,sub,a,b) is a caption-free lower third
 // the voice starts after 1 second (lead.txt), so the title sits over the moving picture instead of a title card
 txt("WHY THE SUNSET IS RED",72,"Bold",960,930,.c,env(A(0)+0.3,B(0,0),t),kern:4)
 let sp=vis(A(0),A(1));if sp>0{let g=ss(mixT(0,0,0.45),mixT(0,0,0.95),t);line((480,594),(960,594),10,sp*ss(A(0)+0.3,A(0)+1.0,t),wh);for (i,q) in spectrum.enumerated(){let e=960+640*g,Y=594+(Double(i)-2.5)*(-92)*g;line((960,594),(e,Y),14,sp*min(1,g*3),NSColor(srgbRed:q.0,green:q.1,blue:q.2,alpha:1))}};lower("White light","A mixture of every colour",A(0)+0.6,A(1)-0.2)
 // red goes straight through, blue is knocked in every direction
 let sc=vis(A(1),A(2));if sc>0{for i in 0..<90{let X=520+900*hs(i,1),Y=330+560*hs(i,2);c.setFillColor(ice.withAlphaComponent(0.25*sc).cgColor);c.fillEllipse(in:CGRect(x:X-5,y:Y-5,width:10,height:10))};for i in 0..<70{let ph=(t*(0.22+0.10*hs(i,3))+hs(i,4)).truncatingRemainder(dividingBy:1);let Y0=370+480*hs(i,5),red=i%3==0;let X=100+1800*ph;let hitX=560+720*hs(i,6);if red||X<hitX{glowDot(X,Y0,26,sc*min(1,ph*8),red ? NSColor(srgbRed:1,green:0.22,blue:0.10,alpha:1):NSColor(srgbRed:0.25,green:0.50,blue:1,alpha:1))}else{let a=hs(i,7)*6.2832,r=(X-hitX)*0.9;glowDot(hitX+r*cos(a),Y0+r*sin(a),26,sc*(1-lin(200,900,r)),NSColor(srgbRed:0.25,green:0.50,blue:1,alpha:1))}}};lower("Blue scatters most","Red mostly passes straight through",A(1)+0.6,A(1,1)-0.1);lower("A blue sky","",A(1,1)+0.3,A(2)-0.2)
 let ab=vis(A(2),A(2,1));bars([("Noon",0.12,"Less air"),("Sunset",1.0,"Much more air")],560,380,800,430,ss(A(2)+0.4,mixT(2,0,0.80),t),ab);txt("Not to scale",24,"Medium",1360,300,.r,ab*0.7);lower("Air the light must cross","",A(2)+0.5,A(2,1)-0.2)
 lower("The red is what remains","",mixT(2,1,0.55),DUR-1.6)
 txt("Computer visualisation",22,"Medium",1840,48,.r,env(A(0),DUR-1.4,t)*0.72,kern:0.3)
//== END
