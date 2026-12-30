%% 【01】 同样的流量带走多少成分
V = 5;
q = 0.625;
R = [2.25 1.50];
h = R/V;
out = q*h;
fprintf('R_L   frac   q_L/h  out_L/h\n')
a = [R; h; q q; out];
fprintf('%.2f %6.3f %7.3f %8.5f\n',a)

%% 【02】 一分钟的损失和起点速度
V = 5;
q = 0.625;
dt = 1/60;
start = [0 1 2];
R = 2.25*exp(-q/V*start);
rate = q*R/V;
loss = R*(-expm1(-q/V*dt));
fprintf(' h  rate_L/h  est_mL  loss_mL\n')
a = [start; rate; rate*dt*1000; loss*1000];
fprintf('%2d %9.5f %7.4f %8.4f\n',a)

%% 【03】 第 1 问　过程结束时的余量
V = 5;
H = 0.45;
S = 2.5;
spanH = 4;
q = S/spanH;
k = -q/V;
R0 = V*H;
last = R0*exp(k*spanH);
fprintf('R0 = %.3f L\n',R0)
fprintf('k = %.3f /h\n',k)
fprintf('end = %.8f L\n',last)
fprintf('direct = %.8f L\n',R0*exp(-S/V))
fprintf('fraction = %.8f\n',last/V)

%% 【04】 总排量相同的两种时序
V = 5;
t = [0 2 4];
q = [1 0.25];
dS = q.*diff(t);
S = [0 cumsum(dS)];
R = 2.25*exp(-S/V);
even = 2.25*exp(-0.625*t/V);
fprintf('h    S_L    fast_L    even_L\n')
a = [t; S; R; even];
fprintf('%d %6.2f %9.5f %9.5f\n',a)

%% 【05】 先排后补与边排边补
V = 5;
S = 2.5;
n = [1 2 10 100];
batch = 2.25*(1-S./n/V).^n;
flow = 2.25*exp(-S/V);
fprintf('  n    end_L     gap_L\n')
a = [n; batch; flow-batch];
fprintf('%3d %9.6f %9.6f\n',a)
fprintf('continuous = %.6f L\n',flow)

%% 【06】 第 2 问　比例下限对应的边界
V = 5;
H = 0.45;
S = 2.5;
low = 0.25;
base = H*exp(-S/V);
x = V*(1-low/base);
R = H*(V-x);
wrong = V*log(base/low);
fprintf('base = %.9f\n',base)
fprintf('x = %.9f L\n',x)
fprintf('start = %.9f\n',R/V)
fprintf('end = %.9f\n',R*exp(-S/V)/V)
fprintf('other x = %.9f L\n',wrong)
fprintf('other end = %.9f\n',base*(1-wrong/V))

%% 【07】 无解和只能取零的差别
V = 5;
base = 0.45*exp(-2.5/V);
low = [0.25 base 0.28];
ok = low<=base;
cap = NaN(size(low));
cap(ok) = V*(1-low(ok)/base);
fprintf('   limit     ok    max_L\n')
a = [low; ok; cap];
fprintf('%.8f %3d %9.6f\n',a)

%% 【08】 打印相同的两笔比例
x = [0.420 0.421];
h = 0.45*(1-x/5)*exp(-2.5/5);
ok = h>=0.25;
fprintf('x_L    short   h_8dp     ok\n')
a = [x; h; h; ok];
fprintf('%.3f  %.3f  %.8f %d\n',a)

%% 【09】 第 3 问　把预留部分单列
V = 5;
H = 0.45;
f = exp(-2.5/V);
x = [0 V*(1-0.25/(H*f))];
saved = H*x;
initial = H*(V-x);
inside = initial*f;
lost = initial*(-expm1(-2.5/V));
fprintf(' case   held     left    lost\n')
a = [1 2; saved; inside; lost];
fprintf('%3d %8.5f %8.5f %8.5f\n',a)
fprintf('less = %.8f L\n',lost(1)-lost(2))
fprintf('omitting held = %.5f L\n',V*H-inside(2))

%% 【10】 从流出速率独立累计损失
V = 5;
q = 0.625;
x = V*(1-0.25/(0.45*exp(-0.5)));
held = 0.45*x;
last = V*0.25;
fprintf('   n    out_L     error_L\n')
for n = [10 100 1000]
    t = linspace(0,4,n+1);
    h = 0.45*(1-x/V)*exp(-q*t/V);
    out = trapz(t,q*h);
    err = held+last+out-2.25;
    fprintf('%4d %.8f %+.3e\n',n,out,err)
end

%% 【11】 T1　两种流速下的逐时余量
V = 10;
t = [0 1 2];
q = [0.5 1.5; 1 1];
dS = q.*diff(t);
S = [zeros(2,1) cumsum(dS,2)];
R = 5*exp(-S/V);
fprintf('h   SA   SB    RA_L    RB_L\n')
a = [t; S; R];
fprintf('%d %4.1f %4.1f %7.4f %7.4f\n',a)

%% 【12】 T2　比例下限的三种结果
V = 10;
H = 0.5;
S = 2;
base = H*exp(-S/V);
low = [0.35 base 0.42];
ok = low<=base;
x = NaN(size(low));
x(ok) = V*(1-low(ok)/base);
back = H*(V-x)*exp(-S/V)/V;
fprintf(' limit   ok   max_L    check\n')
a = [low; ok; x; back];
fprintf('%.5f %2d %8.5f %.5f\n',a)

%% 【13】 T3　两批流出后的守恒检查
x = [0 2];
held = 0.5*x;
left = 0.5*(10-x);
lost = [0 0];
for b = 1:2
    drain = 1*(left/10);
    lost = lost+drain;
    left = left-drain;
    fprintf('batch %d: %.3f %.3f L\n',b,drain)
end
err = held+left+lost-5;
fprintf('x  held  left   lost    err\n')
a = [x; held; left; lost; err];
fprintf('%d %4.1f %5.2f %6.3f %+.1e\n',a)
