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

## Documentary kit
Put `//== KIT documentary` on a line of its own above `//== TOP`, and `begin(c,t)` first in OVERLAY. `gallery-documentary.png` shows each piece and `gallery-documentary.swift` holds the values that drew it. Colours are numbers such as `0xFFC46A`. Pixels are 1920x1080 with y up, or 1080x1920 in a tall video. `e` and `a` are strengths from 0 to 1.

| Group | Functions |
|---|---|
| Shots | `shot(from,to){q in ...}` draws only between two times; `q` runs from 0 to 1. `view(zoom,x,y){...}` is the camera: move the zoom slowly with `q` |
| Air | `night(top,bottom)`, `edgeDark(a)`, `mist(t,y,colour,a,seed)`, `dust(t,count,colour,a)`, `floorGrid(horizonY,colour,a,t)`, `whole(colour,a)` for fades, `add{...}` for light on light, `glowOval(x,y,rx,ry,colour,a)`, `lamp(x,y,radius)` |
| Words | `shout("15 METRES",140,x,y,e,colour,spacing)`, `words2("only","27 BONES",y,e,colour)`, `credit("Photo: name, licence",e)`, `nameTag("Name","What they did",x,y,e)`, `runClock("MISSION TIME",seconds,e)` for a clock in the corner. `txt` and `lower` still work |
| Real pictures | `relic(image,x,y,height,turn,sweep,e)` for a cutout, `photo(image,zoom,dx,dy)` to fill the screen |
| Size | `ruler(x0,y0,pixelsPerMetre,metres)`, `rangeMark(xLow,xHigh,y,top,e)`, `person(x,y,height,colour,a)`, `profile(x,y,length,thickness,t)` |
| Lines | `glowLine(path,colour,width,a)`, `smooth(points)`, `poly(points)`, `oval(x,y,rx,ry)`, `fill(path,colour,a)`, `stroke(path,colour,width,a)`. Add `false` after the points for an open line |
| Snakes | `giant(spine,width,colours,scaleSize)` and `giantHead((x,y),angle,size,colours,t:t)`. `Spine(points)` is the way the body lies. `width` is half the thickness along the body, such as `{u in 200}`. Colours: `moonlit`, `dusk`, `boa`, or your own `Lit(...)`. `mirror:true` faces left, `tongue:flick(t,0)` moves the tongue |
| Set pieces | `eyeOpens(o,size,colours)`, `coils(k,life,colours)`, `bones(spine,height,count,colour,a){u in lit}`, `vertebra(x,y,size)`, `swamp(t,slide)`, `drawers(columns,rows,t)`, `label("SPECIMEN","NAME",lettersShown)` |

The end of a body stays hidden when it runs about 40 head units under the head: with a head at (1080,540) and size 8.7, end the spine near x 735.

**Cutouts.** `lumen.py cutout photo.jpg assets/bone.png 35 812 292 1034` crops the picture (left, top, right, bottom), removes a white background and enlarges it. Then `let bone=loadCG("bone.png")` in TOP. Keep originals outside `assets`. Check the licence first: CC BY needs the author's name and "edited" on screen.

The kit gives way if `scenes.swift` already defines the drawing basics, so it also works beside other drawing libraries.

## Footage kit
Put `//== KIT footage` above `//== TOP`, the clip in `assets`, and load it in TOP with `let launch=Footage("launch.mp4")`. In OVERLAY, after `begin(c,t)`:

`shot(a,b){q in footage(launch,12,a,1.0+0.05*q);credit("Footage: NASA",1)}` plays the clip from its 12th second when the shot starts, with a slow zoom. In full: `footage(launch,12,a,speed:0.5,1.05,0,40,dark:0.4)`. The order matters: slow motion, zoom, two numbers that move the picture, and darkening to let words stand out. All of them can be left out. `launch.length` is its length, and `launch.at(s)` gives one picture to draw your own way. It reads what the Mac can play, such as MP4 and MOV. Give each clip its own `Footage`, and a second one if two shots need different moments at once.

## Tall video
`shape = tall` in `format.txt` makes 1080x1920. Use `frameW`, `frameH`, `midX` and `midY` instead of numbers, so a scene fits both shapes.
- FRAME: X from -1 to 1, Y from -1.78 to 1.78. (X,Y) is pixel (540+540X, 960+540Y). Space scenes work as they are, but wide ones lose their sides.
- OVERLAY: `night`, `whole`, `edgeDark`, `photo`, `footage`, `view`, `dust`, `words2`, `lower` and `credit` follow the shape. The set pieces `swamp`, `label`, `eyeOpens`, `coils` and `drawers` are wide: put them inside `slice(cx){ ... }`.
- `//== KIT short` adds `hookText("SIX WORDS AT MOST",y,e,colour)`, `slice(cx,zoom){ ... }` and `spokenWords(y)`, which shows the words being said, a few at a time. Inside one sentence their timing is an estimate.

## format.txt
`shape` (wide or tall), `speed` (words a second while speaking), and seconds for `pause` (between sentences), `break` (between paragraphs), `lead` and `tail`. `lead.txt` wins over `lead`. Without the file: wide, 2.95, 0.62, 1.55, 5.5, 4.5.

## Pages and boards
`y.wPg` shows a sheet of paper (`pgKind` 1) or a chalkboard (2). In TOP, define `pageFor(t)` to return the page number (0 = none) and `drawPage(c,k,t)` to draw it on a 1600x1600 canvas. Copy both from `gallery.swift`.

## music.swift
`chords`, `bright`, `pulses`, `ending` and `events()`, all timed with the same `A`, `B`, `mixT`.
Effects: `impact(t,v)`, `riser(t,length,v)`, `whoosh(t,length,v,direction)`, `tick(t,v,hz)`, `ping(t,v,hz,pan)`, `pluck(t,hz,v,pan)`, `bell(t,hz,v)`, `arp(from,to,[hz],v,step)`, `wind(from,to,v)`, `scratch(from,to,v,hz)` (chalk, pen), `applause(from,to,v)`, `fireS(from,to,v)`, `dial(from,to)`, `leak(from,to,rate0,rate1,v)`.
Typical v: impact 0.4-1.2, riser 0.15-0.3, whoosh 0.05-0.15, pluck 0.04-0.06, ping 0.02-0.05. A `riser` that ends on an `impact` marks a reveal. Music ducks under the voice by itself.
