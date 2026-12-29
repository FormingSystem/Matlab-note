%% 【01】 截距与两种误差算法
r = [2.4 0.4 0.04 1e-9];
v = 4*(1+sqrt(1-(r/4).^2));
e = abs(v-8);
b = r.^2./(4+sqrt(16-r.^2));
fprintf('%g %.7g %.3g %.3g\n',[r;v;e;b])

%% 【02】 给原表补一笔
r = [2.4 0.4 0.04 1e-9 0.3];
d = 0.4; tol = 0.01;
b = r.^2./(4+sqrt(16-r.^2));
take = (r>0) & (r<d);
bad = take & (b>=tol);
fprintf('%g %d %.6g %d\n',[r;take;b;bad])

%% 【03】 另给直线上的一个点值
x = [1.75 1.875 2 2.125 2.25];
y = 2*x-1;
y(x==2) = 6;
h = abs(x-2);
e = abs(y-3);
fprintf('%g %g %g %g\n',[x;y;h;e])

%% 【04】 把三档要求换成半径
tol = [1 0.5 0.125];
d = tol/2;
x = 2+d/2;
e = abs((2*x-1)-3);
fprintf('%g %g %g\n',[tol;d;e])

%% 【05】 逐点筛选再作整体判断
x = [1.75 1.875 2 2.125 2.25];
a = 2; L = 3; d = 0.25; tol = 0.5;
h = abs(x-a);
take = (0<h) & (h<d);
z = x(take);
err = abs((2*z-1)-L);
ok = ~isempty(z) && all(err<tol);
fprintf('%d ',take); fprintf('\n')
fprintf('%g %g\n',[z;err])
fprintf('%d %d\n',numel(z),ok)

%% 【06】 只换输入条件
x = [1.75 1.875 2 2.125 2.25];
y = 2*x-1; y(x==2) = 6;
h = abs(x-2);
m = [(h>0)&(h<0.125); h<0.25; ...
     (h>0)&(h<=0.25); (h>0)&(h<0.25)];
for k = 1:4
    e = abs(y(m(k,:))-3);
    p = all(e<0.5);
    fprintf('%d %d %d\n',numel(e),p, ...
        ~isempty(e) && p)
end

%% 【07】 两条水平线的局部交点
f = @(x) x.^3-6*x+8;
u = fzero(@(x) f(x)-3.5,[0.7 1]);
v = fzero(@(x) f(x)-2.5,[1 1.3]);
x = [u v];
h = abs(x-1);
fprintf('%.7f %.7f %.2f\n',[x;h;f(x)-3])
fprintf('%.7f\n',min(h))

%% 【08】 比较两个候选半径
h = [0.14 0.15 0.2];
f = @(x) x.^3-6*x+8;
u = abs(f(1-h)-3);
v = abs(f(1+h)-3);
fprintf('%.2f %.6f %.6f\n',[h;u;v])

%% 【09】 斜率为负的直线
x = [0.5 0.75 1 1.25 1.5];
d = 1.5/3;
y = 7-3*x;
h = abs(x-1);
m = (0<h) & (h<d);
p = abs(y-4)<1.5;
fprintf('%g %g %d %d\n',[x;y;m;p])

%% 【10】 平方的两个限制
tol = [0.5 5 15];
raw = tol/5;
d = min(1,raw);
fprintf('%g %g %g\n',[tol;raw;d])
x = 4.5;
fprintf('%g %g\n',abs(x-2),abs(x^2-4))

%% 【11】 同一组横坐标分成左右两侧
x = [1.875 2-1e-17 2 2+1e-17 ...
     2.125 2.25];
a = 2; tol = 0.5; d = tol^2;
u = x-a;
left = (-d<u) & (u<0);
right = (0<u) & (u<d);
fprintf('%.17g %d %d\n',[x;left;right])
z = x(right);
fprintf('%.8f\n',sqrt(z-a))

%% 【12】 两项误差同向
tol = 1;
d = min(tol/2,tol/4);
h = [0.125 0.25 0.375];
x = 1+h; r = abs(x-1);
u = x+2;
v = 2*x-1;
e = abs((u+v)-4);
t = [h;abs(u-3);abs(v-1);e;(0<r) & (r<d)];
fprintf('%g %g %g %g %d\n',t)

%% 【13】 提高正门槛
M = [4 16 64];
d = 1./sqrt(M);
f = @(x) 1./x.^2;
fprintf('%g %g %g %g\n',[M;d;f(d/2);f(d)])

%% 【14】 负门槛和中心点
x = [-0.5 -0.25 0 0.25 0.5];
N = -4;
d = 1/sqrt(-N);
m = (0<abs(x)) & (abs(x)<d);
y = -1./x.^2;
fprintf('%g %g %d %d\n',[x;y;m;y<N])

%% 【15】 对数值表作一次反查
tol = [0.01 1 4];
p = tol;
q = sqrt(tol);
d = min(p,q);
fprintf('%g %g %g %g\n',[tol;p;q;d])

%% 【16】 折线的右半边是否漏检
x = [1.5 2 2.25 2.5];
y = x+max(x-2,0);
y(x==2) = 4;
d = 0.75;
old = x>2-d & x<2;
ok = abs(x-2)>0 & abs(x-2)<d;
bad = ok & abs(y-2)>=1;
r = [x;y;old;ok;bad];
fprintf('%.2f %.2f %d %d %d\n',r)

%% 【17】 根号外的误差折回横轴
b = [1.5 2.5];
x = b.^2;
d = abs(x-4);
fprintf('%.2f %.2f %.2f\n',[b;x;d])

%% 【18】 平方曲线的两侧余量
b = [3 5];
x = sqrt(b);
d = abs(x-2);
fprintf('%d %.6f %.6f\n',[b;x;d])

%% 【19】 指数商在很小的偏移处
x = [-0.1 0.1 1e-18];
a = (exp(2*x)-1)./(exp(x)-1);
b = expm1(2*x)./expm1(x);
fprintf('%g %.8f %.8f\n',[x;a;b])

%% 【20】 焊盘半径的两侧余量
b = [0.96 1.04];
r = sqrt(b);
d = abs(r-1);
fprintf('%.7f %.7f\n',[r;d])
u = 1.02;
fprintf('%.6f\n',pi*abs(u^2-1))

%% 【21】 同样的功率变化量
u = [-50 -49 49 50];
p = 6+u/1000;
T = 20+4*p+p.^2;
v = T-80;
inside = abs(v)<0.8;
fprintf('%d %.4f %d\n',[u;v;inside])

%% 【22】 误差缩小十倍
tol = [0.5 0.05];
d = tol/8;
fprintf('%.2f %.5f\n',[tol;d])

%% 【23】 逐行配对三个容差
tol = [0.3 0.06 0.003];
d = tol/3;
x = 1+d/2;
e = abs(3*x+2-5);
r = [tol;d;x;e];
fprintf('%.3f %.3f %.4f %.4f\n',r)

%% 【24】 负斜率交换两条带边
x = [5.5 5.75 6.25 6.5];
y = 5-x/2;
u = abs(x-6)<0.5;
v = abs(y-2)<0.25;
fprintf('%.2f %.3f %d %d\n',[x;y;u;v])

%% 【25】 固定半径再缩小容差
x = [-8.75 -7.25];
e = abs(x/4+7-5);
u = e<0.25;
v = e<0.125;
fprintf('%.2f %.4f %d %d\n',[x;e;u;v])

%% 【26】 孔点与补点分开算
x = [1.875 2 2.125];
y = (x.^2+x-6)./(x-2);
u = x+3;
fprintf('%g %g %g\n',[x;y;u])

%% 【27】 先筛出右侧再开四次根
x = [0.5 1 1+1/256 1+1/16];
k = x>1 & x<1+0.5^4;
u = x(k);
y = (u-1).^(1/4);
fprintf('%d %d %d %d\n',k)
fprintf('%.8f %g\n',[u;y])

%% 【28】 修复链式比较后再追加一个点
x = [-2 -1.5 -2.5 0 -3];
t = abs(x+2);
d = 13/12;
old = (0<t)<d;
k = (0<t) & (t<d);
e = abs(x.^3+8);
bad = k & (e>=13);
fprintf('%g %d %d %g %d\n',[x;old;k;e;bad])

%% 【29】 两种算法求同一半径
u = [1 0.01 1e-16];
v = sqrt(4+u);
d = v-2;
s = u./(v+2);
fprintf('%g %.9g %.9g\n',[u;d;s])

%% 【30】 用右侧交点检验图估半径
E = @(h) h.*(h.^2+3*h+5);
b = 0.5;
d = fzero(@(h) E(h)-b,[0 b/5]);
z = [0.09 d 0.0945];
fprintf('%.9f %.7f %.7f\n',[z;-E(-z);E(z)])

%% 【31】 倒数在两侧的误差
x = [-1.5 -0.5];
v = abs(x-2);
e = abs(1./(x-2)+1/3);
fprintf('%g %g %.7f\n',[x;v;e])

%% 【32】 比较较大和较小的半径
x = [-0.5 -0.125 0.125 0.5];
y = x;
y(x>0) = 4*x(x>0);
t = abs(x);
k = (0<t) & (abs(y)>=1);
p = k & t<max(1,1/4);
q = k & t<min(1,1/4);
fprintf('%g %g %d %d\n',[x;y;p;q])

%% 【33】 区间端点和输出等号
x = [1.75 1.875 2.125 2.25];
t = abs(x-2);
k = (0<t) & (t<1/4);
y = 9./t.^4;
p = y>2304;
fprintf('%g %g %d %d\n',[x;y;k;p])

%% 【34】 正半径在机器上舍入成零
b = [-4 -40 -800];
d = exp(b)/2;
fprintf('%g %.7g %d\n',[b;d;d>0])
