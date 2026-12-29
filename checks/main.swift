import Foundation
let ref=Vec(x:0,y:0,z:1)
assert(angles(ref,ref)!.0 == 0)
assert(lifts(0,0,400,180)! == [0,0,0,0])
assert(lifts(16,0,400,180)==nil)
assert(lifts(1,0,0,180)==nil)
assert(Reading.newer(0,UInt32.max))
assert(!Reading.newer(2,2))
var b=Array(repeating:UInt8(0),count:20);b[0]=68;b[1]=76;b[2]=1;b[3]=3;b[12]=232;b[13]=3;b[18]=232;b[19]=3
assert(Reading.decode(Data(b))?.stable == true)
b[18]=0;assert(Reading.decode(Data(b))==nil)
print("8 checks passed")
