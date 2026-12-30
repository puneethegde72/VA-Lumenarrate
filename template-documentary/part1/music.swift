// low and tense: a held chord, a pulse that grows, a hit on each reveal, and near silence for the wait
let chords:[(Double,[Double])]=[(0,Dm),(A(1),Bb),(A(1,1),Gm),(A(2),Dm),(A(2,1),Bb),(A(3),Gm),(A(3,1),Dm)]
func bright(_ T:Double)->Double{40+130*ss(A(1),B(2,1),T)*(1-ss(A(3),A(3,1),T))}
let pulses:[(Double,Double,Double)]=[(A(1),A(3)-0.2,0.18),(A(3,1)-0.2,DUR-1.4,0.12)]
let ending=(DUR-1.6,DUR-0.1)
func events(){
riser(0.2,1.9,0.18);impact(2.2,0.8)
whoosh(A(1)-0.5,0.6,0.10,1);whoosh(A(1,1)-0.5,0.6,0.10,-1);dial(A(1,1),A(2)-0.4)
riser(mixT(2,0,0.30),mixT(2,0,0.80)-mixT(2,0,0.30),0.16);impact(mixT(2,0,0.80),0.9);impact(A(2,1)-0.1,0.4)
wind(A(3)-0.3,DUR-1.0,0.030);bell(A(3)-0.1,146.83,0.05);impact(B(3,1)+0.3,0.9)
}
