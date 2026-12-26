% 第 2 章　从一次手算追到存盘的值。仅需基础 MATLAB。
% 原码无单位，标定后的有向位移以 mm 计。故障码保留在原记录中。
format short
disp('【2.1.5　读程序】相邻脉冲相隔 2 ms')
pulses = 6;
periods = pulses - 1;
span_ms = 2*periods
assert(periods == 5 && span_ms == 10)
pulses = pulses + 1;
span_ms
assert(pulses == 7 && span_ms == 10)
periods = pulses - 1;
span_ms = 2*periods
assert(periods == 6 && span_ms == 12)

disp('【2.1.5　换一把尺】比较零位两侧的位移')
zeroCode = 8;
pitch_mm = 0.25;
rawCode = 6;
steps = rawCode - zeroCode;
offset_mm = pitch_mm*steps
first_mm = offset_mm;
rawCode = 9;
steps = rawCode - zeroCode;
offset_mm = pitch_mm*steps
first_mm
assert(first_mm == -0.5 && offset_mm == 0.25)

disp('【2.2.3　清单 2.1】核对第一格的位移，单位 mm')
x = 2;
product = 3*x
top = product-3
travel = top/2
assert(product == 6 && top == 3 && travel == 1.5)

disp('【2.2.6　读程序】负号管到哪里')
b = 3;
p = -b^2+1
q = (-b)^2+1
r = -(b^2+1)
assert(p == -8 && q == 10 && r == -10)

disp('【2.2.6　写程序】滑台的平均速度，单位 mm/s')
start_mm = 8;
stop_mm = 14;
dt_s = 20e-3;
v = (stop_mm-start_mm)/dt_s
assert(v == 300)
stop_mm = 5;
v = (stop_mm-start_mm)/dt_s
assert(v == -150)
% 在桌面清除命令行显示后再查 v，批处理保留上面两次回显。
v

disp('【2.3.6　读程序】改码后，哪些值变了')
x = 3;
u = (3*x-3)/2;
abs(u)
d = ans;
x = 0;
abs((3*x-3)/2)
u
d
assert(x == 0 && u == 3 && d == 3 && ans == 1.5)

disp('【2.3.6　写程序】查最大距离的首次位置和剩余帧数')
% 一行八帧，每帧记录一次有向位移，单位 mm。每三帧装一包。
v = [-2 1 -5 4 5 -3 0 2];
[peak,k] = max(abs(v))
signedValue = v(k)
left = rem(size(v,2),3)
assert(peak == 5 && k == 3 && signedValue == -5 && left == 2)

disp('【复习】直线的一个点与行向量的尺寸')
x = 2;
y = 2*x + 1
size(y)
class(y)
x = 3;
y
y = 2*x + 1
assert(x == 3 && y == 7)
D = [2 3 4];
dims = size(D)
[rows,cols] = size(D)
assert(isequal(dims,[1 3]) && rows == 1 && cols == 3)

disp('【2.4.7　读程序，定位乘法与拼接两处信息损失】')
raw = uint8(201);
a = double(2*raw)/4
b = 2*double(raw)/4
c = [raw b]
b
assert(isa(raw,'uint8') && raw == 201 && double(2*raw) == 255)
assert(isa(a,'double') && a == 63.75 && isa(b,'double') && b == 100.5)
assert(isa(c,'uint8') && isequal(double(c),[201 101]))

disp('【2.4.8　写程序，保存三毫秒间隔】')
t0 = 2^25;
t1 = t0+3;
stored = single(t1-t0)
wrong = single(t1)-single(t0)
gap = abs(double(wrong)-(t1-t0))
assert(isa(stored,'single') && stored == 3 && isa(wrong,'single') && wrong == 4)
assert(isa(gap,'double') && gap == 1 && t1-t0 == 3)

disp('【2.5.11　读程序，两项条件是否落在同一帧】')
x = [-1 1.5 256];
r = (x >= 0) & (x <= 255);
w = x == fix(x);
a = any(r) & any(w)
b = any(r & w)
c = ~any(r & w)
assert(isequal(r,[0 1 0]) && isequal(w,[1 0 1]))
assert(a && ~b && c)

disp('【2.5.12　写程序，保留原码、有效标志和通道标签】')
channel = "03";
raw = [str2double("-1") str2double("0") str2double("3")]
valid = (raw >= 0) & (raw <= 255) & (raw == fix(raw))
firstOK = ~isempty(raw) && valid(1)
channel
assert(isa(raw,'double') && isequal(raw,[-1 0 3]))
assert(islogical(valid) && isequal(valid,[0 1 1]) && ~firstOK)
assert(isstring(channel) && channel == "03")

disp('【2.4　补充实验】同一个 2 改以有符号整数保存')
raw = int16(2);
late = double((3*raw-3)/2)
x = double(raw);
travel = (3*x-3)/2
whos raw x travel
assert(late == 2 && travel == 1.5)
product = 3*raw;
top = product-3;
q = top/2;
whos product top q
q
fraction = double(top)/2;
[product top fraction]
fraction
assert(isa(fraction,'double') && fraction == 1.5)
assert(isa(q,'int16') && double(q) == 2)
raw = int16(3);
[double((3*raw-3)/2) (3*double(raw)-3)/2]
raw = int16(20000);
[double(3*raw) 3*double(raw)]
assert(double(3*raw) == 32767 && 3*double(raw) == 60000)
int16([-2.5 -2.4 2.4 2.5])
uint8([-1 -0.5 0.4 0.5 2.5 255.5 300])
assert(isequal(int16([-2.5 2.5]),int16([-3 3])))
assert(isequal(uint8([-0.5 0.5 255.5]),uint8([0 1 255])))
byte = uint8(255);
[double(byte+1) double(byte)+1]
ref = 0.1;
device = single(ref);
gap = abs(double(device)-ref)
tick = 2^24;
[single(tick+1)-single(tick) single((tick+1)-tick)]
step = [0 1 2 3 4];
delta = double(single(tick+step))-tick
assert(isequal(delta,[0 0 2 4 4]))
assert(eps(single(tick)) == 2 && eps(single(2^25)) == 4)
assert(gap > 1e-9 && single(tick+1) == single(tick))

disp('【2.5】判断整数范围，区分数字和文字')
x = [-1 0 255 300];
chained = 0 <= x <= 255
inRange = (0 <= x) & (x <= 255)
assert(all(chained) && isequal(inRange,logical([0 1 1 0])))
decoded = [-1 0 2.5 255 256];
inRange = (0 <= decoded) & (decoded <= 255)
whole = decoded == fix(decoded)
valid = inRange & whole
assert(isequal(valid,logical([0 1 0 1 0])))
chars = '12';
codes = double(chars)
reading = str2double(chars)
alsoReading = str2double("12")
changed = double('21')
value = str2double('21')
assert(isequal(codes,[49 50]) && reading == 12 && alsoReading == 12)
assert(isequal(changed,[50 49]) && value == 21 && isnan(str2double("ERR")))

s = "3";
double('3')
double(s)
double("0")
str2double('3')
str2double(s)
assert(double('3') == 51 && double(s) == 3 && double("0") == 0 && double('0') == 48)
corrected = str2double(s)-0.5
stored = uint8(corrected)
assert(corrected == 2.5 && stored == 3)
s = "0";
uint8(str2double(s)-0.5)
assert(uint8(str2double(s)-0.5) == 0)

disp('【2.6.7　读程序，旧字段和更新后的文件】')
f = [tempname '.mat'];
raw = int16([0 6 -1]);
port = "05";
save(f,'raw','port')
raw = 12;
old = load(f,'raw');
save(f,'raw','-append')
latest = load(f);
old.raw
latest.raw
latest.port
whos raw
assert(isequal(fieldnames(old),{'raw'}) && isa(old.raw,'int16'))
assert(isequal(old.raw,[0 6 -1]) && isa(latest.raw,'double') && latest.raw == 12)
assert(latest.port == "05" && raw == 12)
delete(f)

disp('【2.6.8　写程序，保留新值并读回三项】')
dst = [tempname '.mat'];
raw = int16([8 0 -1]);
valid = (raw >= 0) & (raw <= 255);
port = "08";
save(dst,'raw','valid','port')
raw = 99;
r = load(dst);
raw
r.raw
r.valid
r.port
assert(isa(raw,'double') && raw == 99 && isa(r.raw,'int16'))
assert(isequal(r.raw,[8 0 -1]) && islogical(r.valid) && isequal(r.valid,[1 1 0]))
assert(isstring(r.port) && isscalar(r.port) && r.port == "08")
disp('【2.6.8　核对盘上类型、尺寸和三个值】')
whos('-file',dst)
flags = (r.raw >= 0) & (r.raw <= 255);
all(flags == r.valid)
all(r.raw == int16([8 0 -1]))
r.port == "08"
assert(isequal(flags,r.valid) && all(r.raw == int16([8 0 -1])) && r.port == "08")
delete(dst)

disp('【2.6】读回文件中的三项，保留工作区里的新值')
raw = int16([-1 0 3]);
valid = (raw >= 0) & (raw <= 255);
port = "03";
file = [tempname '.mat'];
save(file,'raw','valid','port')
raw = 99;
rec = load(file);
raw
rec.raw
rec.valid
rec.port
assert(raw == 99 && isequal(rec.raw,int16([-1 0 3])))
assert(isequal(rec.valid,logical([0 1 1])) && rec.port == "03")
delete(file)    % 仅移除本次创建的临时副本
disp('P02_LAB_OK')
