%% 【01】 Z01　连续增长与整期增幅
N0 = 640;
k = 0.08;
exact = N0*exp(k*3);
other = N0*(1+k)^3;
fprintf('model = %.3f\n',exact)
fprintf('other = %.3f\n',other)
fprintf('one hour = %.4f %%\n',100*(exp(k)-1))

%% 【02】 Z02　半小时翻倍
D = 30/60;
k = log(2)/D;
N = @(t) 75*exp(k*t);
hit = log(1400/75)/k;
fprintf('k = %.6f /h\n',k)
fprintf('N = %.2f\n',N(2))
fprintf('rate = %.3f /h\n',k*N(2))
fprintf('time = %.6f h\n',hit)
fprintf('check = %.3f\n',N(hit))

%% 【03】 Z03　由两次计数求变化率
k = log(150/60)/1.5;
N = @(t) 60*exp(k*t);
hit = log(1000/60)/k;
fprintf('k = %.6f /h\n',k)
fprintf('N = %.3f\n',N(3))
fprintf('rate = %.3f /h\n',k*N(3))
fprintf('time = %.6f h\n',hit)
fprintf('check = %.3f\n',N(hit))

%% 【04】 Z04　从非零时刻倒推
k = log(800/200)/(5-1);
N = @(t) 200*exp(k*(t-1));
hit = 1+log(1500/200)/k;
fprintf('100k = %.5f\n',100*k)
fprintf('start = %.3f\n',N(0))
fprintf('N = %.3f\n',N(3.5))
fprintf('rate = %.3f /h\n',k*N(3.5))
fprintf('time = %.6f h\n',hit)
fprintf('check = %.3f\n',N(hit))

%% 【05】 Z05　更换估计时段
ka = log(120/100)/10;
kb = log(180/150)/10;
kc = log(204/180)/10;
a = @(t) 100*exp(ka*t);
b = @(t) 150*exp(kb*(t-20));
c = @(t) 180*exp(kc*(t-30));
p = [a(30) a(40) b(40) c(50)];
y = [180 204 204 220];
err = 100*(y-p)./y;
fprintf('   pred   data    err(%%)\n')
fprintf('%7.2f %6.0f %9.3f\n',[p;y;err])

%% 【06】 Z06　外推与留出检验
ka = log(60/50)/5;
kb = log(90/60)/10;
kc = log(108/90)/10;
pred = [50*exp(ka*15) 60*exp(kb*20) ...
        90*exp(kc*15) 90*exp(kc*20)];
data = [90 108 114];
err = 100*(data-pred(1:3))./data;
fprintf('   pred   data    err(%%)\n')
fprintf('%7.2f %6.0f %9.3f\n', ...
    [pred(1:3);data;err])
fprintf('next = %.2f\n',pred(4))

%% 【07】 Z07　一级损失与保留比例
C0 = 96;
k = -0.02;
C = @(t) C0*exp(k*t);
t = log(0.85)/k;
fprintf('time = %.5f s\n',t)
fprintf('C = %.3f mg/L\n',C(t))
fprintf('C/C0 = %.3f\n',C(t)/C0)
t2 = log(0.15)/k;
fprintf('other = %.5f s\n',t2)
fprintf('back = %.3f mg/L\n',C(t2))

%% 【08】 Z08　质量降到指定值
H = 18;
m = @(t) 64*2.^(-t/H);
hit = H*log(64/10)/log(2);
fprintf('m(27) = %.4f mg\n',m(27))
fprintf('time = %.5f d\n',hit)
fprintf('check = %.4f mg\n',m(hit))
days = ceil(hit)+[-1 0];
fprintf('bracket = %.2f %.2f mg\n',m(days))

%% 【09】 Z09　不满整段的半衰期
H = 20;
k = -log(2)/H;
m = @(t) 120*exp(k*t);
t = log(9/120)/k;
fprintf('m(65) = %.4f mg\n',m(65))
fprintf('time = %.5f yr\n',t)
fprintf('check = %.4f mg\n',m(t))
fprintf('floor = %.4f mg\n',m(60))

%% 【10】 Z10　由保留比例反求半衰期
k = log(0.72)/8;
r = [1/2 1/3];
t = log(r)/k;
back = 0.72 .^ (t/8);
fprintf('k = %.6f /min\n',k)
fprintf('   ratio      min     back\n')
fprintf('%8.5f %8.4f %8.5f\n',[r;t;back])

%% 【11】 Z11　从残留比例估计年代
H = 5000;
r = 68/100;
age = -H*log(r)/log(2);
fprintf('age = %.3f yr\n',age)
fprintf('check = %.4f\n',2^(-age/H))
fprintf('other = %.3f yr\n',-H*log(1-r)/log(2))

%% 【12】 Z12　零回显与检测下限
H = 5000;
t = 8e6;
limit = 0.002;
n = t/H;
r = 2^(-n);
lg = -n*log10(2);
last = -H*log(limit)/log(2);
fprintf('halves = %d\n',n)
fprintf('stored = %g\n',r)
fprintf('log10 = %.6f\n',lg)
fprintf('detect = %d\n',lg>=log10(limit))
fprintf('latest = %.3f yr\n',last)

%% 【13】 Z13　改用较长的半衰期
H = 2e6;
t = 8e6;
limit = 0.002;
r = 2^(-t/H);
last = -H*log(limit)/log(2);
fprintf('ratio = %.5f\n',r)
fprintf('detect = %d\n',r>=limit)
fprintf('latest = %.3f yr\n',last)
fprintf('check = %.5f\n',2^(-last/H))
