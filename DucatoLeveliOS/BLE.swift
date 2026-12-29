import SwiftUI
import CoreBluetooth
import AVFoundation
final class BLE: NSObject, ObservableObject, CBCentralManagerDelegate, CBPeripheralDelegate {
 let service=CBUUID(string:"1778dbae-8e7d-49dd-aabb-24d01266c201"), extraService=CBUUID(string:"1778dbae-8e7d-49dd-aabb-24d01266c210")
 let dataID=CBUUID(string:"1778dbae-8e7d-49dd-aabb-24d01266c202")
 let ids=(1...4).map{CBUUID(string:"1778dbae-8e7d-49dd-aabb-24d01266c21\($0)")}
 @Published var devices:[CBPeripheral]=[]; @Published var status="Waiting for sensor"; @Published var parked=false; @Published var stable=false; @Published var vector:Vec?; @Published var extras:[Int:Extra]=[:]; @Published var reference:Vec?; @Published var confirmed=false
 @Published var mount=0 {didSet{if oldValue != mount{reference=nil;confirmed=false;reset();save()}}}
 var manager:CBCentralManager!; var peripheral:CBPeripheral?; var seq:UInt32?; var last=0.0; var anchor:Vec?; var quiet=0.0; var chars:[CBCharacteristic]=[]; var index=0; var pending=false; var pendingAt=0.0; var timer:Timer?; var active=true
 let defaults=UserDefaults.standard
 var now:Double{ProcessInfo.processInfo.systemUptime}
 override init(){super.init();let savedMount=defaults.integer(forKey:"mount");let savedRef=defaults.data(forKey:"reference");let savedConfirmed=defaults.bool(forKey:"confirmed");mount=savedMount;defaults.set(savedRef,forKey:"reference");defaults.set(savedConfirmed,forKey:"confirmed");load();manager=CBCentralManager(delegate:self,queue:nil);timer=Timer.scheduledTimer(withTimeInterval:0.35,repeats:true){[weak self] _ in self?.tick()}}
 func load(){reference=defaults.data(forKey:"reference").flatMap{try? JSONDecoder().decode(Vec.self,from:$0)};confirmed=defaults.bool(forKey:"confirmed")}
 func save(){defaults.set(mount,forKey:"mount");defaults.set(reference.flatMap{try? JSONEncoder().encode($0)},forKey:"reference");defaults.set(confirmed,forKey:"confirmed")}
 func reset(){seq=nil;last=0;anchor=nil;quiet=0;vector=nil;stable=false;parked=false;extras=[:]}
 func scan(){guard active,manager.state == .poweredOn else{return};manager.scanForPeripherals(withServices:[service],options:nil);status="Waiting for sensor"}
 func centralManagerDidUpdateState(_ central:CBCentralManager){if central.state == .poweredOn{scan()}else{reset();status="Bluetooth unavailable"}}
 func centralManager(_ central:CBCentralManager,didDiscover p:CBPeripheral,advertisementData:[String:Any],rssi:NSNumber){if !devices.contains(where:{$0.identifier==p.identifier}){devices.append(p)};if peripheral==nil && defaults.string(forKey:"device")==p.identifier.uuidString{connect(p)}}
 func connect(_ p:CBPeripheral){if let old=peripheral{manager.cancelPeripheralConnection(old)};reset();if defaults.string(forKey:"device") != p.identifier.uuidString{reference=nil;confirmed=false;save()};defaults.set(p.identifier.uuidString,forKey:"device");peripheral=p;manager.stopScan();status="Connecting";manager.connect(p)}
 func centralManager(_ central:CBCentralManager,didConnect p:CBPeripheral){guard p==peripheral,active else{central.cancelPeripheralConnection(p);return};p.delegate=self;p.discoverServices([service,extraService])}
 func centralManager(_ central:CBCentralManager,didDisconnectPeripheral p:CBPeripheral,error:Error?){if p==peripheral{peripheral=nil;chars=[];pending=false;reset();scan()}}
 func centralManager(_ central:CBCentralManager,didFailToConnect p:CBPeripheral,error:Error?){if p==peripheral{peripheral=nil;reset();scan()}}
 func peripheral(_ p:CBPeripheral,didDiscoverServices error:Error?){for s in p.services ?? []{p.discoverCharacteristics(s.uuid==service ? [dataID]:ids,for:s)}}
 func peripheral(_ p:CBPeripheral,didDiscoverCharacteristicsFor s:CBService,error:Error?){for c in s.characteristics ?? []{if c.uuid==dataID{p.setNotifyValue(true,for:c)}else if ids.contains(c.uuid){chars.append(c)}}}
 func peripheral(_ p:CBPeripheral,didUpdateValueFor c:CBCharacteristic,error:Error?){guard p==peripheral,active else{return};if let i=ids.firstIndex(of:c.uuid){pending=false;if let d=c.value,error==nil{extras[i]=Extra.decode(d,i,now)};return};guard c.uuid==dataID,error==nil,let d=c.value,let r=Reading.decode(d) else{return};if let old=seq,!Reading.newer(r.seq,old){return};seq=r.seq;guard r.valid else{reset();return};let t=now;let gap=t-last;if gap>0.5{vector=nil;anchor=nil;quiet=0;stable=false};let raw=r.v.mount(mount);let a=1-exp(-min(0.5,max(0.005,gap))/0.35);let next=vector.map{$0.add(raw.add($0.scale(-1)).scale(a))} ?? raw;vector=next;last=t;status="Connected";if r.stable,abs(raw.norm-9.80665)<=0.45,raw.add(next.scale(-1)).norm<=0.20,let u=next.unit{if anchor==nil || u.dot(anchor!)<cos(0.35*Double.pi/180){anchor=u;quiet=t};stable=t-quiet>=2}else{anchor=nil;quiet=0;stable=false}}
 func tick(){if pending && now-pendingAt>2.5{pending=false;chars=[];extras=[:]};if now-last>1.2{vector=nil;stable=false;parked=false;anchor=nil;quiet=0};extras=extras.filter{now-$0.value.time<4};if active,let p=peripheral,p.state == .connected,!pending,!chars.isEmpty{pending=true;pendingAt=now;p.readValue(for:chars[index%chars.count]);index+=1}}
 func calibrate(){guard parked,stable,let v=vector,frame(v) != nil else{return};reference=v.unit;confirmed=false;save()}
 func setActive(_ value:Bool){active=value;if !value{manager.stopScan();if let p=peripheral{manager.cancelPeripheralConnection(p)};reset()}else{scan()}}
}
