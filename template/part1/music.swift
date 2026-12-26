// chords: (start, notes). Ready made: Dm Bb F C Gm Am D5
let chords:[(Double,[Double])]=[(0,F),(A(0),Dm),(A(1),Bb),(A(1,1),F),(A(2),Gm),(A(2,1),C),(B(2,1),F)]
// how open the pad sounds, 0 to about 230
func bright(_ T:Double)->Double{180*ss(A(2),B(2,1),T)}
// soft heartbeat: (from, to, loudness)
let pulses:[(Double,Double,Double)]=[(A(1),A(2)-0.2,0.16)]
// the last fade: (from, to). Leave a second of silence at the very end of a film
let ending=(DUR-1.6,DUR-0.1)
// effects, tied to the same sentence times as the picture
func events(){
riser(0,1.0,0.16);impact(1.0,0.9);whoosh(A(0)-0.4,1.8,0.10,-1)
for (i,f) in [349.23,440.0,523.25,587.33,698.46,880.0].enumerated(){pluck(mixT(0,0,0.45)+Double(i)*0.12,f,0.050,0.2+0.12*Double(i))}
leak(A(1)+0.4,A(2)-0.3,4,7,0.024);impact(A(1,1)+0.1,0.5)
impact(A(2)+0.4,0.4);riser(mixT(2,0,0.30),mixT(2,0,0.80)-mixT(2,0,0.30),0.14);impact(mixT(2,0,0.80),0.7)
wind(A(2,1)-0.3,DUR-1.0,0.030);bell(mixT(2,1,0.55),349.23,0.05)
}
