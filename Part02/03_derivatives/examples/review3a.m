%% 【01】 E01 平方前的那一步
x = [-1 0 1 2];
u = x.^3-3*x+1;
d = 2*u.*(3*x.^2-3);
f = @(z) (z.^3-3*z+1).^2;
h = 1e-5;
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' x   u    d        q\n')
fprintf('%2d %3d %4d %10.5f\n',[x;u;d;q])

%% 【02】 E03 分子逐项除以根式
x = [1 4];
r = sqrt(x);
p = x.^2+2*x+4;
d = 1.5*r+1./r-2./(x.*r);
b = ((2*x+2).*r-p./(2*r))./x;
fprintf('x      d      b\n')
fprintf('%d %6.2f %6.2f\n',[x;d;b])

%% 【03】 E05 正弦因子过零时的斜率
x = [0 1/4 1/2];
p = 2*pi*x;
a = 1+x.^2;
y = a.*sin(p);
d = 2*x.*sin(p)+2*pi*a.*cos(p);
fprintf('   x        y         d\n')
fprintf('%4.2f %8.5f %9.5f\n',[x;y;d])

%% 【04】 E08 隐式方程的竖直方向
x = [0 0];
y = [0 1];
F = x.*exp(y)-y.*sin(2*x);
b = x.*exp(y)-sin(2*x);
c = 2*y.*cos(2*x)-exp(y);
fprintf('y  F  b       c\n')
fprintf('%d %2d %2d %8.4f\n',[y;F;b;c])

%% 【05】 E09 嵌套对数的两道限制
x = [0 0.5 1.25 1.5 2 3];
ok = x>1 & x<2;
t = x(ok);
d = NaN(size(x));
d(ok) = -1./(2-t)+1./(t.*log(t));
fprintf('ok  %d %d %d %d %d %d\n',ok)
fprintf('pos %d   d %.6f\n',[find(ok);d(ok)])

%% 【06】 E10 衰减与相位分别求导
a = 0.5;
b = pi;
t = [0 0.5 1];
r = exp(-a*t);
p = -a*r.*cos(b*t);
q = -b*r.*sin(b*t);
fprintf('t_s     p      q  d_Vps\n')
fprintf('%3.1f %6.3f %6.3f %6.3f\n', ...
    [t;p;q;p+q])

%% 【07】 E12 是角的平方还是输入的平方
x = [0.5 1 1.5];
u = 1-x;
d = -2*asin(u)./sqrt(1-u.^2);
b = -2*u./sqrt(1-u.^4);
f = @(z) asin(1-z).^2;
h = 1e-5;
q = (f(x+h)-f(x-h))/(2*h);
fprintf('  x       d       q       b\n')
fprintf('%3.1f %7.4f %7.4f %7.4f\n', ...
    [x;d;q;b])

%% 【08】 E15 先验点再收集导数项
x = [1 2];
y = [0 0];
F = y+x.*cos(y)-x.^2.*y-2;
b = 1-x.*sin(y)-x.^2;
c = 2*x.*y-cos(y);
ok = (F==0) & (b~=0);
d = NaN(size(x));
d(ok) = c(ok)./b(ok);
fprintf('x   F   b         d\n')
fprintf('%d %3d %3d %9.5f\n',[x;F;b;d])

%% 【09】 E16 分式整体取三次幂
u = [-1 0 1];
r = u.^2+1;
v = (u+1)./r;
p = (1-u.^2-2*u)./r.^2;
d = 3*v.^2.*p;
b = v.^3.*(3./(u+1)-6*u./r);
fprintf(' u      v      d      b\n')
fprintf('%2d %6.2f %6.2f %6.2f\n', ...
    [u;v;d;b])

%% 【10】 E18 两层倒数三角函数
x = [pi/12 pi/4];
u = csc(2*x);
d = 2*u.*cot(2*x).*csc(u).^2;
f = @(z) cot(csc(2*z));
h = 1e-6;
q = (f(x+h)-f(x-h))/(2*h);
fprintf('u         d         q\n')
fprintf('%.0f %9.5f %9.5f\n',[u;d;q])

%% 【11】 E20 指数外层与余割内层
x = [pi/6 5*pi/6];
u = csc(x);
y = exp(-2*u);
d = 2*y.*u.*cot(x);
f = @(z) exp(-2*csc(z));
h = 1e-5;
q = (f(x+h)-f(x-h))/(2*h);
fprintf('       y        d        q\n')
fprintf('%8.5f %8.5f %8.5f\n',[y;d;q])

%% 【12】 E23 倒数套倒数留下的孔
x = [-1 0 0.5 1];
ok = (x~=0) & (2*x~=1);
d = NaN(size(x));
d(ok) = -1./(2*x(ok)-1).^2;
fprintf('   x  ok        d\n')
fprintf('%4.1f %3d %8.4f\n',[x;ok;d])

%% 【13】 E25 乘积放进正弦以后
x = [-1 0 1];
y = [0 -1 0];
u = x.*y;
F = sin(u)+y-x.^2+1;
b = 1+x.*cos(u);
c = 2*x-y.*cos(u);
fprintf(' x   y   F   b   c\n')
fprintf('%2d %3d %3d %3d %3d\n',[x;y;F;b;c])

%% 【14】 E26 两次开方之间的正弦
u = [1 3 5]*pi/6;
x = (u/2).^2;
f = @(z) sqrt(sin(2*sqrt(z)));
y = f(x);
d = cos(u)./(2*y.*sqrt(x));
h = 1e-6;
q = (f(x+h)-f(x-h))/(2*h);
fprintf('     x        d        q\n')
fprintf('%6.3f %8.4f %8.4f\n',[x;d;q])

%% 【15】 E28 底数与指数同时改变
x = [-0.5 0 0.5];
v = 2*x+1;
y = cos(x).^v;
p = 2*log(cos(x));
r = -v.*tan(x);
d = y.*(p+r);
fprintf('   x       p       r       d\n')
fprintf('%4.1f %7.4f %7.4f %7.4f\n', ...
    [x;p;r;d])

%% 【16】 E30 带奇次因子的多项式商
x = [-1 0 2];
f = @(z) (z.^2+1).^2./ ...
    ((z-1).^3.*(z+2).^2);
y = f(x);
r = 4*x./(x.^2+1)-3./(x-1)-2./(x+2);
d = y.*r;
h = 1e-5;
q = (f(x+h)-f(x-h))/(2*h);
fprintf(' x        y       d       q\n')
fprintf('%2d %8.4f %7.4f %7.4f\n', ...
    [x;y;d;q])

%% 【17】 E32 交换内层和外层
x = [0 pi/2];
p = exp(sin(x)).*cos(x);
r = cos(exp(x)).*exp(x);
f = @(z) exp(sin(z))+sin(exp(z));
h = 1e-5;
q = (f(x+h)-f(x-h))/(2*h);
fprintf('     p      r    sum      q\n')
fprintf('%6.3f %6.3f %6.3f %6.3f\n', ...
    [p;r;p+r;q])

%% 【18】 E33 绝对值里的正割与正切
x = [-pi/9 pi/9 pi/3];
u = 3*x;
s = sec(u);
t = tan(u);
v = s-t;
p = (3*s.*t-3*s.^2)./v;
d = -3*s;
fprintf('       v        p        d\n')
fprintf('%8.4f %8.4f %8.4f\n',[v;p;d])

%% 【19】 E36 根号里有带符号的乘积
t = [-2 -1 0 1 2 4];
f = (t>=-2 & t<0) | t>=2;
g = (t>-2 & t<0) | t>2;
s = t(g);
u = log(s.^2/4);
d = NaN(size(t));
d(g) = (u+2)./(2*sqrt(s.*u));
fprintf('%2d  f=%d  g=%d  d=%8.5f\n',[t;f;g;d])
