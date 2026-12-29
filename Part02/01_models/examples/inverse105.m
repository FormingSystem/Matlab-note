%% 【01】 倒过来读上一节的表
x = -2:2;
f = @(b,x) b.^x-b.^(-x);
u = f(2,x); v = f(0.5,x); w = f(1,x);
fprintf('%2d %6g %6g %g\n',[x;u;v;w])
k = find(u == 1.5);
fprintf('%d %d\n',k,x(k))
fprintf('%d %d\n',nnz(w == 0),nnz(u == 2))

%% 【02】 查全候选再数不同输入
t = [0 1 1 2 3];
v = [4 3 3 2 3];
k = find(v == 3);
fprintf('%d %d\n',[k;t(k)])
fprintf('%g %g\n',unique(t(k)))
first = find(v == 3,1);
fprintf('%d %d\n',first,isempty(find(v == 5,1)))

%% 【03】 同一高度能找回几个输入
x = -2:2;
p = x.^3; q = x.^2;
fprintf('%2d %3d %2d\n',[x;p;q])
fprintf('%d\n',x(p == 1))
fprintf('%d %d\n',x(q == 1))

%% 【04】 撤销平移与立方
f = @(x) x.^3+1;
g = @(y) nthroot(y-1,3);
x = [-2 -1 0 2];
fprintf('%2d %3d %3g\n',[x;f(x);g(f(x))])
y = [-7 1 28];
fprintf('%2d %3g %3g\n',[y;g(y);f(g(y))])

%% 【05】 同一个平方的两条分支
x = [-3 0 3];
y = x.^2;
fprintf('%2g %g %2g %3g\n',[x;y;sqrt(y);-sqrt(y)])
q = [0 4 9];
fprintf('%g %g %g\n',[q;sqrt(q).^2;(-sqrt(q)).^2])

%% 【06】 交换坐标前先检查范围
u = [-1 0 1 2 3];
ok = u >= 0;
x = NaN(size(u));
x(ok) = u(ok).^2-2;
back = sqrt(x+2);
fprintf('%2g %d %4g %4g\n',[u;ok;x;back])

%% 【07】 由幂值反求指数
x = [0.25 1 8 100];
u = log2(x);
v = log10(x);
fprintf('%5g %8.4f %8.4f\n',[x;u;v])
fprintf('%.2g %.2g\n',max(abs(2.^u-x)), ...
    max(abs(10.^v-x)))

%% 【08】 一个输出与两个输出
x = [0 0.5 1 6 8 -8];
p = log2(x);
[F,E] = log2(x);
r = F.*2.^E;
fprintf('%4g %6.3f %5.2f %2d %4g\n', ...
    [x;real(p);F;E;r])
fprintf('%.6f\n',imag(p(end)))

%% 【09】 实数对数保留原位置
x = [-2 0 0.5 1 8 NaN Inf];
z = log2(x);
ok = isfinite(x) & x > 0;
y = NaN(size(x));
y(ok) = log2(x(ok));
fprintf('%4g %5g %5.2f %4g\n',[x;real(z);imag(z);y])

%% 【10】 乘积、商与幂的对数
a = 8; b = 4; r = -0.5;
u = [log2(a*b) log2(a/b) log2(b^r)];
v = [log2(a)+log2(b) log2(a)-log2(b) r*log2(b)];
fprintf('%g %g\n',[u;v])
fprintf('%.6f %g\n',log2(a+b),log2(a)+log2(b))

%% 【11】 自然对数与指数互相还原
x = [0.5 1 2 4];
u = log(x);
fprintf('%3g %9.5f %6g\n',[x;u;exp(u)])
t = [-2 0 3];
fprintf('%2g %9.5f %3g\n',[t;exp(t);log(exp(t))])

%% 【12】 解两种方程再代回
x = exp(2)/3;
y = (4-log(12))/2;
fprintf('%.7f %.7f\n',x,log(3*x))
fprintf('%.7f %.7f\n',y,exp(4-2*y))
a = [0.25 4 9]; r = 0.5;
fprintf('%g %g %g\n',[a;a.^r;exp(r*log(a))])

%% 【13】 展开时保留负输入
x = [-3 -1 0 1 2];
ok = x > -2 & x ~= 0;
a = NaN(size(x)); b = a;
t = x(ok);
a(ok) = log(t.^2./(t+2));
b(ok) = 2*log(abs(t))-log(t+2);
fprintf('%2g %d %9.5f %9.5f\n',[x;ok;a;b])
wrong = 2*log(t(1))-log(t(1)+2);
fprintf('%.5f %.5f\n',real(wrong),imag(wrong))

%% 【14】 一行一对地换底
b = [2;0.5;1;0;-2;3];
x = [8 8 8 8 8 -1];
assert(numel(b) == numel(x))
x = x(:);
ok = isfinite(b) & b > 0 & b ~= 1;
ok = ok & isfinite(x) & x > 0;
y = NaN(size(b));
y(ok) = log(x(ok))./log(b(ok));
fprintf('%3g %2g %d %4g\n',[b x ok y].')
fprintf('%.6f\n',log(7)/log(3))

%% 【15】 先加一会丢掉什么
u = [1e-8 1e-16 1e-20];
a = log(1+u);
b = log1p(u);
fprintf('%.0e %10.4g %10.4g\n',[u;a;b])
p = 1e200;
fprintf('%g %g\n',log(p*p),log(p)+log(p))

%% 【16】 把边界放回采样网格
c = log(1000);
x = (0:75)/10;
k = find(exp(x) > 1000,1);
j = k-1:k;
fprintf('%.9f %.5f\n',c,exp(c))
fprintf('%d %.1f %.4f\n',[j;x(j);exp(x(j))])
u = [0 0.125 0.25 0.5];
v = log(u)/log(0.5);
hit = (u>0) & (v>2);
fprintf('%.3f %g %d %d\n',[u;v;v>2;hit])

%% 【17】 从两笔电压反求时间常数
t = [0 2]; v = [10 4]; L = 2;
d = v-L;
tau = -(t(2)-t(1))/log(d(2)/d(1));
A = d(1)*exp(t(1)/tau);
V = @(t) L+A*exp(-t/tau);
fprintf('%.7f %g\n',tau,A)
fprintf('%g %.5f\n',[t;V(t)])
q = [11 10 6 4 2 1];
ok = q > L & q <= L+A;
s = NaN(size(q));
s(ok) = -tau*log((q(ok)-L)/A);
fprintf('%4g %3g %3g %3g %3g %3g\n',[q;s].')

%% 【18】 恰好到界与严格低于
n = 0:8; t = n/2;
v = 2+8*0.5.^t;
a = find(v <= 4,1);
b = find(v < 4,1);
j = a:b;
fprintf('%d %.1f %.7f\n',[j;t(j);v(j)])

%% 【19】 从正弦值回到主值
a = [-90 -30 0 30 90 150 210];
u = sind(a);
b = asind(u);
fprintf('%4g %6.2f %5g\n',[a;u;b])

%% 【20】 反余弦与反向复合
a = [-60 0 60 180 300];
u = cosd(a);
b = acosd(u);
fprintf('%3g %5.2f %3g\n',[a;u;b])
fprintf('%.6f %.6f\n',asin(0.5),acos(0.5))

%% 【21】 从正弦求余弦
u = [-1 -0.6 0 0.6 1 1.01];
ok = isfinite(u) & abs(u) <= 1;
v = NaN(size(u)); w = v;
v(ok) = cos(asin(u(ok)));
w(ok) = sqrt(1-u(ok).^2);
fprintf('%5g %9.6f %9.6f\n',[u;v;w])
fprintf('%d\n',isreal(asin(1.01)))

%% 【22】 反正切的范围与复合
u = [-2 -1 0 1 2];
a = atan(u);
b = 1./sqrt(1+u.^2);
fprintf('%2g %8.4f %.5f %.5f\n',[u;a;cos(a);b])
fprintf('%g %g\n',atand(tand(135)),atand(tand(-45)))

%% 【23】 用两个分量恢复方向
X = [3 -3 0 -1 0 0];
Y = [4 -4 2 0 -1 0];
r = hypot(X,Y);
ok = r > 0 & isfinite(r);
a = NaN(size(r));
a(ok) = atan2d(Y(ok),X(ok));
b = mod(a,360);
fprintf('%2g %2g %2g %7.2f %7.2f\n',[X;Y;r;a;b])
fprintf('%.3f %.3f\n',atand(4/3),atand(-4/-3))

%% 【24】 三种反函数在负输入处
u = [-2 -1 1 2];
a = acscd(u); b = asecd(u); c = acotd(u);
fprintf('%2g %4g %4g %9.4f\n',[u;a;b;c])
fprintf('%g %g\n',acotd(0),acotd(-0.0))

%% 【25】 换成书中指定的角
u = [-2 -1 1 2];
a = acscd(u); b = asecd(u); c = acotd(u);
k = u < 0;
a(k) = 180-a(k);
b(k) = 360-b(k);
c(k) = 180+c(k);
fprintf('%2g %4g %4g %9.4f\n',[u;a;b;c])
err = [cscd(a)-u;secd(b)-u;cotd(c)-u];
fprintf('%.3g\n',max(abs(err),[],'all'))

%% 【26】 一项命中能说明什么
u = [1 2 4 7];
v = [3 5 6 5];
for q = [3 5 7]
    k = find(v == q);
    fprintf('%d %d\n',q,numel(k))
    for i = k(:).'
        fprintf('    %g\n',u(i))
    end
end

%% 【27】 限定平方的左支
f = @(x) (x-2).^2+1;
g = @(y) 2-sqrt(y-1);
y = [1 2 10];
fprintf('%2g %2g %2g\n',[y;g(y);f(g(y))])
x = [-1 2 5];
fprintf('%2g %2g\n',[x;g(f(x))])

%% 【28】 从图上的点求逆
x = [-2 -1 2];
y = sqrt(x+2);
fprintf('%2g %2g %2g\n',[y;x;y.^2-2])

%% 【29】 合并对数与多出的输入
x = [-3 -1 0 1 3];
p = x > 2;
q = x.^2-4 > 0;
a = NaN(size(x)); b = a;
a(p) = log(x(p)-2)+log(x(p)+2);
b(q) = log(x(q).^2-4);
fprintf('%2g %d %d %7.4f %7.4f\n',[x;p;q;a;b])

%% 【30】 换底与不等号
x = [0.01 1/16 0.25 1];
y = log(x)/log(0.25);
fprintf('%.5f %.6f %d\n',[x;y;y>=2])

%% 【31】 从原方程筛选解
x = roots([1 -1 -6]);
ok = x > 1;
y = NaN(size(x));
y(ok) = log(x(ok))+log(x(ok)-1);
fprintf('%g %d %.6f\n',[x ok y].')
fprintf('%.6f\n',log(6))

%% 【32】 在计算前移去大指数
x = [3 800];
a = log(exp(x)+1);
b = x+log1p(exp(-x));
fprintf('%3g %9.5f %9.5f\n',[x;a;b])

%% 【33】 充电达到九成的时刻
tau = 2;
hit = -tau*log1p(-0.9);
t = 0:0.5:8;
v = 5*(-expm1(-t/tau));
k = find(v >= 4.5,1);
j = k-1:k;
fprintf('%.6f %.6f\n',hit,5*(-expm1(-hit/tau)))
fprintf('%d %.1f %.6f\n',[j;t(j);v(j)])

%% 【34】 求行程中的全部角度
u = -0.5;
a = asind(u);
q = mod([a 180-a],360);
theta = unique(q);
fprintf('%g\n',a)
fprintf('%g %.2f\n',[theta;sind(theta)])

%% 【35】 余切给同值的两个角
u = [-1 0 1];
a = acotd(u); b = a;
b(u<0) = a(u<0)+180;
fprintf('%2d %4g %4g %2g %2g\n', ...
    [u;a;b;cotd(a);cotd(b)])

%% 【36】 把变换按相反次序撤销
f = @(x) 3*exp(x-1);
g = @(y) 1+log(y/3);
x = [-1 0 1 2];
fprintf('%2g %9.5f %5.2f\n',[x;f(x);g(f(x))])
y = [1 3 9];
fprintf('%g %8.4f %g\n',[y;g(y);f(g(y))])
