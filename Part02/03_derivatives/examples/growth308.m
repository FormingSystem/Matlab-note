%% 【01】 每两小时翻倍
t = [0 1 2 4];
t = t(:).';
k = log(2)/2;
N = 120*exp(k*t);
dN = k*N;
fprintf('k = %.6f per h\n',k)
fprintf(' h    count    per_h\n')
fprintf('%2d %8.3f %8.3f\n',[t;N;dN])

%% 【02】 起点为零和系数为零
t = [0 1 2];
a = 0*exp(0.4*t);
b = 30*exp(0*t);
c = -8*exp(-log(2)*t);
fprintf(' t    a    b    c\n')
fprintf('%2d %4d %4d %4g\n',[t;a;b;c])

%% 【03】 连续相对率和整期增幅
k = log(2)/2;
gain = expm1(k);
other = log1p(0.4);
fprintf('k     = %.6f per h\n',k)
fprintf('gain  = %.4f %%\n',100*gain)
fprintf('for 40%%: k = %.6f per h\n',other)

%% 【04】 用两个时刻预测第三个时刻
t = [3 7 11];
n = [200 300 414];
dt = t(2)-t(1);
k = log(n(2)/n(1))/dt;
p = n(1)*exp(k*(t-t(1)));
err = n(3)-p(3);
fprintf('k = %.6f per h\n',k)
fprintf('h     obs     model\n')
fprintf('%2d %6d %9.2f\n',[t;n;p])
fprintf('error = %+.2f %%\n',100*err/n(3))

%% 【05】 起点和初始斜率都相同
t = [0 2 4];
p = 150./(1+4*exp(-0.5*t));
r = 0.5*(1-p/150);
q = 30*exp(0.4*t);
fprintf('h  plateau    rel   exp\n')
fprintf('%d %8.2f %6.3f %7.2f\n',[t;p;r;q])

%% 【06】 用两种底数计算剩余量
H = 6;
t = [0 6 9 12];
k = -log(2)/H;
m = 80*exp(k*t);
b = 80*2.^(-t/H);
fprintf(' h      mg     mg/h   base2\n')
fprintf('%2d %7.3f %8.3f %7.3f\n',[t;m;k*m;b])

%% 【07】 到达指定余量和第一次低于它
k = -log(2)/6;
target = 20;
hit = log(target/80)/k;
t = 0:3:18;
m = 80*2.^(-t/6);
j = find(m < target,1);
fprintf('hit = %.3f h\n',hit)
fprintf('back = %.3f mg\n',80*exp(k*hit))
fprintf('before = %.3f mg\n',m(j-1))
fprintf('first < at %d h\n',t(j))

%% 【08】 从温差恢复外壳温度
room = 20;
k = log((50-room)/(80-room))/10;
t = [0 10 20 30];
d = (80-room)*exp(k*t);
T = room+d;
fprintf('min     gap      C    C/min\n')
fprintf('%3d %7.2f %6.2f %8.3f\n',[t;d;T;k*d])

%% 【09】 还要等多久才到三十度
k = -log(2)/10;
t = log((30-20)/(80-20))/k;
extra = log((30-20)/(50-20))/k;
bad = 80*(50/80)^2;
fprintf('total = %.4f min\n',t)
fprintf('extra = %.4f min\n',extra)
fprintf('back = %.3f C\n',20+30*exp(k*extra))
fprintf('bad at 20 = %.2f C\n',bad)

%% 【10】 升温和浮点舍入
k = -log(2)/10;
t = [0 10 20 600];
d = (8-20)*exp(k*t);
T = 20+d;
fprintf('min       gap        C   eq\n')
fprintf('%3d %10.3g %8.3f %3d\n',[t;d;T;T==20])
fprintf('gap zero = %d\n',d(end)==0)

%% 【11】 固定名义年利率改变计息频率
A0 = 1000;
r = 0.06;
t = 2;
n = [1 2 4 12 365];
A = A0*(1+r./n).^(n*t);
fprintf('per_year   periods    amount\n')
fprintf('%8d %9d %10.4f\n',[n;n*t;A])
fprintf('continuous %17.4f\n',A0*exp(r*t))

%% 【12】 先加一可能丢掉整项
r = 0.06;
n = 1e16;
x = r/n;
ordinary = (1+x)^n;
stable = exp(n*log1p(x));
fprintf('1+x == 1: %d\n',1+x==1)
fprintf('ordinary = %.8f\n',ordinary)
fprintf('stable   = %.8f\n',stable)
fprintf('limit    = %.8f\n',exp(r))
fprintf('annual   = %.5f %%\n',100*expm1(r))

%% 【13】 T1　只用前两笔定参
t = [2 5 8];
y = [80 120 171];
k = log(y(2)/y(1))/(t(2)-t(1));
forecast = y(2)*exp(k*(t(3)-t(2)));
delta = y(3)-forecast;
rel = delta/y(3);
fprintf('k = %.8f per h\n',k)
fprintf('predicted = %.3f\n',forecast)
fprintf('error = %+.4f %%\n',100*rel)
fprintf('pass = %d\n',abs(rel)<=0.05)
fprintf('wrong = %d\n',abs(delta/forecast)<=.05)

%% 【14】 T2　先查目标再查相邻两笔
goal = [17 20 21];
when = Inf(size(goal));
when(goal<=4) = 0;
ok = goal>4 & goal<20;
x = -20*log2((20-goal(ok))/16);
when(ok) = max(1,ceil(x));
t = [when(ok)-1;when(ok)];
u = 20-16*2.^(-t/20);
fprintf('target   first_min\n')
fprintf('%6d %11g\n',[goal;when])
if any(ok)
    fprintf('before = %.5f C\nat = %.5f C\n',u)
end
