import Foundation
struct Vec: Codable { var x,y,z: Double
 func dot(_ b:Vec)->Double{x*b.x+y*b.y+z*b.z}
 func cross(_ b:Vec)->Vec{Vec(x:y*b.z-z*b.y,y:z*b.x-x*b.z,z:x*b.y-y*b.x)}
 func scale(_ s:Double)->Vec{Vec(x:x*s,y:y*s,z:z*s)}
 func add(_ b:Vec)->Vec{Vec(x:x+b.x,y:y+b.y,z:z+b.z)}
 var norm:Double{sqrt(dot(self))}
 var unit:Vec?{norm > 1e-8 && norm.isFinite ? scale(1/norm):nil}
 func mount(_ r:Int)->Vec{switch r{case 1:return Vec(x:y,y:-x,z:z);case 2:return Vec(x:-x,y:-y,z:z);case 3:return Vec(x:-y,y:x,z:z);default:return self}}
}
struct Reading {let seq:UInt32;let valid,stable:Bool;let v:Vec
 static func decode(_ d:Data)->Reading?{let b=Array(d);guard b.count==20,b[0]==68,b[1]==76,b[2]==1,[0,1,3].contains(b[3]) else{return nil}
 func s(_ i:Int)->Double{Double(Int16(bitPattern:UInt16(b[i]) | UInt16(b[i+1])<<8))}
 let seq=(0..<4).reduce(UInt32(0)){$0 | UInt32(b[4+$1]) << (8*$1)}
 let v=Vec(x:s(8),y:s(10),z:s(12));if b[3]==0{return b[8...19].allSatisfy{$0==0} ? Reading(seq:seq,valid:false,stable:false,v:v):nil}
 guard (849...1151).contains(v.norm),(849...1151).contains(s(18)),abs(v.norm-s(18))<=3,abs(s(14))<=9000,abs(s(16))<=9000 else{return nil}
 return Reading(seq:seq,valid:true,stable:b[3]==3,v:v.scale(0.00980665))}
 static func newer(_ a:UInt32,_ b:UInt32)->Bool{let d=a &- b;return d>0 && d<0x80000000}
}
struct Extra {let flags:Int;let x,y,z:Double;let time:Double
 static func decode(_ d:Data,_ i:Int,_ t:Double)->Extra?{let b=Array(d);guard b.count==20,b[0]==68,b[1]==83,b[2]==1,Int(b[3]) & (i==3 ? 252:254)==0 else{return nil}
 func s(_ n:Int)->Double{Double(Int32(bitPattern:(0..<4).reduce(UInt32(0)){$0 | UInt32(b[n+$1]) << (8*$1)}))}
 return Extra(flags:Int(b[3]),x:s(8),y:s(12),z:s(16),time:t)}
}
func frame(_ v:Vec)->(Vec,Vec,Vec)?{guard let u=v.unit,u.z>=0.9,u.y >= -0.25,abs(u.x)<=0.35 else{return nil};let x=Vec(x:1,y:0,z:0);guard let r=x.add(u.scale(-x.dot(u))).unit,let f=u.cross(r).unit else{return nil};return(u,r,f)}
func angles(_ ref:Vec,_ v:Vec)->(Double,Double)?{guard let (u,r,f)=frame(ref),let n=v.unit,n.dot(u)>0 else{return nil};return(atan2(n.dot(f),n.dot(u))*180/Double.pi,atan2(-n.dot(r),n.dot(u))*180/Double.pi)}
func lifts(_ p:Double,_ r:Double,_ l:Int,_ w:Int)->[Double]?{guard (200...600).contains(l),(100...300).contains(w),abs(p)<=15,abs(r)<=15 else{return nil};let a=Double(l)*tan(p*Double.pi/180),b=Double(w)*tan(r*Double.pi/180);let h=[a+b,a,b,0];return h.map{h.max()!-$0}}
