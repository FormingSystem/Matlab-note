% 第 2 章编程练习 P1 至 P3。只需基础 MATLAB。
% 码值无量纲，位移与偏差用 mm。每题从自己的输入开始。
format short
format compact

disp('【章末 P1　码值 2 能看出半毫米差异】')
raw = int16(2);
num = 5*raw-1
q = num/2
late = double(q)
early = (5*double(raw)-1)/2
assert(isa(num,'int16') && num == 9 && isa(q,'int16') && q == 5)
assert(isa(late,'double') && late == 5 && isa(early,'double') && early == 4.5)

disp('【章末 P1　码值 3 掩盖了取整】')
raw = int16(3);
num = 5*raw-1
q = num/2
late = double(q)
early = (5*double(raw)-1)/2
assert(isa(num,'int16') && num == 14 && isa(q,'int16') && q == 7)
assert(late == 7 && early == 7)

disp('【章末 P2　并列最远，只有第三帧越界】')
u = [1 -4 4 -2];
[peak,k] = max(abs(u))
atPeak = u(k)
outside = (u < -4) | (u > 3)
alarm = any(outside)
assert(peak == 4 && k == 2 && atPeak == -4)
assert(islogical(outside) && isequal(outside,[0 0 1 0]) && alarm)

disp('【章末 P2　只把第三帧改到右边界】')
u = [1 -4 3 -2];
[peak,k] = max(abs(u))
atPeak = u(k)
outside = (u < -4) | (u > 3)
alarm = any(outside)
assert(peak == 4 && k == 2 && atPeak == -4)
assert(isequal(outside,[0 0 0 0]) && ~alarm)

disp('【章末 P3　按原值判定，保存通道和五帧记录】')
port = "07";
raw = [-1 0 2.5 255 256];
ok = (raw >= 0) & (raw <= 255) & (raw == fix(raw))
file = [tempname '.mat'];
save(file,'port','raw','ok')
whos('-file',file)
assert(isequal(sort(who('-file',file)),{'ok';'port';'raw'}))

disp('【章末 P3　读回记录，保留工作区的新值】')
raw = 99;
r = load(file);
raw
r.port
r.raw
r.ok
assert(isa(raw,'double') && raw == 99 && isa(r.raw,'double'))
assert(isstring(r.port) && isscalar(r.port) && r.port == "07")
assert(isequal(r.raw,[-1 0 2.5 255 256]))
assert(islogical(r.ok) && isequal(r.ok,[0 1 0 1 0]))

disp('【章末 P3　核对原值、标志和通道】')
again = (r.raw >= 0) & (r.raw <= 255) & (r.raw == fix(r.raw));
all(r.raw == [-1 0 2.5 255 256])
all(r.ok == again)
r.port == "07"
assert(isequal(again,r.ok))

disp('【章末 P3　先转成字节会错判哪几帧】')
byte = uint8(r.raw)
x = double(byte);
after = (x >= 0) & (x <= 255) & (x == fix(x))
lost = after ~= r.ok
assert(isa(byte,'uint8') && isequal(byte,[0 0 3 255 255]))
assert(islogical(after) && isequal(after,[1 1 1 1 1]))
assert(islogical(lost) && isequal(lost,[1 0 1 0 1]))
delete(file)    % 只移除本题生成的临时文件
disp('P02_PRACTICE_OK')
