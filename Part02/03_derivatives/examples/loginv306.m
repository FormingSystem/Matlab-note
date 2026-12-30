%% 【01】 底数改变，斜率也改变
x = 8;
b = [2 0.5];
y = log(x)./log(b);
m = 1./(x*log(b));
fprintf('base   y      slope\n')
fprintf('%4.1f %3g %10.6f\n',[b;y;m])

%% 【02】 同一个输入的三种读数
x = [1 2 10];
a = log(x);
b = log2(x);
c = log10(x);
fprintf(' x      ln   base2  base10\n')
fprintf('%2d %7.4f %7.4f %7.4f\n',[x;a;b;c])

%% 【03】 实部有限，能算作实对数吗
x = [-2 0 2];
z = log(x);
ok = x>0;
fprintf(' x     real    imag  ok\n')
fprintf('%2d %8.4f %7.4f %3d\n', ...
    [x;real(z);imag(z);ok])

%% 【04】 真数的变化率乘进去了吗
x = [0 0.5 2];
u = x.^2+2;
d = 2*x./u;
f = @(t) log(t.^2+2);
h = 1e-5;
q = (f(x+h)-f(x-h))/(2*h);
fprintf('  x   rule   check   miss\n')
fprintf('%3g %7.4f %7.4f %7.4f\n', ...
    [x;d;q;1./u])

%% 【05】 只在余弦为正时取实对数
x = pi*[0 1/3 2/3 1];
u = cos(x);
ok = u>0;
y = NaN(size(x));
d = NaN(size(x));
y(ok) = log(u(ok));
d(ok) = -sin(x(ok))./u(ok);
fprintf(' cos(x)     y        d\n')
fprintf('%7.3f %8.4f %8.4f\n',[u;y;d])

%% 【06】 根号内是对数
x = [0.25 0.5 1 2];
u = log(2*x);
y = NaN(size(x));
d = NaN(size(x));
y(u>=0) = sqrt(u(u>=0));
ok = u>0;
d(ok) = 1./(2*x(ok).*y(ok));
fprintf('   x     y       d\n')
fprintf('%4g %7.4f %8.4f\n',[x;y;d])

%% 【07】 常用对数里的正弦
x = [0 pi/3 pi];
u = 3+sin(x);
d = cos(x)./(u*log(10));
h = 1e-5;
f = @(t) log10(3+sin(t));
q = (f(x+h)-f(x-h))/(2*h);
fprintf('x/pi    rule     check\n')
fprintf('%4.2f %9.5f %9.5f\n',[x/pi;d;q])

%% 【08】 先求商的导数还是先拆开
x = [2 4 6];
r = sqrt(x-1);
u = (x+2)./r;
du = 1./r-(x+2)./(2*r.^3);
a = du./u;
b = 1./(x+2)-0.5./(x-1);
fprintf('x   direct    split\n')
fprintf('%d %9.5f %9.5f\n',[x;a;b])

%% 【09】 负半轴的符号
x = [-2 -0.5 0 0.5 2];
ok = x~=0;
d = NaN(size(x));
q = NaN(size(x));
t = x(ok);
d(ok) = 1./t;
f = @(s) log(abs(s));
h = 1e-5;
q(ok) = (f(t+h)-f(t-h))/(2*h);
fprintf('   x    rule   check\n')
fprintf('%4g %7.3f %7.3f\n',[x;d;q])

%% 【10】 由相对变化率还原导数
x = [1 3];
f = @(t) sqrt(t).*sqrt(t.^2+3)./(t+2).^2;
y = f(x);
r = 0.5./x+x./(x.^2+3)-2./(x+2);
d = y.*r;
h = 1e-5;
q = (f(x+h)-f(x-h))/(2*h);
fprintf('x      r        d       q\n')
fprintf('%d %8.5f %8.5f %8.5f\n',[x;r;d;q])

%% 【11】 取对数时丢失的零点
x = [-1 0 1];
y = x.*(x.^2+2);
ok = y~=0;
r = NaN(size(x));
t = x(ok);
r(ok) = 1./t+2*t./(t.^2+2);
d = y.*r;
allD = 3*x.^2+2;
fprintf(' x   y    y*r   direct\n')
fprintf('%2d %3d %6.2f %7d\n',[x;y;d;allD])

%% 【12】 四种幂在同一点的值和斜率
x = 2;
y = [2^2 x^2 2^x x^x];
d = [0 2*x 2^x*log(2) x^x*(1+log(x))];
fprintf('id   y       d\n')
fprintf('%2d %3d %9.5f\n',[1:4;y;d])

%% 【13】 变幂的两项贡献
x = [0.25 1 2];
f = @(t) t.^(2*t);
y = f(x);
d = y.*(2*log(x)+2);
e = exp(2*x.*log(x));
h = 1e-5;
q = (f(x+h)-f(x-h))/(2*h);
fprintf('   x    rule   check  same\n')
fprintf('%4g %8.4f %8.4f %3d\n', ...
    [x;d;q;abs(y-e)<1e-12])

%% 【14】 从两侧比较对数差商与幂
h = [-0.1 -0.001 0.001 0.1];
q = log1p(h)./h;
p = (1+h).^(1./h);
fprintf('     h     q        p\n')
fprintf('%6g %8.5f %8.5f\n',[h;q;p])

%% 【15】 先加一会损失什么
n = 10.^[2 8 14 16 18];
t = 1./n;
a = (1+t).^n;
b = exp(n.*log1p(t));
lost = (1+t==1);
fprintf('   n   power    stable  lost\n')
fprintf('%4.0e %8.5f %8.5f %3d\n', ...
    [n;a;b;lost])

%% 【16】 角度单位与反正弦的端点
x = [-1 0 0.5 1 1.1];
y = NaN(size(x));
d = NaN(size(x));
on = abs(x)<=1;
ok = abs(x)<1;
y(on) = asin(x(on));
d(ok) = 1./sqrt(1-x(ok).^2);
fprintf('   x     rad      d   deg\n')
fprintf('%4g %7.4f %7.4f %5.1f\n', ...
    [x;y;d;y*180/pi])

%% 【17】 改用度以后斜率也要换算
x = [0 1 3];
d = 1./(1+x.^2);
h = 1e-5;
q = (atand(x+h)-atand(x-h))/(2*h);
fprintf('x    rad     deg     check\n')
fprintf('%d %7.4f %8.4f %8.4f\n', ...
    [x;d;d*180/pi;q])

%% 【18】 负输入下的反正割与反余割
x = [-2 2];
h = 1e-5;
s = (asec(x+h)-asec(x-h))/(2*h);
c = (acsc(x+h)-acsc(x-h))/(2*h);
fprintf(' x   asec    acsc\n')
fprintf('%2d %7.4f %7.4f\n',[x;asec(x);acsc(x)])
fprintf(' x   slopeS   slopeC\n')
fprintf('%2d %8.5f %8.5f\n',[x;s;c])

%% 【19】 反余切在零附近的左右读数
x = [-1 -1e-4 0 1e-4 1];
a = acot(x);
b = pi/2-atan(x);
fprintf('     x    acot    other\n')
fprintf('%6g %8.5f %8.5f\n',[x;a;b])

%% 【20】 反正弦的倒数与反正切的乘积
x = [0.25 0.5];
u = asin(x);
a = -1./(u.^2.*sqrt(1-x.^2));
t = sqrt(x);
b = 2*atan(t)+t./(1+x);
fprintf('   x    recip    product\n')
fprintf('%4g %9.4f %9.4f\n',[x;a;b])

%% 【21】 内层平方，外层反正割
x = [-1 -0.5 0 0.5 1];
u = 2*x.^2;
d = NaN(size(x));
ok = u>1;
v = u(ok);
d(ok) = 4*x(ok)./(v.*sqrt(v.^2-1));
fprintf('   x    u       d\n')
fprintf('%4g %4g %9.5f\n',[x;u;d])

%% 【22】 T1　正向增量，第 1～6 行
k = 1:6;
h = 10.^(-k);
t = 3*h;
z = 1+t;
a = log(z)./(h*log(0.5));
b = log1p(t)./(h*log(0.5));
flag = (z-1~=t)+(z==1);
fprintf(' k      log    log1p  flag\n')
fprintf('%2d %9.5f %9.5f %3d\n',[k;a;b;flag])

%% 【23】 T1　正向增量，第 7～12 行
k = 7:12;
h = 10.^(-k);
t = 3*h;
z = 1+t;
a = log(z)./(h*log(0.5));
b = log1p(t)./(h*log(0.5));
flag = (z-1~=t)+(z==1);
fprintf(' k      log    log1p  flag\n')
fprintf('%2d %9.5f %9.5f %3d\n',[k;a;b;flag])

%% 【24】 T1　正向增量，第 13～18 行
k = 13:18;
h = 10.^(-k);
t = 3*h;
z = 1+t;
a = log(z)./(h*log(0.5));
b = log1p(t)./(h*log(0.5));
flag = (z-1~=t)+(z==1);
fprintf(' k      log    log1p  flag\n')
fprintf('%2d %9.5f %9.5f %3d\n',[k;a;b;flag])

%% 【25】 T1　负向增量，第 1～6 行
k = 1:6;
h = -10.^(-k);
t = 3*h;
z = 1+t;
a = log(z)./(h*log(0.5));
b = log1p(t)./(h*log(0.5));
flag = (z-1~=t)+(z==1);
fprintf(' k      log    log1p  flag\n')
fprintf('%2d %9.5f %9.5f %3d\n',[k;a;b;flag])

%% 【26】 T1　负向增量，第 7～12 行
k = 7:12;
h = -10.^(-k);
t = 3*h;
z = 1+t;
a = log(z)./(h*log(0.5));
b = log1p(t)./(h*log(0.5));
flag = (z-1~=t)+(z==1);
fprintf(' k      log    log1p  flag\n')
fprintf('%2d %9.5f %9.5f %3d\n',[k;a;b;flag])

%% 【27】 T1　负向增量，第 13～18 行
k = 13:18;
h = -10.^(-k);
t = 3*h;
z = 1+t;
a = log(z)./(h*log(0.5));
b = log1p(t)./(h*log(0.5));
flag = (z-1~=t)+(z==1);
fprintf(' k      log    log1p  flag\n')
fprintf('%2d %9.5f %9.5f %3d\n',[k;a;b;flag])

%% 【28】 T2　对照单侧和中心差商
h = [0.1 0.01 1e-5];
fprintf('n     h    left   right  mid\n')
for n = [2 4]
    f = @(x) asin(1-x.^n);
    L = (f(0)-f(-h))./h;
    R = (f(h)-f(0))./h;
    M = (f(h)-f(-h))./(2*h);
    fprintf('%d %5g %7.4f %7.4f %3g\n', ...
        [n+0*h;h;L;R;M])
end

%% 【29】 T2　先算角差再除步长
h = [0.01 1e-5 1e-8];
fprintf('n     h     gap/h    lost\n')
for n = [2 4]
    u = h.^(n/2)/sqrt(2);
    a = 2*asin(u)./h;
    lost = 1-h.^n==1;
    fprintf('%d %5g %10.4g %5d\n', ...
        [n+0*h;h;a;lost])
end
