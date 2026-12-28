%% 【01】先检查，再减一
k = 2;
while k > 0
    disp(k)
    k = k - 1;
end
left = k
%% 【02】单行格式
k = 2;
while k > 0, disp(k), k = k - 1; end
left = k
%% 【03】一次判断和反复检查
a = 2;
if a > 0
    a = a - 1;
end
b = 2;
while b > 0
    b = b - 1;
end
disp([a b])
%% 【04】条件变假后还有两句
k = 2;
s = 0;
while k > 0
    k = k - 1;
    s = s + k;
    disp([k s])
end
result = s + 10
%% 【05】电压差减半
e = 8;
n = 0;
while e > 2
    e = e/2;
    n = n + 1;
    disp([n e])
end
after = [n e]
%% 【06】零轮也要检查
e = 2;
n = 0;
before = 99;
while e > 2
    before = e;
    e = e/2;
    n = n + 1;
end
disp([n before e])
%% 【07】等于界限时再做吗
e = 4;
n = 0;
while e >= 2
    e = e/2;
    n = n + 1;
    disp([n e])
end
after = [n e]
%% 【08】从界限上方跨到下方
e = 6;
n = 0;
while e > 2
    e = e/2;
    n = n + 1;
    disp([n e])
end
after = [n e]
%% 【09】非零、含零和空
v = [-2 3];
n = 0;
while v
    n = n + 1;
    v(1) = 0;
end
disp([n v])
v = [];
while v
    n = n + 1;
    v = [];
end
after = n
%% 【10】两路同时超出才继续
e = [8 4];
n = 0;
while e > 2
    e = e/2;
    n = n + 1;
end
disp([n e])
ok = all(e <= 2)
%% 【11】还有一路超出就继续
e = [8 4];
n = 0;
while any(e > 2)
    e = e/2;
    n = n + 1;
end
disp([n e])
ok = all(e <= 2)
%% 【12】按列还是整张表
A = [0 5;0 1];
byColumn = any(A > 2)
hasHigh = any(A(:) > 2)
x = [];
emptyOK = all(x(:) <= 2)
ok = ~isempty(x) && all(x(:) <= 2)
%% 【13】找第一笔达标的记录
x = [8 5 2 7];
k = 1;
while k <= numel(x) && x(k) > 2
    disp([k x(k)])
    k = k + 1;
end
found = k <= numel(x);
disp([k found])
if found
    value = x(k)
end
%% 【14】读完也没有命中
x = [8 5];
k = 1;
while k <= numel(x) && x(k) > 2
    k = k + 1;
end
found = k <= numel(x)
position = k
%% 【15】两侧偏差与短路或
d = -6;
n = 0;
while (d < -2) || (d > 2)
    d = d/2;
    n = n + 1;
    disp([n d])
end
after = [n d]
%% 【16】条件中的单个与和或
x = [];
n = 0;
while ~isempty(x) & (x(1) > 2)
    n = n + 1;
    x = [];
end
disp(n)
while isempty(x) | (x(1) > 2)
    x = 1;
    n = n + 1;
end
disp([n x])
%% 【17】漏掉更新时限制轮数
e = 8;
n = 0;
while e > 2 && n < 3
    n = n + 1;
    disp([n e])
end
ok = e <= 2
%% 【18】保存下来的条件值
e = 8;
needAdjust = e > 2;
n = 0;
while needAdjust && n < 3
    e = e/2;
    n = n + 1;
    disp([n e needAdjust])
end
stillHigh = e > 2
%% 【19】达到目标还是用完次数
e = 8;
n = 0;
limit = 2;
while e > 2 && n < limit
    e = e/2;
    n = n + 1;
end
ok = e <= 2;
atLimit = n == limit;
disp([n e ok atLimit])
%% 【20】越过目标和浮点停滞
k = 1;
n = 0;
while k ~= 6 && n < 4
    k = k + 2;
    n = n + 1;
    disp([n k])
end
x = 1;
step = eps(x)/4;
stuck = x + step == x
%% 【21】R1　最后一轮的写入
k = 5;
s = 0;
while k > 1
    k = k - 2;
    s = s + k;
    disp([k s])
end
after = [k s]
%% 【22】R2　只改等号
e = 4;
n = 0;
while e > 2
    e = e/2;
    n = n + 1;
end
disp([n e])
%% 【23】P1　统计开头连续的合格帧
v = [1 2 4 1];
k = 1;
s = 0;
while k <= numel(v) && v(k) <= 2
    s = s + v(k);
    k = k + 1;
end
count = k - 1;
disp([count s])
%% 【24】P2　限次修正带符号偏差
d = -9;
n = 0;
limit = 3;
while abs(d) > 2 && n < limit
    d = d/2;
    n = n + 1;
end
ok = abs(d) <= 2;
disp([n d ok])
