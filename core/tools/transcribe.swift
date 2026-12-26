import Speech
import AVFoundation
// transcribe f1.wav ... : prints file, then word|start|end lines, fully on device
let sem=DispatchSemaphore(value:0)
Task{for f in CommandLine.arguments.dropFirst(){do{
  let tr=SpeechTranscriber(locale:Locale(identifier:"en_US"),transcriptionOptions:[],reportingOptions:[],attributeOptions:[.audioTimeRange])
  let an=SpeechAnalyzer(modules:[tr]);let file=try AVAudioFile(forReading:URL(fileURLWithPath:f))
  let t=Task{()->[(String,Double,Double)] in var o=[(String,Double,Double)]();for try await r in tr.results{for run in r.text.runs{let s=String(r.text[run.range].characters);let g=run.audioTimeRange;o.append((s,g?.start.seconds ?? -1,g?.end.seconds ?? -1))}};return o}
  if let e=try await an.analyzeSequence(from:file){try await an.finalizeAndFinish(through:e)}else{await an.cancelAndFinishNow()}
  let w=try await t.value;print("FILE\t\(f)\t\(w.map{$0.0}.joined())");for x in w where !x.0.trimmingCharacters(in:.whitespaces).isEmpty{print("W\t\(x.0.trimmingCharacters(in:.whitespaces))\t\(String(format:"%.2f\t%.2f",x.1,x.2))")}
 }catch{print("ERR\t\(f)\t\(error)")}};sem.signal()}
sem.wait()
