import SwiftUI
import AVFoundation
import UIKit
@main struct DucatoApp:App {var body:some Scene{WindowGroup{Content()}}}
struct Content:View {
 @StateObject var ble=BLE(); @Environment(\.scenePhase) var phase
 @AppStorage("language") var language="system"; @AppStorage("wheelbase") var wheelbase=0; @AppStorage("track") var track=0; @AppStorage("offset") var offset=0.0; @AppStorage("sound") var sound=true; @AppStorage("tolerance") var tolerance=0.5
 @State var camping=false; @State var expanded=false; @State var sheet=""; @State var armed=false; @State var player:AVAudioPlayer?; @State var confirmCalibration=false
 let cyan=Color(red:0.25,green:0.89,blue:0.93)
 var lang:String{let l=language=="system" ? Locale.current.language.languageCode?.identifier ?? "nb":language;return ["en","de","nl","fr","es"].contains(l) ? l:"nb"}
 func tr(_ key:String)->String{Translations.values[key]?[lang] ?? key}
 var a:(Double,Double)?{guard ble.parked,ble.stable,let r=ble.reference,let v=ble.vector,let a=angles(r,v),abs(a.0)<=30,abs(a.1)<=30 else{return nil};return a}
 var inLevel:Bool{a.map{abs($0.0)<=tolerance && abs($0.1)<=tolerance} ?? false}
 var temp:Double?{ble.extras[3].flatMap{$0.flags & 1 != 0 ? $0.x/1000:nil}}
 var pressure:Double?{ble.extras[3].flatMap{$0.flags & 2 != 0 ? $0.z/100:nil}}
 func fmt(_ v:Double?)->String{v.map{String(format:"%.1f",$0)} ?? "—"}
 func button(_ title:String,_ action:@escaping ()->Void)->some View{Button(action:action){Text(tr(title)).font(.system(size:14,weight:.medium)).multilineTextAlignment(.center).frame(maxWidth:.infinity,minHeight:54).background(Color.black.opacity(0.65)).overlay(RoundedRectangle(cornerRadius:8).stroke(cyan)).foregroundStyle(cyan)}}
 var body:some View{ScrollView{VStack(spacing:12){HStack{Text("DucatoLevel · iOS V0.1").font(.headline);Spacer();Menu{ForEach(["system","nb","en","de","nl","fr","es"],id:\.self){l in Button(Translations.flags[l] ?? l){language=l}}}label:{Text(Translations.flags[language] ?? language)}}
 HStack{VStack{Text(tr("Temperature")).font(.caption);Text(fmt(temp.map{$0+offset})+" °C").font(.title3)};Spacer();VStack{Text(tr("Air pressure")).font(.caption);Text(fmt(pressure)+" hPa").font(.title3)};Spacer();Button(tr("Sensors")){expanded.toggle()}}
 if expanded{ForEach([0,1,2],id:\.self){i in let e=ble.extras[i];let scale=i==0 ? 1.0:1000.0;Text(tr(["Accelerometer","Gyroscope","Magnetometer"][i])+": "+([e?.x,e?.y,e?.z].map{fmt(((e?.flags ?? 0) & 1) == 1 ? $0.map{$0/scale}:nil)}.joined(separator:" / "))).font(.caption)};Button(tr("Setup")){sheet="setup"}}
 Text(tr(ble.vector==nil ? "Waiting for sensor" : !ble.parked ? "Confirm parked": !ble.stable ? "Keep still":ble.reference==nil ? "Calibrate reference":inLevel ? "LEVEL":"Sensor ready"))
 HStack{button("Level"){camping=false};button("Camping assistant"){camping=true}}
 if camping{ZStack{Image("camper").resizable().scaledToFit().opacity(0.7);if let a=a,ble.confirmed,let h=lifts(a.0,a.1,wheelbase,track){VStack{HStack{Text(fmt(h[0])+" cm");Spacer();Text(fmt(h[1])+" cm")};Spacer();HStack{Text(fmt(h[2])+" cm");Spacer();Text(fmt(h[3])+" cm")}}.padding().font(.title2)}else{Text("—").font(.largeTitle)}}.frame(height:280)}else{GeometryReader{g in let s=min(g.size.width,g.size.height);ZStack{ForEach([0.25,0.5,0.75,1.0],id:\.self){r in Circle().stroke(cyan.opacity(r==1 ? 1:0.3)).frame(width:s*r,height:s*r)};Rectangle().fill(cyan.opacity(0.4)).frame(width:s,height:1);Rectangle().fill(cyan.opacity(0.4)).frame(width:1,height:s);if let a=a{Circle().fill(inLevel ? Color.green:cyan).frame(width:18,height:18).offset(x:max(-s/2+10,min(s/2-10,a.1*s/20)),y:max(-s/2+10,min(s/2-10,-a.0*s/20)))}}.frame(maxWidth:.infinity,maxHeight:.infinity)}.frame(height:260)}
 Text(fmt(a?.0)+"° / "+fmt(a?.1)+"°").font(.title2)
 Toggle(tr("Confirm parked"),isOn:$ble.parked).disabled(ble.vector==nil)
 HStack{button("Calibrate"){confirmCalibration=true};button("Dimensions"){sheet="dimensions"}}
 HStack{button("Setup"){sheet="setup"};button("Connect"){sheet="connect";ble.scan()}}
 }.padding()}.foregroundStyle(cyan).background(ZStack{Color(red:0.03,green:0.07,blue:0.11);Image("neon").resizable().scaledToFill().opacity(0.22)}.ignoresSafeArea()).preferredColorScheme(.dark)
 .sheet(isPresented:Binding(get:{!sheet.isEmpty},set:{if !$0{sheet=""}})){NavigationStack{Form{if sheet=="connect"{ForEach(ble.devices,id:\.identifier){p in Button(p.name ?? p.identifier.uuidString){ble.connect(p);sheet=""}}}else if sheet=="dimensions"{TextField(tr("Wheelbase (cm)"),value:$wheelbase,format:.number).keyboardType(.numberPad);TextField(tr("Track (cm)"),value:$track,format:.number).keyboardType(.numberPad);Text("200–600 / 100–300 cm")}else{Picker(tr("Sensor mounting direction"),selection:$ble.mount){ForEach(0..<4){i in Text(tr(["+X right","+X rear","+X left","+X front"][i])).tag(i)}};Toggle(tr("Directions verified"),isOn:Binding(get:{ble.confirmed},set:{ble.confirmed=$0;ble.save()})).disabled(ble.reference==nil);Toggle(tr("Sound"),isOn:$sound);Stepper(tr("Tolerance")+": "+fmt(tolerance)+"°",value:$tolerance,in:0.1...2,step:0.1);Text(tr("Raw temperature")+": "+fmt(temp)+" °C");Text(tr("Corrected temperature")+": "+fmt(temp.map{$0+offset})+" °C");Stepper(tr("Temperature offset")+": "+fmt(offset)+" °C",value:$offset,in:-20...20,step:0.1);Button(tr("Reset")){offset=0}}}.toolbar{ToolbarItem(placement:.confirmationAction){Button(tr("Save")){sheet=""}}}}}
 .alert(tr("Calibrate"),isPresented:$confirmCalibration){Button(tr("Cancel"),role:.cancel){};Button(tr("Save")){ble.calibrate()}.disabled(!ble.parked || !ble.stable)}message:{Text(tr("Verify level independently before saving."))}
 .onChange(of:inLevel){v in if v && armed && sound{play()};if v{armed=false}else{player?.stop()}}
 .onReceive(ble.$vector){_ in if let a=a,abs(a.0)>tolerance || abs(a.1)>tolerance{armed=true};if ble.vector==nil{armed=false;player?.stop()}}
 .onChange(of:sound){if !$0{player?.stop()}}.onChange(of:phase){p in ble.setActive(p == .active);UIApplication.shared.isIdleTimerDisabled=p == .active;if p != .active{player?.stop();armed=false}}.onAppear{UIApplication.shared.isIdleTimerDisabled=true}
 }
 func play(){guard let url=Bundle.main.url(forResource:"triple",withExtension:"wav") else{return};try? AVAudioSession.sharedInstance().setCategory(.playback);try? AVAudioSession.sharedInstance().setActive(true);player=try? AVAudioPlayer(contentsOf:url);player?.play()}
}
