%% 【01】 只换中心值
x = [1.75 1.875 2 2.125 2.25];
u = 2*x-1;
u(x==2) = 6;
v = u;
v(x==2) = 3;
h = abs(x-2);
k = (0<h) & (h<0.25);
fprintf('%g %g %g %d\n',[x;u;v;k])
fprintf('%d\n',isequal(u(k),v(k)))

%% 【02】 中心未被采到
x = linspace(1,3,4);
y = 2*x-1;
k = x==2;
y(k) = 6;
fprintf('%.4f %.4f %d\n',[x;y;k])
fprintf('%d\n',any(k))

%% 【03】 先乘掩码还是先选位置
x = [0 1 2 1];
k = x~=1;
q = (x.^2-1)./(x-1);
bad = k.*q+2*(~k);
y = 2*ones(size(x));
t = x(k);
y(k) = (t.^2-1)./(t-1);
fprintf('%g %g %g %g\n',[x;q;bad;y])

%% 【04】 极点上另给有限值
x = [-0.5 -0.125 0 0.125 0.5];
q = 1./x.^2;
y = q;
y(x==0) = 2;
fprintf('%g %g %g\n',[x;q;y])

%% 【05】 负整数两边的台阶
x = [-1.25 -1 -0.75 -0.25 0 0.25];
p = floor(x);
q = fix(x);
fprintf('%g %g %g\n',[x;p;q])

%% 【06】 只在闭区间内开方
x = [-3 -2 -1 0 2 3];
k = (x>=-2) & (x<=2);
y = NaN(size(x));
t = x(k);
y(k) = sqrt(4-t.^2);
fprintf('%g %d %.5g\n',[x;k;y])

%% 【07】 保留原分母再除
x = [-2 0 1 2];
p = x.^2+2*x+3;
q = 2-x;
k = q~=0;
y = NaN(size(x));
y(k) = p(k)./q(k);
fprintf('%g %g %g %g\n',[x;p;q;y])

%% 【08】 接点归右支
x = [0.75 1 1.25];
k = x<1;
a = 2*x+1;
b = a;
a(~k) = 5-x(~k);
b(~k) = 4-x(~k);
fprintf('%g %d %g %g\n',[x;k;a;b])

%% 【09】 从角度本身识别禁点
a = [-90 -45 0 45 90 135];
k = mod(a-90,180)==0;
q = tan(a*pi/180);
y = NaN(size(a));
y(~k) = q(~k);
fprintf('%g %d %.4g %.4g\n',[a;k;q;y])

%% 【10】 对数与分母的共同限制
x = [-2 0 1 2 4];
p = x>0;
q = x~=2;
k = p & q;
y = NaN(size(x));
t = x(k);
y(k) = (log(t)+atan(t))./(t-2);
fprintf('%g %d %d %.6f\n',[x;p;q;y])

%% 【11】 内层的极限与取值
x = [0.25 1 2.25];
u = (sqrt(x)-1)./(x-1);
v = 1./(sqrt(x)+1);
y = asin(u);
z = asin(v);
fprintf('%g %.5g %.5g %.5g\n',[x;u;y;z])

%% 【12】 跨过外层的实数边界
x = [-0.25 0 0.25];
u = -x.^2;
k = u>=0;
y = NaN(size(x));
y(k) = sqrt(u(k));
fprintf('%g %g %d %g\n',[x;u;k;y])

%% 【13】 内层跳跃而平方相接
x = [-1 -0.25 0 0.25 1];
u = ones(size(x));
u(x<0) = -1;
y = u.^2;
fprintf('%g %g %g\n',[x;u;y])

%% 【14】 两条带边是否确有交点
f = @(x) x.^3-6*x+8;
a = [0.7 1];
b = [1 1.3];
L = [3.5 2.5];
u = f(a)-L;
v = f(b)-L;
t = [a;b;L;u;v];
fprintf('%g %g %g %.3f %.3f\n',t)

%% 【15】 同样变号却没有零点
x = [-1 -0.25 0 0.25 1];
u = ones(size(x));
u(x<0) = -1;
v = NaN(size(x));
k = x~=0;
v(k) = 1./x(k);
fprintf('%g %g %g %g\n',[x;x;u;v])

%% 【16】 每一轮只保留一半
g = @(t) t.^2-2;
a = 1; b = 2;
for j = 1:5
    c = a+(b-a)/2;
    e = g(c);
    if e==0
        a = c; b = c;
    elseif e<0
        a = c;
    else
        b = c;
    end
    fprintf('%d %g %.2g %g %g\n',j,c,e,a,b)
end

%% 【17】 解方程后回到电压
V = @(t) 1+t.^2;
g = @(t) V(t)-3;
[r,e,flag] = fzero(g,[1 2]);
u = V(r);
fprintf('%.9f %.3g %d\n',r,e,flag)
fprintf('%.9f %.3g\n',u,u-3)

%% 【18】 区间和小数舍入
t = [1.4141 1.4146 1.4142 1.4143];
g = t.^2-2;
fprintf('%.4f %.7f %.3f\n',[t;g;t])

%% 【19】 小残差也能离根很远
s = [1 1e-9];
t = [1.8 1.8];
e = s.*(t-1);
h = abs(t-1);
fprintf('%g %g %g %g\n',[s;t;abs(e);h])

%% 【20】 整点采样会漏掉改值
x = [1 2 3 4 2.5];
u = 2*x;
v = u;
v(x==2.5) = 8;
k = u==v;
fprintf('%g %g %g %d\n',[x;u;v;k])

%% 【21】 重复采到分界点
x = [1 2 3 5 2 6];
u = 3*ones(size(x));
u(x<=2) = 1;
u(x==5) = 5;
v = 3*ones(size(x));
v(x<2) = 1;
v(x==5) = 5;
fprintf('%g %g %g\n',[x;u;v])

%% 【22】 采样率切换时刻
t = [1.9 2 4 7 8.9 9 10];
a = (2<=t) & (t<4);
b = (7<=t) & (t<9);
k = a | b;
s = ones(size(t));
s(k) = 4;
fprintf('%g %d %g\n',[t;k;s])

%% 【23】 分子与分母各自为零
x = [-2 -1 0 1];
u = x.^2-1;
v = x+2;
k = v~=0;
y = NaN(size(x));
y(k) = u(k)./v(k);
fprintf('%g %g %g %d %g\n',[x;u;v;k;y])

%% 【24】 立方根的实数取法
x = [1 2 3 6];
u = x.^2-5*x-2;
v = nthroot(u,3);
w = v.^3;
fprintf('%g %g %.6f %g\n',[x;u;v;w])

%% 【25】 闭端点从哪一侧靠近
x = [1.75 2 2.015625 2.0625 2.25];
k = x>=2;
u = x(k);
y = NaN(size(x));
y(k) = u-sqrt(u-2);
fprintf('%.6f %d %.6f\n',[x;k;y])

%% 【26】 开区间与算式的许可范围
x = [3 3.5 3.75 4 5];
v = x-4;
k = v~=0;
m = x<4;
y = NaN(size(x));
y(m) = (3*x(m)+2)./v(m);
fprintf('%g %d %d %g\n',[x;k;m;y])

%% 【27】 分段定义优先于约分式
x = [1 2 3];
u = (x.^2-x-2)./(x.^2-4);
v = (x+1)./(x+2);
y = v;
y(x==2) = 2;
fprintf('%g %g %g %g\n',[x;u;v;y])

%% 【28】 区分两个分母零点
x = [-5 -4 4 5 6];
v = x.^2-25;
k = v~=0;
y = NaN(size(x));
y(k) = (x(k)-5)./v(k);
z = y;
z(x==5) = 1/10;
fprintf('%g %d %g %g\n',[x;k;y;z])

%% 【29】 原商与补点值逐项对照
x = [-4 -4.5 -3.5 -4];
u = 2*x.^2+7*x-4;
v = x+4;
y = u./v;
z = y;
z(x==-4) = -9;
r = 2*x-1;
fprintf('%g %g %g %g\n',[x;y;z;r])

%% 【30】 用原分母检查约分结果
x = [-3 -2 2 3];
d = x.^2+x-6;
k = d~=0;
y = (x-2)./d;
z = 1./(x+3);
t = [x;d;k;y;z];
fprintf('%g %g %d %g %g\n',t)

%% 【31】 只筛掉平方根不允许的输入
u = [-2 -1 7 8];
k = u>=-1;
v = u(k);
y = NaN(size(u));
y(k) = sqrt(v+1)+nthroot(v-7,3);
fprintf('%g %d %g\n',[u;k;y])

%% 【32】 区分函数定义域和浮点范围
t = [0 1e200];
s = t.^2;
v = exp(-s);
y = v.*log(4+s);
fprintf('%g %g %g %g\n',[t;s;v;y])

%% 【33】 分两次筛选根号里的商
x = [-3 -1 0 2 3 4];
k = x~=-1;
r = NaN(size(x));
r(k) = (x(k)-3)./(x(k)+1);
m = k & (r>=0);
y = NaN(size(x));
y(m) = sqrt(r(m));
t = [x;k;r;m;y];
fprintf('%g %d %g %d %g\n',t)

%% 【34】 从指数值反查横坐标
b = [1 2 3];
t = log(b);
u = b-2;
y = acos(u);
fprintf('%.6f %g %.6f\n',[t;u;y])

%% 【35】 追踪对数的实际输入
x = [1.5 2 2.5];
u = (x+10)./(x.^2-1);
y = log(u);
fprintf('%g %.6f %.6f\n',[x;u;y])

%% 【36】 相减前保留两边的计算结果
a = pi/6;
u = sin(a);
v = cos(2*a);
fprintf('%.6f\n',[u v])
fprintf('%.3e\n',u-v)

%% 【37】 同一切换电压下的两档限流值
u = [0 2.49 2.5 2.51];
k = u>=2.5;
v = 2*u;
w = v;
v(k) = 5;
w(k) = 4.8;
t = [u;k;v;w];
fprintf('%.2f %d %.2f %.2f\n',t)

%% 【38】 由两处接合条件求参数
A = [2 1;4 1];
v = [4;10];
p = A\v;
x = [2;4];
y = p(1)*x+p(2);
fprintf('%g %g\n',p)
fprintf('%g %g %g\n',[x y v].')

%% 【39】 最终数值相同仍要查输入
x = [-2 -1 0 1];
k = x~=-1;
g = @(x) 1+1./(x+1).^2;
f = @(u) 1./(u-1);
u = g(x);
v = f(u);
y = (x+1).^2;
t = [x;k;u;v;y];
fprintf('%g %d %g %g %g\n',t)

%% 【40】 补一个点还要保留另一个禁点
x = [-1 1.5 2 2.5];
v = x.^2-x-2;
y = (x.^2-4)./v;
z = (x+2)./(x+1);
fprintf('%g %.7g %.7g\n',[x;y;z])

%% 【41】 开区间内还有一个根吗
x = [0 pi/6 pi/2];
y = sin(x)-0.75*x;
fprintf('%.7f %.7f\n',[x;y])

%% 【42】 从百分位网格中选出相邻两点
x = (100:200)/100;
y = x.^3-sqrt(x)-1;
k = find(y(1:end-1)<0 & y(2:end)>0,1);
assert(~isempty(k))
j = [k k+1];
fprintf('%.2f %.7f\n',[x(j);y(j)])

%% 【43】 先定位再检查百分位
x = [1.60 1.64 1.65 1.70];
y = log2(x)+2*x-4;
fprintf('%.2f %.7f\n',[x;y])

%% 【44】 从舍入分界向右找根
f = @(x) atan(x-1)+x-1.021;
x = [1.0105 1.0106];
y = f(x);
r = fzero(f,x);
fprintf('%.4f %.8g\n',[x;y])
fprintf('%.9f %.3f\n',r,r)

%% 【45】 先筛掉中心再取倒数
x = [-0.25 -0.1 0 0.1 0.25];
k = x~=0;
u = x(k);
y = zeros(size(x));
y(k) = u.^2.*sin(1./u);
ok = abs(y)<=x.^2;
fprintf('%g %.7g %d\n',[x;y;ok])

%% 【46】 去分母后回到原方程
a = 2; b = 1;
x = [1 1.5 (a+3*b)/(a+b) 2 3];
y = a*(x-1)+b*(x-3);
k = (x~=1) & (x~=3);
u = x(k);
z = NaN(size(x));
z(k) = a./(u-3)+b./(u-1);
fprintf('%.6f %g %.5g\n',[x;y;z])

%% 【47】 两次行程在同一相对时刻的位置
t = 0:2:8;
a = [0 18 55 90 120];
b = [120 106 67 23 0];
d = a-b;
fprintf('%g %g %g %g\n',[t;a;b;d])
w = -d(3)/(d(4)-d(3));
s = t(3)+w*(t(4)-t(3));
p = a(3)+w*(a(4)-a(3));
fprintf('%.6f %.6f\n',s,p)
