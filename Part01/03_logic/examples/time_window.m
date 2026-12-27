%% 【01】R1 逐项还是两两比较
x = [1.5 NaN 2];
lo = [1.5; 2];
pairs = x >= lo
test = x ~= NaN
known = ~isnan(x)

%% 【02】R2 至少一项与恰好一项
a = true;
b = true;
either = a | b
one = a & ~b | ~a & b
check = xor(a,b)

%% 【03】R3 右边会不会取首项
x = [];
keep = ~isempty(x) && x(1) >= 3
stop = isempty(x) || x(1) < 3

%% 【04】R4 按列判断和按行判断
A = [0 0 1; 1 1 1] > 0;
byColumn = any(A,1)
byRow = all(A,2)
whole = all(A,'all')

%% 【05】R5 选中分支后还写几次
cmd = "L";
x = 3;
s = 0;
switch cmd
    case {"low","L"}
        if x > 3
            s = 1;
        end
    case "L"
        s = 2;
    otherwise
        s = -1;
end
s = s + 10

%% 【06】D1 连写比较为何失效
n = [0 1 3 4];
wrong = 1 <= n <= 3
right = (1 <= n) & (n <= 3)

%% 【07】D2 两项是否出自同一帧
a = [1 0] > 0;
b = [0 1] > 0;
wrong = any(a) && any(b)
same = a & b
right = any(same)

%% 【08】D3 第二轮漏写假路径
alarmFlag = 0;
x = 8;
if x >= 8
    alarmFlag = 1;
end
first = alarmFlag;
x = 7;
if x >= 8
    alarmFlag = 1;
end
stale = alarmFlag;
alarmFlag = x >= 8;
traceFlag = [first stale alarmFlag]

%% 【09】D4 谁先接住端点
temp = 70;
if temp >= 50
    wrong = 1;
elseif temp >= 70
    wrong = 2;
else
    wrong = 0;
end
if temp >= 70
    right = 2;
elseif temp >= 50
    right = 1;
else
    right = 0;
end
levels = [wrong right]

%% 【10】P1 哪些时刻落在窗内
t = [1 2 3.5 5 NaN];
inside = (t >= 2) & (t < 5)
hasPoint = any(inside)

%% 【11】P2 这批记录怎样处理
t = [NaN NaN];
inside = (t >= 2) & (t < 5);
hasPoint = any(inside);
if isempty(t)
    state = -2;
elseif all(isnan(t))
    state = -1;
elseif hasPoint
    state = 1;
else
    state = 0;
end
state

%% 【12】P3 在窗内达到门限了吗
t = [1 2 3.5 5 NaN];
v = [3.2 2.8 NaN 3.1 4];
inside = (t >= 2) & (t < 5);
high = v >= 3;
hit = inside & high
alarm = any(hit)
