# Scene reference

`gallery.png` shows every ready-made scene with its field name. `gallery.swift` holds the exact values that drew each one: copy from there.

## scenes.swift
Three sections, each starting with its marker line: `//== TOP` (functions, images), `//== FRAME` (GPU scenes), `//== OVERLAY` (drawing on top). The code inside FRAME and OVERLAY is a function body that runs for every frame.

| Time | Meaning |
|---|---|
| `t`, `DUR` | now, and the part's length, in seconds |
| `A(p,k)`, `B(p,k)` | start and end of sentence k in paragraph p (`A(p)` = its first sentence). `lumen.py list` prints the numbers |
| `mixT(p,k,f)` | a point inside a sentence, f from 0 to 1. Use it to land a visual on a word |
| `ss(a,b,x)`, `lin(a,b,x)` | smooth and straight ramps from 0 to 1 |

Narration starts at 5.5 s, which leaves room for a title, unless `lead.txt` in the project sets another time (`1 = 1.0` means Part 1 starts at 1 second). New projects start Part 1 at 1 second. There is then no room for a title before the voice: show it over the moving picture, timed with `A` and `B`, never before `A(0)`. The part ends 4.5 s after the last word.

## FRAME
Coordinates: x from -1.78 to 1.78, y from -1 to 1, up is positive. All fields are `Float`. Everything defaults to off.
- `on(a,b)`: true during a scene. `w(a,b)`: its fade in and out. `hit(time,strength,decay)`: a flash of light.
- `star(o,X,Y,radius,temp,bright)` and `star2(...)`: glowing balls, temp 0 orange to 1 blue. `y.red`, `y.lump` change the first.
- `x.d1w,d1x,d1y,d1r,rim` and `x.d2w...`: dark discs with a glowing rim. They sit in front of the GPU scenes and behind the overlay.
- `x.tilt,yaw,cam`: camera for grid, orbits, galaxy and cluster. `pj(x,SIMD3(...))` projects a 3D point to screen.

## OVERLAY
1920x1080 pixels, y up. FRAME (X,Y) is pixel (960+540X, 540+540Y). Colours: `wh`, `ice`, `amber`.
- Text: `txt(s,size,weight,x,y,.l/.c/.r,alpha,kern:,col:)`, `gl(s,x,y,size,rotation,alpha,colour)`, `lower(title,subtitle,a,b)`, `quote([lines],a,b,x,y,size)`
- Shapes: `line`, `arrow`, `ring`, `disc`, `glowDot`, `ball`, `card`, `lead` (pointer line with a label)
- Charts: `bars([(label,0...1,value)],x,y,w,h,grow,alpha)`, `curve(f,x,y,w,h,grow,alpha,xLabel,yLabel)`
- Things: `earth`, `clock`, `probe`, `suit`, `medal`, `smoke`, `rad` (particles streaming outward)
- `vis(a,b)` fades a scene in and out. `env(a,b,t)` does the same for one item. `hs(i,q)` is a fixed random number from 0 to 1.
- Pictures: put files in `assets/`, load in TOP with `let photo=loadCG("photo.jpg")`, draw with `pic(photo,X,Y,pixelX,pixelY,scale,alpha)`. `soft(img,cx,cy,r0,r1)` fades the edges to transparent.

Keep x 120-1800 and y 140-260 clear for `lower()`, and put main visuals above y 300.

## Pages and boards
`y.wPg` shows a sheet of paper (`pgKind` 1) or a chalkboard (2). In TOP, define `pageFor(t)` to return the page number (0 = none) and `drawPage(c,k,t)` to draw it on a 1600x1600 canvas. Copy both from `gallery.swift`.

## music.swift
`chords`, `bright`, `pulses`, `ending` and `events()`, all timed with the same `A`, `B`, `mixT`.
Effects: `impact(t,v)`, `riser(t,length,v)`, `whoosh(t,length,v,direction)`, `tick(t,v,hz)`, `ping(t,v,hz,pan)`, `pluck(t,hz,v,pan)`, `bell(t,hz,v)`, `arp(from,to,[hz],v,step)`, `wind(from,to,v)`, `scratch(from,to,v,hz)` (chalk, pen), `applause(from,to,v)`, `fireS(from,to,v)`, `dial(from,to)`, `leak(from,to,rate0,rate1,v)`.
Typical v: impact 0.4-1.2, riser 0.15-0.3, whoosh 0.05-0.15, pluck 0.04-0.06, ping 0.02-0.05. A `riser` that ends on an `impact` marks a reveal. Music ducks under the voice by itself.
