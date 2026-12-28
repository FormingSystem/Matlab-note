%% 【01】在相邻的两次采样之间
t = [5 4.5]; dt = 2;
u = t ./ dt
k = [floor(u); round(u); ceil(u)]
time = k .* dt

%% 【02】正数和负数向哪里取整
x = [-2.7 -2.5 -2.2 2.2 2.5 2.7];
towardZero = fix(x)
down = floor(x)
up = ceil(x)
nearest = round(x)
stillDouble = isa(nearest,'double')

%% 【03】恰好赶上与严格晚于
t = [3.5 4 4.5 8]; dt = 2; last = 4;
u = t ./ dt;
atOrAfter = ceil(u)
later = floor(u) + 1
index = later + 1
valid = (later >= 0) & (later <= last)

%% 【04】显示相同的两笔读数
format short
x = [1.234561 1.234639]
same = x(1) == x(2)
y = round(x,4)
saved = y(1) == y(2)
gap = x(2) - x(1)

%% 【05】小数位与有效数字
x = [0.01264 12.64 126.4];
places = round(x,2)
digits2 = round(x,2,"significant")
units = round(x,0)
tens = round(x,-1)

%% 【06】正负中点的六种取法
x = [-2.5 -1.5 1.5 2.5 2.6];
away = round(x,TieBreaker="fromzero")
toward = round(x,TieBreaker="tozero")
evens = round(x,TieBreaker="even")
odds = round(x,TieBreaker="odd")
higher = round(x,TieBreaker="plusinf")
lower = round(x,TieBreaker="minusinf")

%% 【07】两种商都能乘回原数
a = -7; m = 3;
q = [floor(a/m) fix(a/m)]
r = [mod(a,m) rem(a,m)]
back = m .* q + r

%% 【08】非零余数的符号跟谁走
a = [7 -7 7 -7 -6]; m = [3 3 -3 -3 3];
byFloor = mod(a,m)
byFix = rem(a,m)
checkM = m .* floor(a ./ m) + byFloor
checkR = m .* fix(a ./ m) + byFix

%% 【09】零除数与小数除法
a = [-7 0 7];
zeroM = mod(a,0)
zeroR = rem(a,0)
u = 0.3 / 0.1;
q = [floor(u) fix(u)]
byHand = 0.3 - 0.1 .* q
builtIn = [mod(0.3,0.1) rem(0.3,0.1)]

%% 【10】周期内的位置和数组下标
codes = [20 40 60 80]; M = numel(codes);
k = [-5 -4 -3 -1 0 4];
phase = mod(k,M)
idx = phase + 1
value = codes(idx)
signed = rem(k,M)

%% 【11】从指定位置出发
M = 4; start = 2;
steps = [-5 -4 -3 0 7];
turns = fix(steps ./ M)
left = rem(steps,M)
pos = mod(start - 1 + steps,M) + 1
wrong = mod(start + steps,M) + 1

%% 【12】原始读数与显示范围
x = [-3 -2 0 4 6]; lo = -2; hi = 4;
rangeEnds = [min(x) max(x)]
low = max(x,lo)
shown = min(low,hi)
changed = shown ~= x
atEdge = (shown == lo) | (shown == hi)

%% 【13】调换限幅次序能否还原
x = [-3 -2 0 4 6]; lo = -2; hi = 4;
shown = min(max(x,lo),hi);
upperFirst = max(min(x,hi),lo)
swapped = min(max(x,hi),lo)
locked = min(max(x,1),1)
fromRaw = min(max(x,lo),8)
fromShown = min(max(shown,lo),8)
