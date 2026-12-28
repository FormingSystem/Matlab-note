%% 【01】把三笔模与相角配成三对
m = [2 3 5]; d = [0 90 -90];
u = exp(1i*deg2rad(d));
z = m .* u
shape = size(z)
second = z(2)

%% 【02】先去零点还是先放大
raw = [3 5 9]; gain = [2 3 4];
net = raw - 1
y = net .* gain
wrong = raw .* gain - 1
back = net + 1

%% 【03】一把尺和三把尺
x = [2 4 7];
one = x * 3
same = x .* 3
g = [3 2 5];
each = x .* g

%% 【04】除号的方向和零分母
a = [6 8]; b = [2 4];
right = a ./ b
left = a .\ b
flipped = b ./ a
invB = 1 ./ b
edge = [6 0 0] ./ [2 2 0]
other = [6 0 0] ./ [0 2 0]

%% 【05】乘回去了，商有几个
a = [6 12]; b = [2 4];
pair = a ./ b
common = a / b
sizes = [size(pair); size(common)]
first = pair .* b
second = common * b

%% 【06】底数和指数怎样配对
x = [2 3 4]; p = [3 2 0];
squares = x .^ 2
powers = 2 .^ p
paired = x .^ p
neg = -x .^ 2
pos = (-x) .^ 2

%% 【07】两组分量的长度
x = [3 5]; y = [4 12];
try
    bad = x^2;
catch err
    disp(err.identifier)
    clear err
end
sq = x.^2 + y.^2
radius = sqrt(sq)
check = sqrt(5^2 + 12^2)

%% 【08】一列乘一行
x = [2 4 7]; g = [3; 5];
inputs = [size(g); size(x)]
G = g .* x
shape = size(G)
cell23 = G(2,3)
byHand = g(2) * x(3)

%% 【09】两个长度不同的行向量
x = [2 4 7]; g = [3 5];
try
    bad = g .* x;
catch err
    disp(err.identifier)
    clear err
end
g = [3 5 2];
paired = g .* x
shape = size(paired)

%% 【10】一行数给两种函数
x = [9 1 16 4];
rootsOfX = sqrt(x)
peak = max(x)
sizes = [size(x); size(rootsOfX); size(peak)]

%% 【11】两路分别校正
x = [2 4]; gain = [3 2];
y = x .* gain
shape = size(y)
swapped = x .* [2 3]

%% 【12】试遍所有组合
x = [2 4]; gain = [3; 2];
gridOut = gain .* x
shape = size(gridOut)
chosen = [gridOut(1,1) gridOut(2,2)]

%% 【13】把两个乘积相加
x = [2 4]; gain = [3; 2];
total = x * gain
shape = size(total)
check = x(1)*gain(1) + x(2)*gain(2)
