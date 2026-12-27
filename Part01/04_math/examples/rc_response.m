%% 【01】一个时间常数前后
R = 1e3; C = 10e-6;
tau = R*C
t = [0 10 20 50]*1e-3;
x = t ./ tau
v = 3.3*(1 - exp(-x))

%% 【02】初值和终值分别放在哪里
t = [0; 10; 20]; tau = 10;
w = exp(-t ./ tau)
up = 3.3 + (1 - 3.3).*w
down = 1 + (3.3 - 1).*w

%% 【03】零点看不出的两种错误
R = 1e3; C = 10e-6;
ms = [0 10]; t = ms*1e-3;
good = -t ./ (R*C)
wrong = -t ./ R .* C
mixed = -ms ./ (R*C)
v = 3.3*(1 - exp(mixed))

%% 【04】电压给定，反求时刻
v0 = 0; vf = 3.3; L = 2;
tau = 10;
r = (vf - L)/(vf - v0)
hit = -tau*log(r)
back = vf + (v0 - vf)*exp(-hit/tau)

%% 【05】只对可达的门限取对数
v0 = 1; vf = 3; tau = 10;
L = [0 1 2 3 4];
now = v0 >= L
cross = ~now & (L < vf)
never = ~now & ~cross
hit = -tau*log((vf - L(3))/(vf - v0))

%% 【06】最近的一笔达标了吗
tau = 10; dt = 1; L = 2;
hit = -tau*log((3.3 - L)/3.3);
k = [round(hit/dt) ceil(hit/dt)]
t = k .* dt;
v = 3.3*(1 - exp(-t ./ tau))
pass = v >= L
index = k + 1

%% 【07】电容翻倍，记录到第几毫秒
R = 1e3; C = [10 20]*1e-6;
tau = R .* C * 1e3
hit = -tau .* log(1.3/3.3)
dt = 1; k = ceil(hit ./ dt)
before = 3.3*(1 - exp(-(k-1).*dt ./ tau))
at = 3.3*(1 - exp(-k.*dt ./ tau))
inWindow = k .* dt <= 18

%% 【08】正好落在采样点
t = [60 70 80]; tau = 70;
L = 1 - exp(-1);
v = 1 - exp(-t ./ tau)
met = v >= L
over = v > L
guess = [ceil(0.07/0.01) ceil(70/10)]

%% 【09】显示相同，差额还在吗
x = [10 40 1000];
tail = exp(-x)
p = 1 - tail
same = p == 1
gone = tail == 0

%% 【10】用尾差判断允许误差
x = [5 6 9];
gap = 3.3*exp(-x)
v = 3.3 - gap
ok = gap <= 0.01
need = log(3.3/0.01)

%% 【11】很短时间内的进度
x = [1e-18 1e-12 1];
tail = exp(-x);
lost = tail == 1
direct = 1 - tail;
ratio = direct ./ x

%% 【12】直接求小变化量
x = [1e-18 1e-12 1];
p = -expm1(-x);
ratio = p ./ x
first = p(1)
tinyV = 3.3*first

%% 【13】从很小的进度反算时间
p = 1e-18; tau = 10;
direct = -tau*log(1-p)
stable = -tau*log1p(-p)
back = -expm1(-stable/tau)
lost = 1 - (1-p)
