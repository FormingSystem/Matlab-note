%% 【01】 电阻能调到哪个值
V = @(R) 5*R./(1000+R);
q = [0 3 10/3 4 5];
reach = q>=0 & q<=V(2000);
ok = q~=5;
R = NaN(size(q));
R(ok) = 1000*q(ok)./(5-q(ok));
fprintf('%7.4f %d %d %7.1f %7.4f\n', ...
    [q;reach;ok;R;V(R)])

%% 【02】 从表的两端查找
t = [0 1 2 3];
u = [1 4 4 2];
fprintf('%g %g\n',[t;u])
fprintf('%g %g\n',u(t==2),sum(u==4))
disp(t(u==4))

%% 【03】 对称性和上升区间
x = -2:2;
f = @(x) x.^3-x;
y = f(x);
fprintf('%2g %2g %2g\n',[x;y;f(-x)])
fprintf('%g %g %g %g\n',diff(y))
fprintf('%.3f %.3f\n',f(0),f(0.5))

%% 【04】 和、商与两种复合次序
x = [-3 -2 -1 0 1 2];
f = @(x) sqrt(x+1);
g = @(x) x-1;
a = x>=-1;
b = a & g(x)~=0;
c = g(x)>=-1;
d = a;
fprintf('%2g %d %d %d %d\n',[x;a;b;c;d])
fprintf('%g %.4f\n',f(g(2)),g(f(2)))

%% 【05】 由旧坐标算出新坐标
f = @(x) x.^2+1;
g = @(x) 3-f(2-x);
u = [1 2 4];
x = 2-u;
fprintf('%d %2d %2d %3d %3d\n', ...
    [u;f(u);x;3-f(u);g(x)])

%% 【06】 两个角与同一个正弦值
d = [-30 30 150];
u = sind(d);
p = asind(u);
fprintf('%3g %5.2f %3g %5.2f\n', ...
    [d;u;p;sind(p)])
fprintf('%.6f\n',asin(0.5))

%% 【07】 过原点与可加性
f = @(x) x.^2;
s = [0 1];
t = [2 2];
fprintf('%d %d %d %d\n', ...
    [s;t;f(s+t);f(s)+f(t)])

%% 【08】 相同的函数值
s = [2 -2];
t = [2 2];
fprintf('%2d %d %d %d %d\n', ...
    [s;t;s.^3==t.^3;s.^2==t.^2;s==t])

%% 【09】 反查与取倒数
y = [1 2];
a = y/2;
b = 1./(2*y);
fprintf('%d %.2f %.2f %.2f %.2f\n', ...
    [y;a;b;2*a;2*b])

%% 【10】 两次平移的先后
f = @(x) x+3;
g = @(x) x-2;
h = @(x) 2*x;
x = [-1 0 2];
fprintf('%2d %d %d %2d %2d\n', ...
    [x;f(g(x));g(f(x));h(g(x));g(h(x))])

%% 【11】 平方在对数里面
x = [2 -2];
a = log(x.^2);
b = 2*log(x);
c = 2*log(abs(x));
fprintf('%2g %.4f %.4f %.4f %.4f\n', ...
    [x;a;real(b);imag(b);c])

%% 【12】 从正切值返回角度
d = [-45 0 45 135];
u = tand(d);
p = atand(u);
fprintf('%3g %2g %3g\n',[d;u;p])

%% 【13】 折线与水平线的交点
x = [-3 -1 1 3];
y = [1 3 -1 1];
s = diff(y)./diff(x);
disp(s)
q = 2;
j = [1 2];
r = x(j)+(q-y(j))./s(j);
disp(r)
disp(y(j)+s(j).*(r-x(j)))
z = [1 3 2 2];
m = diff(z)./diff(x);
k = 3;
bad = x(k)+(q-z(k))/m(k);
fprintf('%g %g %g %g\n',m(k),bad,x(k:k+1))

%% 【14】 两个方向的差商
p = @(t) t.^2+3*t;
a = 2;
h = [-1 0 1];
d = p(a+h)-p(a);
fprintf('%2d %2d %2d %4g %d\n', ...
    [h;p(a+h);d;d./h;2*a+3+h])

%% 【15】 变换后的定义域和极值
x = [-3 -1 1 3];
y = [1 3 -1 1];
t = x+1;
u = 2-y;
fprintf('%2g %2g\n',[t;u])
fprintf('%g %g\n',t(u==min(u)),min(u))
fprintf('%g %g\n',t(u==max(u)),max(u))

%% 【16】 先选分支再开方
x = [-3 -2 -1 0 3 4 5];
a = x>=-2 & x<0;
b = x>=0 & x<=4;
q = NaN(size(x));
q(a) = x(a)+2;
q(b) = 4-x(b);
ok = q>=1;
y = NaN(size(x));
y(ok) = sqrt(q(ok)-1);
fprintf('%2d %d %d %3g %6.3f\n',[x;a;b;q;y])

%% 【17】 留出一笔读数再选模型
t = [0 2 4];
v = [11 7 5.2];
L = 3;
m = (v(2)-v(1))/(t(2)-t(1));
r = (v(2)-L)/(v(1)-L);
a = v(1)+m*t;
b = L+(v(1)-L)*r.^(t/2);
fprintf('%d %4.1f %2g %2g\n',[t;v;a;b])
disp(abs([a(3) b(3)]-v(3)))

%% 【18】 两个候选根
x = [(3-5)/2 (3+5)/2];
ok = x>0 & x-3>0;
e = NaN(size(x));
t = x(ok);
e(ok) = log(t)+log(t-3)-log(4);
fprintf('%2g %g %d %6.2g\n', ...
    [x;x.*(x-3);ok;e])

%% 【19】 有上界的曲线反求时刻
U = @(t) 12./(1+4*2.^(-t));
q = [2 2.4 8 12 13];
ok = q>=U(0) & q<12;
t = NaN(size(q));
t(ok) = log2(4*q(ok)./(12-q(ok)));
fprintf('%4g %d %3g %3g\n',[q;ok;t;U(t)])

%% 【20】 到界和首次超过门限
t = 0:0.5:5;
u = 12./(1+4*2.^(-t));
a = find(u>=8,1);
b = find(u>8,1);
j = b-1:b;
fprintf('%d %d\n',a,b)
fprintf('%d %.1f %.6f %d\n', ...
    [j;t(j);u(j);u(j)>8])
disp(isempty(find(u>12,1)))
