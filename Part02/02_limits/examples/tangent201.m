%% 【01】 先重算六秒的平均变化率
t = [0 6];
U = 6*exp(-t/3);
rate = diff(U)./diff(t);
fprintf('%g %.6f\n',[t;U])
fprintf('%.6f %g %.6f\n',diff(U),diff(t),rate)

%% 【02】 给定一点再取另一点
f = @(x) x.^2+1;
a = 2;
x = 3;
dx = x-a;
dy = f(x)-f(a);
m = dy/dx;
lineY = @(z) f(a)+m*(z-a);
fprintf('%g %g %g %g\n',a,f(a),x,f(x))
fprintf('%g %g %g\n',dx,dy,m)
fprintf('%g %g\n',lineY(a),lineY(x))

%% 【03】 从左右两侧向同一个点靠近
f = @(x) x.^2+1;
a = 2;
h = [-1 -0.1 -0.01 0.01 0.1 1];
x = a+h;
m = (f(x)-f(a))./(x-a);
fprintf('%5.2f %4.2f %.4f\n',[h;x;m])
fprintf('%g %g\n',(f(a)-f(a))/(a-a),2*a)

%% 【04】 切线还能与曲线再次相交
g = @(x) x.^2.*(x-1);
x = [-0.1 -0.01 0.01 0.1 1];
m = (g(x)-g(0))./x;
fprintf('%5.2f %10.6f %8.4f\n',[x;g(x);m])

%% 【05】 固定一笔和相邻两笔
t = [0 2 3 4 6];
u = 6*exp(-t/3);
p = 3;
j = [1 2 4 5];
m = (u(j)-u(p))./(t(j)-t(p));
v = diff(u)./diff(t);
fprintf('%g %g %.6f %g %g %.6f\n', ...
    [repmat(t(p),size(j));t(j);m; ...
    t(1:end-1);t(2:end);v])

%% 【06】 第三秒两侧的电压变化率
U = @(t) 6*exp(-t/3);
a = 3;
h = [1 0.1 0.01 0.001];
L = (U(a)-U(a-h))./h;
R = (U(a+h)-U(a))./h;
M = (L+R)/2;
fprintf('%.3f %.6f %.6f\n',[h;L;R])
fprintf('%.7f %.7f\n',U(a),M(end))

%% 【07】 输入点和函数值各查一次
f = @(x) x.^2+1e6;
a = 2;
h = [1e-3 1e-6 1e-10 1e-12 1e-16];
x = a+h;
dx = x-a;
dy = f(x)-f(a);
fprintf('%.0e %.3g %.3g %.6g\n', ...
    [h;dx;dy;dy./dx])

%% 【08】 对称取点会掩盖尖角
f = @(x) abs(x-2);
a = 2;
h = [1 0.5 0.25];
L = (f(a)-f(a-h))./h;
R = (f(a+h)-f(a))./h;
C = (f(a+h)-f(a-h))./(2*h);
fprintf('%.2f %g %g %g\n',[h;L;R;C])

%% 【09】 固定两毫秒的电荷读数
t = 0:4;
q = [12 8.4 6 4.4 3.2];
p = 3;
j = [1 2 4 5];
dt = t(j)-t(p);
dq = q(j)-q(p);
m = dq./dt;
fprintf('%g %2g %5.1f %5.2f\n',[t(j);dt;dq;m])
rate = mean(m(2:3));
fprintf('%.2f %.2f\n',rate,-rate)

%% 【10】 两段用时不再相等
t = [1 2 4];
q = [8.4 6 3.2];
dt = diff(t);
m = diff(q)./dt;
avg = mean(m);
span = (q(3)-q(1))/(t(3)-t(1));
weighted = sum(m.*dt)/sum(dt);
fprintf('%g %.4f\n',[dt;m])
fprintf('%.4f %.4f %.4f\n',avg,span,weighted)

%% 【11】 从第 2 秒末起算平均速度
s = @(t) 4.9*t.^2;
a = 2;
h = [1 0.1 0.01 0.001];
b = a+h;
v = (s(b)-s(a))./h;
fprintf('%.3f %.6f %.4f\n',[b;s(b);v])
fprintf('%.1f %.1f\n',s(a),60-s(max(b)))

%% 【12】 改用离地高度
t = [1.9 2 2.1];
s = 4.9*t.^2;
y = 60-s;
down = diff(s)./diff(t);
up = diff(y)./diff(t);
fprintf('%.1f %.1f %.2f %.2f\n', ...
    [t(1:2);t(2:3);down;up])
fprintf('%.2f %.2f\n',mean(up),abs(mean(up)))

%% 【13】 水箱在第四分钟末的流量
t = 0:2:10;
V = [90 64 42 26 14 6];
p = 3;
j = [1 2 4 5 6];
m = (V(j)-V(p))./(t(j)-t(p));
fprintf('%2g %2g %.3f\n',[t(j);V(j);m])
rate = mean(m(2:3));
fprintf('%.2f %.2f\n',rate,-rate)

%% 【14】 从累计脉冲数反查速率
t = [0 2 4 6 8];
c = [120 146 182 230 284];
i = [1 2 3];
j = [5 3 4];
v = (c(j)-c(i))./(t(j)-t(i));
fprintf('%g %g %.2f\n',[t(i);t(j);v])
fprintf('%.2f %.2f\n',mean(v(2:3)),c(3)/t(3))

%% 【15】 有理函数在给定点处的割线
f = @(x) 2./(x-1);
a = 3;
h = [-0.5 -0.1 -0.01 0.01 0.1 0.5];
x = a+h;
m = (f(x)-f(a))./(x-a);
fprintf('%.2f %.6f %.6f\n',[x;m;-1./(x-1)])

%% 【16】 余弦曲线在零点附近
f = @(x) cos(pi*x/2);
a = 1;
h = [0.1 0.01 0.001 1e-5];
L = (f(a)-f(a-h))./h;
R = (f(a+h)-f(a))./h;
fprintf('%.5f %.6f %.6f\n',[h;L;R])
fprintf('%.3g %.8f\n',f(a),(L(end)+R(end))/2)

%% 【17】 高度降低时的速度
y = @(t) 75-4.9*t.^2;
a = 3;
h = [0.5 0.1 0.01 0.001];
v = (y(a+h)-y(a))./h;
fprintf('%.3f %.4f %.4f\n',[h;y(a+h);v])

%% 【18】 上抛后的位置与方向
s = @(t) 12*t-2*t.^2;
a = [1 3 4];
h = 0.001;
L = (s(a)-s(a-h))/h;
R = (s(a+h)-s(a))/h;
fprintf('%g %g %.3f %.3f\n',[a;s(a);L;R])
fprintf('%g %g\n',s(2),s(4))

%% 【19】 从位置表估计小车速度
t = 0:6;
s = [0 1 4 9 15 22 32];
i = [2 3 4 3];
j = [6 4 5 5];
v = (s(j)-s(i))./(t(j)-t(i));
fprintf('%g %g %.2f\n',[t(i);t(j);v])
fprintf('%.2f %.2f\n',mean(v(2:3)),v(4))

%% 【20】 正弦和余弦合成的位置
s = @(t) 3*sin(pi*t)+2*cos(pi*t);
a = 1;
h = [0.5 0.1 0.01 0.001 1e-5];
L = (s(a)-s(a-h))./h;
R = (s(a+h)-s(a))./h;
fprintf('%.5f %.6f %.6f\n',[h;L;R])
v = (L(end)+R(end))/2;
fprintf('%.7f %.7f\n',v,abs(v))

%% 【21】 六次取点得到的割线斜率
f = @(x) sin(8*pi*(x-1));
a = 1;
h = [-0.5 -0.25 -0.125 0.125 0.25 0.5];
m = (f(a+h)-f(a))./h;
fprintf('%6.3f %10.3g\n',[h;m])
fprintf('%.4f %g\n',a+1/16,f(a+1/16))

%% 【22】 在相邻零点之间再取点
f = @(x) sin(8*pi*(x-1));
a = 1;
h = [0.0625 0.01 0.005 0.001 1e-5];
L = (f(a)-f(a-h))./h;
R = (f(a+h)-f(a))./h;
fprintf('%.5f %.6f %.6f\n',[h;L;R])
