%% 【01】 U01　三次式在负数处的切线
f = @(x) x.^3-2*x.^2+4;
a = -1;
b = f(a);
m = 3*a^2-4*a;
L = @(x) b+m*(x-a);
q = -0.9;
fprintf('b = %.1f   m = %.1f\n',b,m)
fprintf('L = %.3f\n',L(q))
fprintf('f = %.3f\n',f(q))

%% 【02】 U02　衰减曲线的初始斜率
f = @(x) exp(-2*x);
a = 0;
m = -2*f(a);
L = @(x) f(a)+m*(x-a);
q = [0 0.05 0.6];
fprintf('   x       L         f\n')
fprintf('%5.2f %8.4f %9.4f\n',[q;L(q);f(q)])

%% 【03】 U03　负基点的实立方根
a = -27;
b = nthroot(a,3);
m = 1/(3*b^2);
L = @(x) b+m*(x-a);
q = -26;
fprintf('b = %.1f   m = %.6f\n',b,m)
fprintf('L = %.6f\n',L(q))
fprintf('f = %.6f\n',nthroot(q,3))
w = a^(1/3);
z = complex(1,0);
fprintf('isreal    imag\n')
fprintf('%6d %9.6f\n',isreal(w),imag(w))
fprintf('%6d %9.6f\n',isreal(z),imag(z))

%% 【04】 U04　三倍角与切线斜率
a = pi/9;
b = sin(3*a);
m = 3*cos(3*a);
h = pi/180;
L = b+m*h;
bad = b+cos(3*a)*h;
fprintf('b = %.6f   m = %.2f\n',b,m)
fprintf('L = %.6f\n',L)
fprintf('bad = %.6f\n',bad)
fprintf('f = %.6f\n',sin(3*(a+h)))

%% 【05】 U05　平方根的高估量
v = [3.6 3.96];
x = 4-v;
y = sqrt(v);
L = 2-x/4;
err = L-y;
fprintf('   x        L        L-f\n')
fprintf('%5.2f %8.5f %10.7f\n',[x;L;err])

%% 【06】 U06　实立方根的两侧估值
v = [6.8 9.2];
x = v-8;
y = nthroot(v,3);
L = 2+x/12;
err = L-y;
fprintf('   x        L        L-f\n')
fprintf('%5.2f %8.5f %10.7f\n',[x;L;err])

%% 【07】 U07　反正切的对称区间
e = @(x) 2*x-atan(2*x);
tol = 0.1;
r = fzero(@(x) e(x)-tol,[0 1]);
b = [-r r];
fprintf('         x          L-f\n')
fprintf('%11.8f %+12.8f\n',[b;e(b)])
fprintf('outside = %d\n',e(r+1e-5)>tol)

%% 【08】 U08　负幂式的两段解
e = @(x) 1-2*x-1./(1+x).^2;
g = @(x) abs(e(x))-0.1;
s = [-2 -1.5;-1.5 -1.2;-0.5 0;0 1];
b = zeros(1,4);
for k = 1:4
    b(k) = fzero(g,s(k,:));
end
fprintf('         x          L-f\n')
fprintf('%11.8f %+12.8f\n',[b;e(b)])
fprintf('residual ok = %d\n',all(abs(g(b))<1e-12))

%% 【09】 U09　四次根号的左端点
e = @(x) 1+x-(1+4*x).^0.25;
g = @(x) e(x)-0.1;
lo = fzero(g,[-0.25 0]);
hi = fzero(g,[0 1]);
q = [-0.25 lo 0 hi];
fprintf('         x          L-f\n')
fprintf('%11.8f %+12.8f\n',[q;e(q)])

%% 【10】 U10　指数分式的误差界
f = @(x) 2./(1+exp(2*x));
e = @(x) 1-x-f(x);
r = fzero(@(x) e(x)+0.1,[0 1]);
q = [-r 0 r];
fprintf('         x          L-f\n')
fprintf('%11.8f %+12.8f\n',[q;e(q)])
fprintf('outside = %d\n',abs(e(r+1e-5))>0.1)

%% 【11】 U11　指数函数与负增量
x = 0;
dx = [-0.02 0.02];
m = -3*exp(-3*x);
dy = m*dx;
fprintf('m = %.1f\n',m)
fprintf('    dx      dy\n')
fprintf('%+6.2f  %+6.2f\n',[dx;dy])

%% 【12】 U12　半圆的端点
t = [0 2 3];
dt = -0.1;
ok = abs(t)<3;
dy = nan(size(t));
u = t(ok);
dy(ok) = -u./sqrt(9-u.^2)*dt;
fprintf(' t   ok        dy\n')
fprintf('%2d %4d %9.5f\n',[t;ok;dy])

%% 【13】 U13　分式中的消项
u = [0 0.5];
du = 0.04;
top = -(1+2*u)-2*(2-u);
dy = top./(1+2*u).^2*du;
fprintf('   u    top       dy\n')
fprintf('%4.1f %6.1f %8.4f\n',[u;top;dy])

%% 【14】 U14　角度平方与余弦的乘积
theta = pi/6;
dtheta = pi/180;
p = 2*theta*cos(3*theta);
q = -3*theta^2*sin(3*theta);
dy = (p+q)*dtheta;
fprintf('p = %.6f   q = %.6f\n',p,q)
fprintf('dy = %+.7f\n',dy)
fprintf('one radian = %+.7f\n',p+q)

%% 【15】 U15　倒数的零微分
x = -1;
dx = 0.1;
g = @(x) x.^2+2*x;
dy = -(2*x+2)*dx/g(x)^2;
delta = 1/g(x+dx)-1/g(x);
fprintf('den = %.2f %.2f\n',g(x),g(x+dx))
fprintf('zero dy = %d\n',dy==0)
fprintf('change = %+.6f\n',delta)

%% 【16】 U16　根号下的半角公式
h = [-0.01 -0.001 0.001 0.01];
f = @(x) sqrt(2)*abs(sin(x/2));
slope = (f(h)-f(0))./h;
fprintf('     h        slope\n')
fprintf('%+7.3f %+12.7f\n',[h;slope])
central = (f(0.01)-f(-0.01))/0.02;
fprintf('central = %.1f\n',central)

%% 【17】 U17　取对数前的实数条件
t = [0 pi/4 pi];
dt = 0.01;
ok = cos(t)>0;
dy = nan(size(t));
dy(ok) = -tan(t(ok))*dt;
dy(dy==0) = 0;
fprintf('theta_rad   ok        dy\n')
fprintf('%9.4f %4d %9.5f\n',[t;ok;dy])
fprintf('real log = %d\n',isreal(log(cos(pi))))

%% 【18】 U18　指数分式的有限结果
x = [-1 0 1 360];
dx = 0.1;
p = exp(2*x);
bad = 2*p./(1+p).^2*dx;
q = exp(-2*abs(x));
dy = 2*q./(1+q).^2*dx;
fprintf('   x       direct       dy\n')
fprintf('%4d %12.4e %12.4e\n',[x;bad;dy])
