// the shape of the frame. lumen.py puts other values above these lines for a tall 1080x1920 video
#ifndef HALFW
#define HALFW 960.
#define HALFH 540.
#define SIDEX 1.77778
#define SIDEY 1.
#define SPREAD(a,b) float2(a,b)
#endif
#include <metal_stdlib>
using namespace metal;
struct U{float t,sub,jx,jy, glow,wP,birth,morph, lon,relief,yaw,zoom, wE,rad,wS,dist, inc,az,roll,wG, gs,wStar,tr,trp, flash,fade,partK,seed, fov,look,u1,u2;};
struct P{float4 a,b,c;};
struct X{float d1x,d1y,d1r,d1w, d2x,d2y,d2r,d2w, wSw,swP,swR,wGr, grDepth,grAmp,grTc,grT, tilt,yaw,cam,wFo, foT,wOr,orT,wGa, gaS,gaA,gaTilt,wDf, dfTr,dfTrp,dfRed,rim;};
static float h31(float3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
static float3 h33(float3 p){return float3(h31(p),h31(p+17.3),h31(p+41.7));}
static float ns(float3 x){float3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);
 return mix(mix(mix(h31(i),h31(i+float3(1,0,0)),f.x),mix(h31(i+float3(0,1,0)),h31(i+float3(1,1,0)),f.x),f.y),
  mix(mix(h31(i+float3(0,0,1)),h31(i+float3(1,0,1)),f.x),mix(h31(i+float3(0,1,1)),h31(i+float3(1,1,1)),f.x),f.y),f.z);}
static float fbm(float3 p){float s=0,a=.5;for(int i=0;i<4;i++){s+=a*ns(p);p=p*2.03+7.1;a*=.5;}return s;}
static float streak(float2 p,float r,float tp){float w=6.6/pow(r,1.5);float an=atan2(p.y,p.x)-w*tp;return fbm(float3(cos(an)*2.2+20.,sin(an)*2.2+20.,r*3.2));}
static float4 disk(float3 p,float3 dir,float t){float r=length(p.xz);if(r<3.||r>11.)return 0;
 const float Q=5.;float a1=fract(t/Q),a2=fract(t/Q+.5);
 float n=mix(streak(p.xz,r,(a1-.5)*Q),streak(p.xz,r,(a2-.5)*Q),abs(a1*2.-1.));n=smoothstep(.22,.78,n);
 float e=smoothstep(3.,3.5,r)*(1.-smoothstep(6.5,11.,r));
 float v=sqrt(.5/max(r-1.,.5));float3 vd=normalize(float3(-p.z,0,p.x))*v;
 float g=sqrt(max(1.-1./r,.02))*sqrt(1.-v*v)/(1.+dot(dir,vd));
 float I=pow(3./r,2.1)*(.18+1.6*n)*e*pow(g,3.)*5.;float T=saturate(pow(3./r,.75)*g*1.05);
 float3 c=mix(float3(1.,.14,.015),float3(1.,.55,.18),smoothstep(.3,.85,T));c=mix(c,float3(1.,.88,.68),smoothstep(.8,1.2,T));
 return float4(c*I,saturate(e*(.8+.5*n)));}
static float3 stars(float3 d){float3 c=0;for(int k=0;k<2;k++){float s=k==0?55.:110.;float3 q=d*s,i=floor(q);float3 h=h33(i+float(k)*91.);
 if(h.x>.955){float3 o=.25+.5*h33(i+5.);float x=length(fract(q)-o);float b=pow(fract(h.y*7.7),5.)*1.6+.08;c+=b*exp(-x*x*(k==0?420.:160.))*mix(float3(1.,.82,.65),float3(.7,.83,1.),h.z);}}return c;}
static float3 milky(float3 d){float3 n=normalize(float3(.32,.90,-.20));float h=dot(d,n);float band=exp(-h*h*20.);float f=fbm(d*3.2+2.),g=fbm(d*8.5+7.);float du=smoothstep(.40,.66,g)*exp(-h*h*70.)*.88;float3 c=mix(float3(1.,.72,.48),float3(.55,.66,1.),f)*band*(.03+.75*f*f)*(1.-du);
 for(int k=0;k<2;k++){float s=k==0?150.:270.;float3 q=d*s,i=floor(q);float3 r=h33(i+float(k)*37.);if(r.x>1.-.34*band-.02){float3 o=.25+.5*h33(i+9.);float x=length(fract(q)-o);c+=(.08+1.1*pow(fract(r.y*9.1),6.))*exp(-x*x*(k==0?150.:70.))*mix(float3(1.,.80,.62),float3(.72,.84,1.),r.z)*(1.-.7*du);}}return c;}
static float3 bgS(float3 d,constant U&u){return stars(d)+(u.u2>0.?u.u2*milky(d):float3(0));}
static float3 hole(float2 p,constant U&u,float jit){
 float3 ro=u.dist*float3(sin(u.inc)*cos(u.az),cos(u.inc),sin(u.inc)*sin(u.az)),f=-normalize(ro);
 float3 e1=float3(-sin(u.az),0,cos(u.az)),up=normalize(cross(e1,f));if(up.y<0)up=-up;float3 rt=cross(f,up);
 float cr=cos(u.roll),sr=sin(u.roll);p=float2(p.x*cr-p.y*sr,p.x*sr+p.y*cr);
 f=normalize(f*cos(u.look)+rt*sin(u.look));rt=normalize(cross(f,up));float3 d=normalize(f*u.fov+rt*p.x+up*p.y),x=ro;float R=30.;
 if(u.dist>R){float b=dot(x,d),D=b*b-dot(x,x)+R*R;if(D<0.)return bgS(d,u);x+=d*(-b-sqrt(D));}
 float3 hv=cross(x,d);float h2=dot(hv,hv);float3 col=0;float tr=1;bool in=false;float lim=max(length(x)+2.,14.);
 for(int i=0;i<320;i++){float r=length(x);if(r<1.01){in=true;break;}if(r>lim&&dot(x,d)>0.)break;
  float dt=clamp(.07*r,.02,1.2);if(i==0)dt*=jit;if(abs(x.y)<dt*1.5&&r<13.)dt=min(dt,.16);
  d+=-1.5*h2*x/pow(r,5.)*dt;float3 nx=x+d*dt;
  if(x.y*nx.y<0.){float k=x.y/(x.y-nx.y);float4 c=disk(mix(x,nx,k),normalize(d),u.t);c*=u.u1;col+=tr*c.rgb;tr*=1.-c.a*.97;if(tr<.02)break;}x=nx;}
 if(!in&&tr>.02)col+=tr*bgS(normalize(d),u);return min(col,8.);}
static float3 rx(float3 p,float a){float c=cos(a),s=sin(a);return float3(p.x,p.y*c-p.z*s,p.y*s+p.z*c);}
static float3 ry(float3 p,float a){float c=cos(a),s=sin(a);return float3(p.x*c+p.z*s,p.y,-p.x*s+p.z*c);}
struct Y{float wPg,pgTilt,pgRot,pgYaw, pgX,pgY,pgZ,pgW, pgH,pgU,pgV,lx, ly,lz,lI,pgKind, wLs,lsG,lsX,lsY, lsR,sx,sy,sr, sw,sTemp,wWv,wHl, hlKind,hlX,hlF,wSn, wCa,caI,cx,cy, cs,fs,sb,sea, s2x,s2y,s2r,s2w, s2T,s2b,red,red2, lump,lump2,spin,spin2, elW,elR,elJ,twist, nvW,nvR,duW,duR, clW,clR,clT,clC, hsW,pzW,pzT,ex1, fbW,fbX,fbY,fbS, fwW,fwX,fwY,fwR;};
static float3 sunD(float2 p,float r,float t,float tp,float rd,float lp,float sp){float an=atan2(p.y,p.x);r*=1.+lp*((ns(float3(cos(an)*1.5+4.,sin(an)*1.5+4.,t*.25))-.5)*1.1+(ns(float3(cos(an)*3.3+9.,sin(an)*3.3,t*.3))-.5)*.5);float l=length(p);
 float3 a=mix(float3(1.,.36,.06),float3(.35,.6,1.),tp),h=mix(float3(1.,.60,.20),float3(.75,.88,1.),tp);a=mix(a,float3(.75,.05,.01),rd);h=mix(h,float3(.95,.12,.03),rd);
 if(l<r){float z=sqrt(1.-l*l/(r*r));float3 n=float3(p/r,z);float cs=cos(sp),sn=sin(sp);n=float3(n.x*cs+n.z*sn,n.y,-n.x*sn+n.z*cs);float g=fbm(n*5.+float3(t*.10,0,t*.05)),g2=fbm(n*19.+t*.15);float band=abs(sp)>0.?smoothstep(.35,.75,fbm(n*float3(2.2,2.2,2.2)+3.))*.9+.35:1.;return mix(a,h,z*z)*(.22+.95*z)*(.22+.95*g+.55*g2)*band;}
 return a*(exp(-(l-r)/(r*.16+.006))*.75+.10*r/(l*l*3.+.05)*exp(-(l-r)*1.2));}
static float3 seaC(float2 p,float t){float hz=-.16;float2 q=p;float w=0;if(p.y<hz){float d=hz-p.y;w=1;float k=1./(d+.05);float rp=(ns(float3(p.x*k*1.6+t*.25,log(d+.03)*11.+t*.9,1.))-.5)+(ns(float3(p.x*k*4.-t*.3,log(d+.03)*23.+t*1.4,5.))-.5)*.6;q=float2(p.x+rp*.06,hz+d*1.05+rp*(.05+.30*d));}
 float y=q.y-hz;float3 c=mix(float3(.30,.12,.05),float3(.020,.035,.085),smoothstep(0.,.62,y));c=mix(c,float3(.006,.010,.030),smoothstep(.4,1.2,y));float2 m=q-float2(.78,hz+.10);float l=length(m*float2(1.,1.25));c+=float3(1.,.42,.12)*(exp(-l*3.2)*.55+smoothstep(.075,.066,length(m))*1.6);
 float cl=fbm(float3(q.x*1.3+t*.012,y*6.,2.));c+=float3(.30,.12,.06)*smoothstep(.50,.78,cl)*exp(-y*2.6)*.7;if(w<.5)c+=stars(normalize(float3(p.x*.8,p.y*.8,1.7)))*smoothstep(.25,.8,y);else c*=mix(.62,.30,saturate((hz-p.y)*1.1));return c;}
static float3 novaC(float2 p,float R,float t){float l=length(p);float2 d=p/max(l,1e-4);float n=fbm(float3(d*2.6+5.,R*1.2)),n2=fbm(float3(d*7.+3.,l*5.-R*3.));float rr=R*(.82+.42*n);float s=(l-rr)/(R*.13+.006);float shell=exp(-s*s)*(.35+1.5*n2);float in=smoothstep(rr,rr*.2,l)*(.25+1.1*fbm(float3(p*7./(R+.2),t*.2)))*.55;float f=1./(1.+R*1.5);
 float3 c=mix(float3(1.,.30,.10),float3(.55,.75,1.),n2)*shell*2.6*f+float3(1.,.48,.20)*in*1.5*f;return c+float3(1.,.85,.65)*exp(-l*l*60.)*3.*exp(-R*2.2)+float3(1.,.6,.3)*exp(-l*2.6)*.7*exp(-R*1.6);}
static float3 dustC(float2 p,float R,float t){float l=length(p)/R;float w=fbm(float3(p*2.4+float2(t*.03,0),1.+t*.02));float2 q=p+.35*float2(w-.5,fbm(float3(p*2.4+7.,t*.02))-.5);float a=fbm(float3(q*5.,2.+t*.015)),b=fbm(float3(q*11.,4.));float d=smoothstep(.25,.85,a+.25*b)*exp(-l*l*1.5);return mix(float3(.45,.06,.03),float3(1.,.45,.16),saturate(a*1.3-.2)*exp(-l*l*1.1))*d*1.25+float3(1.,.35,.12)*exp(-l*l*7.)*.40;}
static float3 persC(float2 p,float k,float t){float2 q=p-float2(0,.05);float2 wv=float2(fbm(float3(p*1.9,1.+t*.02)),fbm(float3(p*1.9+5.,2.)))-.5;q+=wv*.16;float l=length(q*float2(1.,1.12));float g=fbm(float3(q*3.2,t*.04));float base=.95*exp(-l*2.1)+.35*exp(-l*l*22.);
 float an=atan2(q.y,q.x);float rip=sin(l*46.-t*2.6+.6*sin(an*2.+1.)+1.6*g);base*=1.+k*.42*rip*smoothstep(.10,.22,l)*exp(-l*1.1);float2 a=q-float2(-.15,.055),b=q-float2(.14,-.075);float cav=1.-.72*exp(-dot(a,a)*210.)-.72*exp(-dot(b,b)*230.);base*=cav*(.62+.75*g);
 float3 c=mix(float3(.28,.16,.85),float3(1.,.30,.42),smoothstep(.10,.42,base));c=mix(c,float3(1.,.72,.38),smoothstep(.42,1.0,base));return c*base*1.5+float3(1.,.8,.6)*exp(-l*l*900.)*1.6;}
static float3 horseC(float2 p,float t){float2 q=p-float2(0,.07);float l=length(q*float2(1.,1.06));float3 c=float3(1.,.55,.26)*(1.25/pow(1.+pow(l/.055,2.),1.25))+float3(1.,.35,.12)*exp(-l*6.)*.25;float an=atan2(q.y,q.x);float R=.40+.018*sin(an*2.+.7);float gap=smoothstep(.30,.62,abs(atan2(sin(an+.75),cos(an+.75))));
 float cl=fbm(float3(cos(an)*3.4+4.,sin(an)*3.4+4.,l*3.)),c2=fbm(float3(cos(an)*9.+4.,sin(an)*9.+4.,l*16.));float w=.017+.022*cl;float d=(l-R)/w;c+=mix(float3(.25,.50,1.),float3(.75,.90,1.),c2)*exp(-d*d)*gap*(.25+2.6*cl*cl+1.2*c2*c2);c+=float3(.3,.5,1.)*exp(-abs(l-R)*22.)*.12*gap;return c;}
static float3 fireC(float2 p,float s,float t){float2 q=p/s;float3 gw=float3(1.,.30,.06)*.22*exp(-dot(q-float2(0,.25),q-float2(0,.25))*2.2);float w=.44;float xx=q.x/w;if(abs(xx)>1.6||q.y<-.25||q.y>1.5)return gw;float2 a=float2(q.x*4.2+.35*sin(q.y*5.-t*3.),q.y*2.4-t*1.9);float n=fbm(float3(a,t*.35)),n2=fbm(float3(a*2.3+4.,t*.6));float H=.30+.75*pow(saturate(1.-xx*xx),.8)*(.55+.9*fbm(float3(q.x*3.,t*.9,2.)));float v=q.y/H;float f=(1.05-v)*(.55+1.1*n)+.55*(n2-.5)-.30*xx*xx;f*=smoothstep(-.22,.02,q.y)*smoothstep(1.5,.75,abs(xx));float k=smoothstep(.42,1.05,f);
 return mix(float3(.9,.10,.01),mix(float3(1.,.42,.06),float3(1.,.86,.42),smoothstep(.55,1.,k)),smoothstep(.05,.5,k))*k*1.9+gw;}
static float3 wallC(float2 p,float R,float t){float l=length(p);if(l<R*.9)return 0;float an=atan2(p.y,p.x);float2 d=float2(cos(an),sin(an));float n=fbm(float3(d*3.4+2.,l*6.-t*1.7)),n2=fbm(float3(d*8.5+5.,l*13.-t*2.9));float e=(l-R)/(R*(.22+.55*n));float f=exp(-e*1.7)*(.35+1.5*n2);return mix(float3(1.,.18,.02),float3(1.,.80,.36),smoothstep(.35,1.1,f))*f*2.1+float3(1.,.35,.08)*.35*exp(-(l-R)*3.2);}
static float3 pageC(float2 p,constant Y&y,texture2d<float> pg,float t){constexpr sampler s(filter::linear,address::clamp_to_edge);
 float3 ex=rx(ry(float3(cos(y.pgRot),sin(y.pgRot),0),y.pgYaw),-y.pgTilt),ey=rx(ry(float3(-sin(y.pgRot),cos(y.pgRot),0),y.pgYaw),-y.pgTilt);float3 n=cross(ex,ey);if(n.z<0)n=-n;
 float3 C=float3(y.pgX,y.pgY,-y.pgZ),d=float3(p,-1.8);float dn=dot(d,n);if(abs(dn)<1e-4)return 0;float k=dot(C,n)/dn;if(k<=0)return 0;float3 P=k*d;float2 q=float2(dot(P-C,ex),dot(P-C,ey));
 float3 Lp=C+ex*y.lx+ey*y.ly+n*y.lz;float3 l=Lp-P;float d2=dot(l,l);float fl=1.+.07*sin(t*9.1)+.05*sin(t*14.7+1.)+.05*(ns(float3(t*6.,1,1))-.5);float I=y.lI*fl*max(dot(normalize(l),n),0.)/(d2+.15);
 float3 lc=y.pgKind>1.5?float3(.95,.95,.88):float3(1.,.66,.34);float2 u=q/float2(y.pgW,y.pgH);
 float2 e=abs(u)-1.;float sh=1.-.55*exp(-max(max(e.x*y.pgW,e.y*y.pgH),0.)*9.);
 if(max(e.x,e.y)<0.){float2 uv=float2((u.x*.5+.5)*y.pgU,(.5-u.y*.5)*y.pgV);float3 tx=pg.sample(s,uv).rgb;
  if(y.pgKind>1.5){float dust=fbm(float3(q*3.,4.))*.10+fbm(float3(q.x*22.,q.y*4.,8.))*.05;float gr=.75+.5*h31(float3(floor(q*420.),3.));return (float3(.020,.040,.034)*(1.+3.*dust)+float3(.05)*dust+tx*tx*gr*1.1)*I*lc;}
  float f=fbm(float3(q*5.,1.)),f2=ns(float3(q*70.,2.));float ed=smoothstep(0.,.16,-max(e.x*y.pgW,e.y*y.pgH));float3 pa=float3(.90,.76,.55)*(.72+.36*f+.08*f2)*mix(float3(.62,.48,.34),float3(1.),ed);
  return tx*pa*I*lc;}
 if(y.pgKind>1.5)return float3(.05,.032,.02)*(.6+.8*fbm(float3(q.x*2.,q.y*14.,3.)))*I*lc;
 float w=fbm(float3(q.x*1.6,q.y*11.+.8*sin(q.x*1.3),5.)),g=ns(float3(q.x*5.,q.y*90.,1.));return float3(.20,.095,.040)*(.35+1.1*w+.25*g)*sh*I*lc;}
static float3 hills(float2 p,constant Y&y,float t){float3 c;float cold=y.hlKind;
 float3 top=mix(float3(.006,.012,.035),float3(.010,.016,.030),cold),low=mix(float3(.09,.11,.20),float3(.10,.12,.17),cold);c=mix(low,top,saturate((p.y+.25)*.95));
 c+=stars(normalize(float3(p.x*.9+y.hlX*.02,p.y*.9,1.7)))*1.3*smoothstep(-.1,.5,p.y)*(1.-.9*cold);
 if(cold<.5){float2 m=p-float2(-1.05,.52);float l=length(m);c+=float3(.75,.82,1.)*(smoothstep(.090,.084,l)*(.75+.35*fbm(float3(m*22.,2.)))+.16*exp(-l*4.5));}
 else c+=float3(1.,.50,.18)*y.hlF*exp(-pow((p.y+.18)*4.2,2.))*(.35+.65*exp(-pow((p.x-.55)*1.6,2.)));
 for(int i=0;i<5;i++){float f=float(i);float x=p.x+y.hlX*(.10+.22*f);float amp=mix(.17,.085,cold)*(1.-.09*f);float h=-.06-.155*f+amp*(fbm(float3(x*(.75+.28*f)+f*7.7,f*3.1,.5))-.45)*2.;
  float a=smoothstep(h+.004,h-.004,p.y);float3 g=mix(mix(float3(.055,.070,.13),float3(.004,.007,.012),f/4.),mix(float3(.13,.155,.21),float3(.045,.056,.078),f/4.)*(.75+.5*fbm(float3(x*5.,p.y*16.,f)))+float3(1.,.5,.2)*y.hlF*.05,cold);
  float rim=exp(-abs(h-p.y)*60.)*(1.-f*.17);g+=mix(float3(.05,.065,.12),float3(.09,.11,.15),cold)*rim;c=mix(c,g,a);}
 return c;}
static float3 candle(float2 p,constant Y&y,float t){float2 q=(p-float2(y.cx,y.cy))/y.cs;float3 c=0;
 float w=.17;float top=-.10+.03*cos(q.x*9.);if(q.y<top&&abs(q.x)<w){float s=q.x/w;float lit=exp(-(top-q.y)*2.6)*y.caI;c+=mix(float3(.16,.115,.07),float3(.10,.065,.035),abs(s))*(.10+.9*sqrt(1.-s*s))*(.35+.65*y.caI)+float3(1.,.50,.16)*lit*.75*sqrt(1.-s*s*.8);}
 if(abs(q.x-.008*sin(q.y*30.))<.011&&q.y>=top&&q.y<.055)c+=float3(.05,.03,.02)+float3(1.,.25,.03)*smoothstep(.02,.05,q.y)*(.25+.75*y.caI);
 if(y.caI>0.){float2 f=q-float2(0,.02);f.x+=(ns(float3(t*2.4,q.y*2.-t*2.,1.))-.5)*.10*saturate(f.y*2.)+.02*sin(t*7.)*f.y;float H=.62*(.6+.4*y.caI)*(1.+.05*sin(t*8.3));float v=f.y/H;if(v>-.05&&v<1.1){float ww=.105*pow(saturate(v+.05),.42)*pow(saturate(1.-v),.75)*1.75;float a=smoothstep(ww,ww*.35,abs(f.x));
   c+=y.caI*a*(mix(float3(.25,.30,.8),float3(1.,.68,.25),smoothstep(.0,.22,v))*2.2+float3(1.,.9,.6)*2.6*exp(-pow((v-.42)*3.1,2.))*smoothstep(ww*.8,0.,abs(f.x)));}
  float l=length((q-float2(0,.25))*float2(1.,.8));c+=y.caI*float3(1.,.46,.13)*(.38*exp(-l*2.4)+.10*exp(-l*.75))*(1.+.05*sin(t*9.));}
 float sm=saturate(1.-y.caI*3.);if(sm>0.&&q.y>.05){float yy=q.y-.05;float cx=.10*sin(yy*3.-t*1.5)*yy+.16*(ns(float3(yy*2.-t*.9,2.,1.))-.5)*yy;float d=abs(q.x-cx);c+=sm*float3(.30,.32,.38)*.42*exp(-pow(d/(.012+.05*yy),2.))*exp(-yy*.85)*(.4+.9*ns(float3(q.x*7.,yy*4.-t*1.4,4.)));}
 return c;}
static float3 waves(float2 p,float t){float r1=length(p-float2(-1.9,.34)),r2=length(p-float2(-1.9,-.34));float a=sin(r1*30.-t*7.)/sqrt(r1+.25),b=sin(r2*30.-t*7.)/sqrt(r2+.25);float I=pow(a+b,2.);float crest=pow(saturate((a+b)*.42),2.);
 float env=smoothstep(2.6,.6,length(p*float2(.8,1.)));return (mix(float3(.05,.16,.55),float3(1.,.62,.25),saturate(I*.28))*I*.16+float3(1.,.75,.4)*crest*.35)*env;}
kernel void scene(texture2d<float,access::read_write> o[[texture(0)]],constant U&u[[buffer(0)]],constant X&x[[buffer(2)]],constant Y&y[[buffer(3)]],texture2d<float> pg[[texture(1)]],uint2 g[[thread_position_in_grid]]){
 float2 p=(float2(g)+float2(u.jx,u.jy)-float2(HALFW,HALFH))/540.;p.y=-p.y;float r=length(p);float3 c=0;
 if(u.glow>0.)c+=u.glow*(float3(1.,.42,.08)*exp(-r*r*26.)*.9+float3(1.,.2,.03)*exp(-r*5.)*.35);
 if(u.flash>0.)c+=u.flash*(float3(1.,.34,.07)*exp(-r*2.2)*.8+float3(1.,.55,.2)*exp(-abs(p.y)*22.)*exp(-abs(p.x)*1.1)*.5);
 float gv=u.birth*(1.-smoothstep(0.,.35,u.morph))*u.wP;if(gv>0.){float R=.81*u.gs;float z=sqrt(max(0.,1.-r*r/(R*R)));c+=gv*(r<R?float3(.010,.028,.06)*(.35+z)+float3(.05,.16,.38)*pow(1.-z,3.)*.55:float3(.05,.16,.38)*.55*exp(-(r-R)*16./u.gs));}
 if(u.wS>0.)c+=u.wS*hole(p,u,h31(float3(float2(g),u.seed)));
 if(u.wG>0.){float2 q=p/u.gs;float e=length(q*float2(1.,1.13));float I=1.7/pow(1.+pow(e/.07,2.),1.12);
  float3 gc=mix(float3(1.,.8,.52),float3(1.,.46,.17),saturate(e*2.2));c+=u.wG*gc*I;
  float2 jd=float2(cos(.42),sin(.42));float a=dot(q,jd),b=dot(q,float2(-jd.y,jd.x));
  if(a>0.){float w=.004+.028*a;c+=u.wG*float3(.5,.72,1.)*exp(-b*b/(w*w))*exp(-a*3.4)*(.35+1.1*pow(ns(float3(a*26.,3.,1.)),2.))*1.3*smoothstep(0.,.05,a);}
  c+=u.wG*stars(normalize(float3(p*.8,1.6)))*1.2; c+=u.wG*stars(normalize(float3(q*.45,1.))+3.)*exp(-e*1.5)*.7*smoothstep(.2,1.,u.gs);}
 if(y.wPg>0.)c+=y.wPg*pageC(p,y,pg,u.t);
 if(y.wHl>0.)c+=y.wHl*hills(p,y,u.t);
 if(y.wCa>0.)c+=y.wCa*candle(p,y,u.t);
 if(y.wWv>0.)c+=y.wWv*waves(p,u.t);
 if(y.sw>0.)c+=y.sw*y.sb*sunD(p-float2(y.sx,y.sy),y.sr,u.t,y.sTemp,y.red,y.lump,y.spin);
 if(y.s2w>0.)c+=y.s2w*y.s2b*sunD(p-float2(y.s2x,y.s2y),y.s2r,u.t,y.s2T,y.red2,y.lump2,y.spin2);
 if(y.sea>0.)c+=y.sea*seaC(p,u.t);
 if(y.nvW>0.)c+=y.nvW*novaC(p-float2(0,.06),y.nvR,u.t);
 if(y.duW>0.)c+=y.duW*dustC(p-float2(0,.06),y.duR,u.t);
 if(y.pzW>0.)c+=y.pzW*persC(p,y.pzT,u.t);
 if(y.hsW>0.)c+=y.hsW*horseC(p,u.t);
 if(y.fbW>0.)c+=y.fbW*fireC(p-float2(y.fbX,y.fbY),y.fbS,u.t);
 if(y.fwW>0.)c+=y.fwW*wallC(p-float2(y.fwX,y.fwY),y.fwR,u.t);
 if(x.wFo>0.){float2 q=p-float2(0,-2.05);float R=1.5,rr=length(q);float an=atan2(q.x,q.y);
  if(rr<R){float mu=sqrt(1.-rr*rr/(R*R));float n=fbm(float3(q*7.,u.t*.35));c+=y.fs*x.wFo*mix(float3(1.,.25,.04),float3(1.,.72,.35),mu)*(.25+1.1*mu)*(.55+.9*n);}
  else c+=y.fs*x.wFo*float3(1.,.33,.06)*exp(-(rr-R)*9.)*(.45+.35*ns(float3(an*18.,u.t*.7,2.)));}
 float4 z=u.sub>0.?o.read(g):float4(0);o.write(float4(z.rgb+c*.25,1),g);}
struct V{float4 pos[[position]];float sz[[point_size]];float3 c;};
static float ez(float x){x=saturate(x);return x*x*(3.-2.*x);}
vertex V pv(uint i[[vertex_id]],const device P*b[[buffer(0)]],constant U&u[[buffer(1)]]){P q=b[i];V o;
 float r1=q.a.w,r2=q.b.w,r3=q.c.w;
 float3 g=rx(ry(q.a.xyz*.74*u.gs,-u.lon),.33+u.u2);float front=smoothstep(-.12,.22,g.z/u.gs);
 float3 dir=normalize(float3(r1,r2,r3)-.5);
 float eb=ez(u.birth*1.6-r1*.6);g=mix(g*1.5+dir*(2.2+2.*r2),g,1.-pow(1.-eb,3.));
 float em=ez(u.morph*1.75-r2*.75);
 float3 tg=float3(q.b.xy*u.zoom,0);float sw=(1.-em)*(3.4+.8*r3)*step(.0001,em);
 float c=cos(sw),s=sin(sw);float3 ts=float3(tg.x*c-tg.y*s,tg.x*s+tg.y*c,0);
 float3 m=mix(g,ts,em)+dir*sin(em*3.14159)*(.16+.34*r1*r1);
 float3 rl=float3(tg.xy,(q.b.z-.25)*.31*u.relief+(r1-.5)*.05*u.relief);
 rl=rx(ry(rl,u.yaw),-.70*u.relief);m=mix(m,rl,step(.9999,em));
 float pr=1.8/max(1.8-m.z,.12);float2 sp=float2(m.x/SIDEX,m.y/SIDEY)*pr+float2(u.jx-.5,.5-u.jy)/float2(HALFW,HALFH);
 o.pos=float4(sp,m.z>1.6?-1.:.5,1);o.sz=clamp(1.7*pr,1.5,5.);
 float3 gc=mix(float3(.25,.55,1.),float3(.65,.9,1.),r3)*.045*mix(.025,1.,front)*mix(1.,.3+1.5*saturate(g.z/(.74*u.gs)),step(.99,eb))*eb;
 float3 mc=q.c.rgb*u.partK;float fl=sin(em*3.14159);
 o.c=(mix(gc,mc,em)+fl*float3(1.,.3,.045)*.05)*u.wP*.25*(1.7*1.7)/(o.sz*o.sz)*min(pr,1.5);return o;}
fragment float4 pf(V i[[stage_in]]){return float4(i.c,1);}
struct L{float4 pos[[position]];float3 c;};
vertex L sv(uint v[[vertex_id]],constant U&u[[buffer(1)]]){uint i=v/2;float3 h=h33(float3(float(i%311),float(i/311),7.7));L o;
 float z=fract(h.z-u.tr/18.)*18.+.15;float dz=u.tr-u.trp;if(v&1){float m=dz>=0.?max(dz,.0):dz;z+=m*1.6;}z=max(z,.12);
 float2 xy=(h.xy-.5)*SPREAD(26.,16.);float2 s=xy*1.8/z;if(v&1)s+=normalize(s+1e-5)*.0022;
 o.pos=float4(s.x/SIDEX+(u.jx-.5)/HALFW,s.y/SIDEY+(.5-u.jy)/HALFH,.5,1);
 float b=smoothstep(18.,11.,z)*smoothstep(.12,1.2,z)*(.25+2.2*pow(fract(h.x*91.7),6.));
 o.c=b*u.wStar*.25*mix(float3(1.,.8,.6),float3(.65,.82,1.),fract(h.y*37.));return o;}
fragment float4 sf(L i[[stage_in]]){return float4(i.c,1);}
kernel void comp(texture2d<float,access::write> o[[texture(0)]],texture2d<float> hdr[[texture(1)]],texture2d<float> b1[[texture(2)]],texture2d<float> b2[[texture(3)]],texture2d<float> eht[[texture(4)]],texture2d<float> tx[[texture(5)]],
 constant U&u[[buffer(0)]],constant X&x[[buffer(2)]],uint2 g[[thread_position_in_grid]]){constexpr sampler s(filter::linear,address::clamp_to_edge);
 float2 px=float2(g)+.5,uv=px/float2(2*HALFW,2*HALFH),v=uv-.5;float3 E=0;
 if(u.wE>0.){int n=u.rad>.001?14:1;for(int i=0;i<n;i++){float z=u.zoom*(1.+u.rad*(float(i)+h31(float3(px,u.seed)))/14.);
   float2 e=(px-float2(HALFW,HALFH))/(1.3352*z)+float2(722,385);E+=max(eht.sample(s,e/float2(1438,838)).rgb-float3(.04,.016,.012),0.)*1.03;}E*=u.wE/float(n);
  E=pow(max(E,1e-5),1.+(1.-u.wE)*float3(.2,.9,1.8));}
 float2 ca=v*dot(v,v)*.006;float3 S=float3(hdr.sample(s,uv+ca).r,hdr.sample(s,uv).g,hdr.sample(s,uv-ca).b);
 S+=b1.sample(s,uv).rgb*.24+b2.sample(s,uv).rgb*.18;S=pow(1.-exp(-S),float3(1./1.6));
 float3 c=1.-(1.-saturate(E))*(1.-S);
 float2 dp=(px-float2(HALFW,HALFH))/540.;dp.y=-dp.y;for(int k=0;k<2;k++){float3 D=k==0?float3(x.d1x,x.d1y,x.d1r):float3(x.d2x,x.d2y,x.d2r);float w=k==0?x.d1w:x.d2w;if(w>0.&&D.z>0.){
  float l=length(dp-D.xy);float th=max(.004,D.z*.02);c*=1.-w*(1.-smoothstep(D.z-.003,D.z+.003,l));float q=(l-D.z*1.01)/th;c+=w*x.rim*(float3(1.,.62,.25)*exp(-q*q)*.95+float3(1.,.35,.07)*exp(-max(l-D.z,0.)/(D.z*.13+.01))*step(D.z,l)*.55);}}c*=1.-.7*dot(v,v);
 float4 t=tx.read(g);c=c*(1.-t.a)+t.rgb;c=pow(max(c,1e-5),1.+(1.-u.fade)*float3(0.,.5,1.1))*u.fade;
 c+=(h31(float3(px,u.seed))+h31(float3(px+91.,u.seed+7.))-1.)*(2./255.);o.write(float4(saturate(c),1),g);}

static float3 view(float3 p,constant X&x){p=ry(p,x.yaw);p=rx(p,x.tilt);p.z-=x.cam;return p;}
static float4 clip(float3 v,constant U&u){float w=-v.z;return float4(v.x*1.8/SIDEX+(u.jx-.5)/HALFW*w,v.y*1.8/SIDEY+(.5-u.jy)/HALFH*w,.5*w,w);}
struct Q{float4 pos[[position]];float sz[[point_size]];float3 c;float3 e;};
static float chirp(float tau){return tau>0.?-9.5*pow(tau,.625):0.;}
static float hgt(float2 p,constant X&x,thread float&hot){float r=length(p);float well=-x.grDepth/sqrt(r*r+.10);hot=saturate(x.grDepth*.5/(r*r+.25));
 if(x.grAmp>0.){float tr=x.grTc-(x.grT-r*.30);float am=tr>0.?min(1.6,pow(max(tr,.02),-.3)*.75):1.6*exp(tr*3.2);float ph=tr>0.?2.*chirp(tr):-tr*26.;
  float w=x.grAmp*am*sin(2.*atan2(p.y,p.x)-ph)*smoothstep(.25,1.1,r)/(.8+.32*r);hot=max(hot,saturate(abs(w)*3.2));return well+w;}return well;}
vertex Q gv(uint v[[vertex_id]],constant U&u[[buffer(1)]],constant X&x[[buffer(2)]],constant Y&y[[buffer(3)]]){const int L=97,S=240;int i=v/2,k=v&1;int l=i/S,s=i%S+k;float a=(float(l%L)/float(L-1)-.5)*13.,b=(float(s)/float(S)-.5)*13.;
 float2 p=l<L?float2(a,b):float2(b,a);float hot;float yy=hgt(p,x,hot);if(y.twist!=0.){float rr=length(p);float a0=y.twist/(rr*sqrt(rr)+.22);float c0=cos(a0),s0=sin(a0);p=float2(p.x*c0-p.y*s0,p.x*s0+p.y*c0);}Q o;float3 w=view(float3(p.x,yy,p.y),x);o.pos=clip(w,u);o.sz=1;float r=length(p);
 float f=smoothstep(6.6,3.,r)*exp(-max(0.,-yy-2.5)*.35);o.c=mix(float3(.10,.30,.75),float3(1.,.45,.12),hot)*(.55+.9*hot)*f*x.wGr*.25;o.e=0;return o;}
vertex Q swv(uint i[[vertex_id]],constant U&u[[buffer(1)]],constant X&x[[buffer(2)]]){float3 h=h33(float3(float(i%997),float(i/997),3.1));float3 h2=h33(h*311.7);Q o;
 float ta=fract(h.x+u.t*(.10+.05*h2.x));float r=x.swR*.97+2.5*pow(1.-ta,1.6);float an=h.y*6.2832+2.6*ta*ta+1.3/(r+.25)*1.5+u.t*.12/(r+.2);
 float2 q=float2(cos(an),sin(an))*r*(1.+.05*(h2.y-.5));o.pos=float4(q.x/SIDEX+(u.jx-.5)/HALFW,q.y/SIDEY+(.5-u.jy)/HALFH,.5,1);
 float on=smoothstep(h.z-.02,h.z+.02,pow(x.swP,2.2));float big=step(.985,h2.z);o.sz=mix(1.7,5.,big);
 o.c=mix(float3(1.,.72,.30),float3(1.,.42,.10),h2.y)*on*x.wSw*.25*mix(.16,.5,big)*smoothstep(0.,.12,ta)*(1.-smoothstep(.93,1.,ta)*.5)/(.55+.9*r);o.e=0;return o;}
vertex Q fov(uint i[[vertex_id]],constant U&u[[buffer(1)]],constant X&x[[buffer(2)]]){float3 h=h33(float3(float(i%997),float(i/997),5.3));float3 h2=h33(h*173.3);Q o;
 float v=.62+.95*h.x*h.x,G=.92,T=2.*v/G;float ta=fract(h.y+x.foT/T)*T;float r=1.5+v*ta-.5*G*ta*ta;float an=(h.z-.5)*1.7+.10*(h2.x-.5)*ta;float2 q=float2(0,-2.05)+float2(sin(an),cos(an))*r;
 o.pos=float4(q.x/SIDEX+(u.jx-.5)/HALFW,q.y/SIDEY+(.5-u.jy)/HALFH,.5,1);float sp=abs(v-G*ta)/v;o.sz=mix(1.6,3.4,step(.95,h2.y));
 o.c=mix(float3(1.,.40,.10),float3(1.,.93,.78),sp)*(.10+.16*h2.z)*x.wFo*.25*1.4;o.e=0;return o;}
vertex Q orv(uint v[[vertex_id]],constant U&u[[buffer(1)]],constant X&x[[buffer(2)]]){const int S=220;int i=v/2,l=i/S;float s=(float(i%S)+float(v&1))/float(S);float3 h=h33(float3(l,2.7,9.1)),h2=h33(float3(l,8.1,1.3));Q o;
 float a=.55+2.6*h.x*h.x,e=.25+.62*h.y,n=2.4/pow(a,1.5);float M=h.z*6.2832+n*(x.orT-s*min(1.5,1.9/n));float E=M+e*sin(M);for(int k=0;k<6;k++)E-=(E-e*sin(E)-M)/(1.-e*cos(E));
 float3 p=float3(a*(cos(E)-e),0,a*sqrt(1.-e*e)*sin(E));p=ry(p,h2.x*6.2832);p=rx(p,(h2.y-.5)*2.4);p=ry(p,h2.z*6.28);o.pos=clip(view(p,x),u);o.sz=1;
 o.c=mix(float3(.45,.72,1.),float3(1.,.78,.5),h2.z)*pow(1.-s,2.2)*x.wOr*.25*3.;o.e=0;return o;}
vertex Q orh(uint l[[vertex_id]],constant U&u[[buffer(1)]],constant X&x[[buffer(2)]]){float3 h=h33(float3(l,2.7,9.1)),h2=h33(float3(l,8.1,1.3));Q o;float a=.55+2.6*h.x*h.x,e=.25+.62*h.y,n=2.4/pow(a,1.5);float M=h.z*6.2832+n*x.orT;float E=M+e*sin(M);for(int k=0;k<6;k++)E-=(E-e*sin(E)-M)/(1.-e*cos(E));
 float3 p=float3(a*(cos(E)-e),0,a*sqrt(1.-e*e)*sin(E));p=ry(p,h2.x*6.2832);p=rx(p,(h2.y-.5)*2.4);p=ry(p,h2.z*6.28);float3 w=view(p,x);o.pos=clip(w,u);o.sz=clamp(150./max(-w.z,.5),14.,70.);o.c=mix(float3(.6,.82,1.),float3(1.,.85,.62),h2.z)*x.wOr*.25*3.;o.e=float3(1,0,1);return o;}
vertex Q gav(uint i[[vertex_id]],constant U&u[[buffer(1)]],constant X&x[[buffer(2)]]){float3 h=h33(float3(float(i%997),float(i/997),1.9)),h2=h33(h*97.3);Q o;float kind=h2.z;float r,an,y;float3 c;
 float gs=(h.x+h.y+h.z-1.5)*1.1;
 if(kind<.24){float3 g3=normalize(float3(h.y,h2.x,h2.y)-.5+1e-4);float gr=.46*pow(h.x,1.7);r=gr*length(g3.xz);an=atan2(g3.z,g3.x);y=gr*g3.y*.62;c=float3(1.,.74,.42)*1.25;}
 else{r=.18+2.1*pow(h.x,.85);float arm=floor(h.y*2.)*3.14159;float sp=.20+.24*r;an=arm+2.35*log(r+.12)*1.25+(h2.x+h2.y-1.)*sp*2.4/(r+.35);y=(h2.y-.5)*.05;c=mix(float3(1.,.70,.42),float3(.42,.62,1.),smoothstep(.2,1.2,r+gs*.2));if(fract(h2.x*37.)>.965)c=float3(1.,.30,.42)*2.4;c*=exp(-r*.55);}
 an+=-x.gaA*(.35+.0*r);float3 p=float3(cos(an)*r,y,sin(an)*r)*x.gaS;float3 w=view(p,x);o.pos=clip(w,u);o.sz=clamp(3.6*x.gaS/max(-w.z,.3)*1.6,1.5,4.);o.c=c*x.wGa*.25*.085*(2.4/(o.sz*o.sz))*2.;o.e=0;return o;}
vertex Q dfv(uint i[[vertex_id]],constant U&u[[buffer(1)]],constant X&x[[buffer(2)]]){float3 h=h33(float3(float(i%311),float(i/311),4.4)),h2=h33(h*51.7);Q o;float z=fract(h.z-x.dfTr/24.)*24.+.4;float2 q=(h.xy-.5)*SPREAD(34.,20.)*1.8/z;
 o.pos=float4(q.x/SIDEX+(u.jx-.5)/HALFW,q.y/SIDEY+(.5-u.jy)/HALFH,.5,1);float s=.10+.5*h2.x*h2.x*h2.x;o.sz=clamp(s*1.8/z*1080.*1.5,2.5,260.);float far=saturate(z/24.);
 float3 c=mix(mix(float3(.6,.74,1.),float3(1.,.8,.55),h2.y),float3(1.,.16,.05),saturate(x.dfRed*1.25-.15+.35*(far-.5)));o.c=c*x.wDf*.25*smoothstep(24.,17.,z)*smoothstep(.4,1.6,z)*(.35+1.1*h2.z)*(1.-.45*x.dfRed);o.e=float3(2.,h2.z*3.14159,.22+.7*h2.y);return o;}
fragment float4 qf(Q i[[stage_in]],float2 pc[[point_coord]]){float a=1.;if(i.e.x>1.5){float2 q=pc*2.-1.;float c=cos(i.e.y),s=sin(i.e.y);q=float2(q.x*c-q.y*s,(q.x*s+q.y*c)/i.e.z);float r=length(q);a=(1.6*exp(-r*r*30.)+.55*exp(-r*4.5))*smoothstep(1.,.6,length(pc*2.-1.));}
 else if(i.e.x>.5){float r=length(pc*2.-1.);a=(2.2*exp(-r*r*60.)+.35*exp(-r*6.))*smoothstep(1.,.5,r);}return float4(i.c*a,1);}
fragment float4 lf(Q i[[stage_in]]){return float4(i.c,1);}
vertex Q lsv(uint i[[vertex_id]],constant U&u[[buffer(1)]],constant Y&y[[buffer(3)]]){float3 h=h33(float3(float(i%997),float(i/997),6.1)),h2=h33(h*211.3);Q o;const float T=4.4;float age=fract(h.x+u.t*.23)*T;float2 q=float2(-2.15,-1.0+2.*h.y),v=float2(1.,0);float2 m=float2(y.lsX,y.lsY);
 float dt=T/56.;int n=int(age/dt);float al=1.;for(int k=0;k<=n;k++){float s=k==n?age-float(n)*dt:dt;float2 d=m-q;float r2=dot(d,d);if(r2<y.lsR*y.lsR){al=0.;break;}v+=d*(y.lsG/pow(r2+.02,1.5))*s;q+=v*s;}
 o.pos=float4(q.x/SIDEX+(u.jx-.5)/HALFW,q.y/SIDEY+(.5-u.jy)/HALFH,.5,1);o.sz=mix(9.,30.,h2.x*h2.x*h2.x);o.c=mix(float3(1.,.70,.32),float3(1.,.95,.82),h2.y)*(.35+.75*h2.z)*al*y.wLs*.25*1.5;o.e=float3(1,0,1);return o;}
vertex Q snv(uint i[[vertex_id]],constant U&u[[buffer(1)]],constant Y&y[[buffer(3)]]){float3 h=h33(float3(float(i%997),float(i/997),2.6)),h2=h33(h*133.1);Q o;float z=.35+3.2*h.z;float sp=(.45+.35*h2.x)/z;float yy=(1.25-fract(h.y+u.t*sp*.5)*2.5)*SIDEY;float x=(fract(h.x-u.t*(.10+.05*h2.y)/z)-.5)*4.4+.05*sin(u.t*1.7+h2.z*30.)/z;
 o.pos=float4(x/SIDEX+(u.jx-.5)/HALFW,yy/SIDEY+(.5-u.jy)/HALFH,.5,1);o.sz=clamp(9./z,2.,30.);o.c=float3(.62,.72,.92)*y.wSn*.25*(.16+.45*h2.y)/(.6+.35/z);o.e=float3(1,0,1);return o;}
fragment float4 snf(Q i[[stage_in]],float2 pc[[point_coord]]){float r=length(pc*2.-1.);return float4(i.c*smoothstep(1.,.1,r),1);}
vertex Q elv(uint i[[vertex_id]],constant U&u[[buffer(1)]],constant Y&y[[buffer(3)]]){Q o;float n=float(i)+.5;float r=sqrt(n/1500.),an=n*2.39996;float3 h=h33(float3(float(i%311),float(i/311),8.3));float j=y.elJ;float2 q=float2(cos(an),sin(an))*r*y.elR;q+=j*.030*float2(sin(u.t*(9.+7.*h.x)+h.y*40.),cos(u.t*(8.+9.*h.z)+h.x*40.));
 o.pos=float4(q.x/SIDEX+(u.jx-.5)/HALFW,q.y/SIDEY+(.5-u.jy)/HALFH,.5,1);o.sz=clamp(34.*y.elR+6.,10.,40.);o.c=mix(float3(.25,.5,1.),float3(.8,.92,1.),h.z)*y.elW*.25*(.55+.5*j)*(1.-.35*r);o.e=float3(1,0,1);return o;}
vertex Q clv(uint i[[vertex_id]],constant U&u[[buffer(1)]],constant X&x[[buffer(2)]],constant Y&y[[buffer(3)]]){float3 h=h33(float3(float(i%997),float(i/997),7.7)),h2=h33(h*151.3);Q o;float m=clamp(h.x,.0005,.985);float r=y.clR/sqrt(max(pow(m,-.66667)-1.,.02));r=min(r,y.clR*6.);float ct=h.y*2.-1.,st=sqrt(1.-ct*ct),ph=h.z*6.2832+u.t*.05/(.4+r);float3 p=float3(st*cos(ph),ct,st*sin(ph))*r;float3 w=view(p,x);o.pos=clip(w,u);
 float big=smoothstep(.988,1.,h2.x);float z=max(-w.z,.15);o.sz=clamp((1.7+5.5*big)*3.2/z,1.5,26.);float3 cool=mix(float3(1.,.80,.56),float3(.70,.83,1.),h2.y),warm=mix(float3(1.,.44,.14),float3(1.,.80,.52),h2.y);float3 c=mix(cool,warm,y.clT);if(h2.z>.94)c=float3(1.,.42,.16);
 o.c=c*y.clW*.25*(.18+1.5*big+.35*h2.z*h2.z)*smoothstep(.15,.5,z)*mix(1.,1.7*exp(-r*1.2)+.35,y.clC);o.e=o.sz>5.?float3(1,0,1):float3(0);return o;}
