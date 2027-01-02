// a pulse from the first second, a hit on the turn and one on the answer. The sound stops short, so the video can run again
let chords:[(Double,[Double])]=[(0,Dm),(A(1),Bb),(A(2),Gm),(A(3),Dm)]
func bright(_ T:Double)->Double{70+110*ss(A(1),B(2,1),T)}
let pulses:[(Double,Double,Double)]=[(0.2,A(3)-0.3,0.20)]
let ending=(DUR-0.5,DUR-0.02)
func events(){
impact(0.05,0.7);whoosh(A(1)-0.3,0.4,0.10,1);impact(mixT(1,0,0.6),0.5)
dial(A(1,1),mixT(1,1,0.8));whoosh(A(2)-0.3,0.4,0.08,-1)
riser(mixT(2,1,0.5),A(3)-mixT(2,1,0.5),0.16);impact(mixT(3,0,0.45),0.9)
}
