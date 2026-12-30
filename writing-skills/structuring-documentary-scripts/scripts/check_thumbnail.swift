// Check YouTube thumbnail images on a Mac. Nothing is uploaded and no image is changed.
// Usage: swift check_thumbnail.swift [--title "Video title"] [--preview sheet.png] image...
// ERROR = breaks a YouTube specification. REVIEW = the skill's own judgement: look, then decide.
import AppKit
import Vision
var args=Array(CommandLine.arguments.dropFirst()),title="",preview="",files=[String]()
while !args.isEmpty{let a=args.removeFirst();if a=="--title"&&(!args.isEmpty){title=args.removeFirst()}else if a=="--preview"&&(!args.isEmpty){preview=args.removeFirst()}else{files.append(a)}}
if files.isEmpty{print("Usage: swift check_thumbnail.swift [--title \"Video title\"] [--preview sheet.png] image...");exit(2)}
struct Line{let s:String;let r:CGRect}
func draw(_ i:CGImage,_ w:Int,_ h:Int)->CGContext{let c=CGContext(data:nil,width:w,height:h,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!;c.interpolationQuality = .high;c.draw(i,in:CGRect(x:0,y:0,width:w,height:h));return c}
func read(_ i:CGImage)->[Line]{let q=VNRecognizeTextRequest();q.recognitionLevel = .accurate;q.usesLanguageCorrection=false;try? VNImageRequestHandler(cgImage:i).perform([q])
 return (q.results ?? []).compactMap{o in guard let t=o.topCandidates(1).first,t.confidence>=0.3 else{return nil};return Line(s:t.string,r:o.boundingBox)}}
func words(_ s:String)->[String]{s.uppercased().components(separatedBy:CharacterSet.alphanumerics.inverted).filter{!$0.isEmpty}}
let small:Set<String>=["THE","A","AN","OF","TO","IN","ON","AND","OR","IS","IT","WAS","WERE","FOR","AT","BY","WITH","THAT","THIS","HOW","WHY","WHAT","PART"]
func lin(_ v:Double)->Double{let x=v/255;return x<=0.04045 ? x/12.92:pow((x+0.055)/1.055,2.4)}
var bad=false,thumbs=[(String,CGImage)]()
for f in files{
 var err=[String](),rev=[String]()
 print("\n\(f)")
 guard let d=try? Data(contentsOf:URL(fileURLWithPath:f)),let src=CGImageSourceCreateWithData(d as CFData,nil),let im=CGImageSourceCreateImageAtIndex(src,0,nil) else{print("  ERROR: cannot open this image");bad=true;continue}
 let W=im.width,H=im.height,ratio=Double(W)/Double(H);thumbs.append((f,im))
 if W<1280||H<720{err.append("\(W) x \(H) is below 1280 x 720. One small image also lowers every version in an A/B test")}
 if abs(ratio-16.0/9)>0.02{err.append("shape is \(String(format:"%.2f",ratio)) to 1, not 16:9")}
 if d.count>50_000_000{err.append("file is over 50 MB")}else if d.count>2_000_000{rev.append("file is \(d.count/1_000_000) MB: upload from a computer, since the phone limit may be 2 MB")}
 if W<3840&&W>=1280{rev.append("\(W) x \(H) is accepted; 3840 x 2160 is preferred")}
 let L=read(im),c=draw(im,1280,720),p=c.data!.assumingMemoryBound(to:UInt8.self)
 let main=L.map{$0.r.height}.max() ?? 0
 for l in L{
  let h=l.r.height
  if h<0.08{rev.append("small text: \"\(l.s)\" is \(Int(h*100))% of the height (aim for 12%, not below 8%)")}
  if l.r.maxX>0.65&&l.r.minY<0.30{rev.append("\"\(l.s)\" enters the bottom-right corner, where the time stamp sits")}
  var lum=[Double]();let x0=max(0,Int(l.r.minX*1280)),x1=min(1279,Int(l.r.maxX*1280)),y0=max(0,Int((1-l.r.maxY)*720)),y1=min(719,Int((1-l.r.minY)*720))
  if x1>x0&&y1>y0{for y in stride(from:y0,through:y1,by:2){for x in stride(from:x0,through:x1,by:2){let k=y*c.bytesPerRow+x*4;lum.append(0.2126*lin(Double(p[k]))+0.7152*lin(Double(p[k+1]))+0.0722*lin(Double(p[k+2])))}}
   lum.sort();let a=lum[lum.count*15/100],b=lum[lum.count*85/100],cr=(b+0.05)/(a+0.05);if cr<4.5{rev.append("low contrast on \"\(l.s)\": about \(String(format:"%.1f",cr)) to 1 (aim for 4.5)")}}
 }
 let ws=L.flatMap{words($0.s)};if ws.count>5{rev.append("\(ws.count) words on the image (five or fewer is easier to read)")}
 let tiny=draw(im,160,90).makeImage()!,big=draw(tiny,960,540).makeImage()!
 let seen=Set(read(big).flatMap{words($0.s)}),lost=ws.filter{!seen.contains($0)}
 if !lost.isEmpty{rev.append("may not be readable at phone-list size: \(lost.joined(separator:" "))")}
 if !title.isEmpty&&(!ws.isEmpty){let t=Set(words(title)),k=ws.filter{!small.contains($0)};if !k.isEmpty&&k.allSatisfy({t.contains($0)}){rev.append("every main word is already in the title: let the image say something new")}}
 print("  \(W) x \(H), \(d.count/1000) KB. Text found: \(L.isEmpty ? "none":L.map{"\"\($0.s)\" (\(Int($0.r.height*100))%)"}.joined(separator:", "))")
 for e in err{print("  ERROR: \(e)")};for r in rev{print("  REVIEW: \(r)")};if err.isEmpty&&rev.isEmpty{print("  no problems found")};if !err.isEmpty{bad=true};_=main
}
if !preview.isEmpty&&(!thumbs.isEmpty){let n=thumbs.count,w=max(1,n)*360+20,s=CGContext(data:nil,width:w,height:330,bitsPerComponent:8,bytesPerRow:w*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
 s.setFillColor(NSColor(white:0.93,alpha:1).cgColor);s.fill(CGRect(x:0,y:0,width:w,height:330));s.interpolationQuality = .high
 for (i,t) in thumbs.enumerated(){let x=20+i*360;s.draw(t.1,in:CGRect(x:x,y:130,width:320,height:180));s.draw(t.1,in:CGRect(x:x,y:20,width:160,height:90))
  s.setFillColor(NSColor.black.withAlphaComponent(0.8).cgColor);s.fill(CGRect(x:x+320-46,y:138,width:38,height:17));s.fill(CGRect(x:x+160-38,y:25,width:32,height:14))}
 try? NSBitmapImageRep(cgImage:s.makeImage()!).representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:preview));print("\nLook at \(preview): each thumbnail at 320 and 160 pixels wide, with a box where the time stamp sits")}
print("\nThis cannot judge whether the picture is true, matches the title, or will be clicked. A person must.")
exit(bad ? 1:0)
