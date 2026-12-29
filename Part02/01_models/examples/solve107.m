%% 【01】 再查第七笔和第八笔
t = 0:0.5:5;
u = 12./(1+4*2.^(-t));
a = find(u>=8,1);
b = find(u>8,1);
j = [a b];
fprintf('%d %.1f %.6f\n',[j;t(j);u(j)])
fprintf('%d %d\n',numel(u),isempty(find(u>=12,1)))

%% 【02】 先查相邻的两次读数
W = @(t) 12*(1-exp(-t)./(1+t));
t = 0:0.5:2;
u = W(t);
d = u-8;
fprintf('%d %.1f %9.6f %9.6f\n', ...
    [1:numel(t);t;u;d])
fprintf('%d %d\n',sum(u==8),find(u>8,1))

%% 【03】 每轮保留含根的一半
F = @(t) 12*(1-exp(-t)./(1+t))-8;
a = 0; b = 2; tol = 0.01;
assert(F(a)<0 && F(b)>0)
while b-a>tol
    m = (a+b)/2; v = F(m);
    if v==0
        a = m; b = m;
    elseif v<0
        a = m;
    else
        b = m;
    end
end
fprintf('%.8f %+.7f\n',[a b;F(a) F(b)])
fprintf('%.8f %.8f\n',(a+b)/2,(b-a)/2)

%% 【04】 改变目标再检查区间
W = @(t) 12*(1-exp(-t)./(1+t));
q = [0 W(1) 12];
L = W(0)-q;
M = W(1)-q;
R = W(2)-q;
inside = L<0 & R>0;
fprintf('%.4f %d %d %d %d\n', ...
    [q;L==0;inside;M==0;R==0])

%% 【05】 对角线有实数值就够了吗
P = 28;
A = [48 49 50];
s = P/2;
d = sqrt(s^2-2*A);
D = s^2-4*A;
ok = s>0 & A>0 & D>=0;
fprintf('%g %.5f %2g %d\n',[A;d;D;ok])

%% 【06】 还原两边再量一次
P = 28;
A = [48 49 50];
s = P/2;
D = s^2-4*A;
ok = s>0 & A>0 & D>=0;
a = (s+sqrt(D(ok)))/2;
b = s-a;
fprintf('%g %g %g %g %g %.6f\n', ...
    [A(ok);a;b;2*(a+b);a.*b;hypot(a,b)])

%% 【07】 两端与中间三段
x = [0 0.5 1 2 3 3.5 4];
f = abs(x-1)+abs(x-3);
L = x<1;
M = x>=1 & x<3;
R = x>=3;
y = zeros(size(x));
y(L) = 4-2*x(L);
y(M) = 2;
y(R) = 2*x(R)-4;
fprintf('%.1f %d%d%d %g %g %d\n', ...
    [x;L;M;R;f;y;f<3])

%% 【08】 把门限降到平台
x = [0.5 1 2 3 3.5];
f = abs(x-1)+abs(x-3);
fprintf('%.1f %g %d %d %d %d\n', ...
    [x;f;f<3;f<=3;f<2;f<=2])

%% 【09】 第零轮与三次并联
F = @(r) 2*r./(2+r);
x = 6;
r = x;
for n = 0:3
    if n>0
        r = F(r);
    end
    p = 2*x/(2+n*x);
    fprintf('%d %.6f %.6f\n',n,r,p)
end

%% 【10】 保留每轮的禁值
x = [-2 -1 0 6];
r = x;
ok = true(size(x));
for n = 1:2
    ok = ok & (r~=-2);
    r(~ok) = NaN;
    r(ok) = 2*r(ok)./(2+r(ok));
    fprintf('%d %g %g %g %.3f\n',n,r)
end
p = x./(1+x);
fprintf('%g %g %g %.3f\n',p)

%% 【11】 从周长和对角线还原矩形
s = 34/2;
d = [13 12 17];
A = (s^2-d.^2)/2;
D = s^2-4*A;
ok = A>0 & D>=0;
fprintf('%g %.1f %g %d\n',[d;A;D;ok])
a = (s+sqrt(D(ok)))/2;
b = s-a;
fprintf('%g %g %g %g\n',[a;b;2*(a+b);hypot(a,b)])

%% 【12】 先解外层再验原式
u = 2+[-1 1];
x = sort([1-u 1+u]);
f = abs(abs(x-1)-2);
fprintf('%g %g %g\n',[x;abs(x-1);f])
v = 2+[-3 3];
disp(v(v>=0))

%% 【13】 检查边框与相邻点
x = [2 2 2.1 0 0];
y = [1 -1 1 1 1.1];
m = max(abs(x),2*abs(y));
in = abs(x)<=2 & abs(y)<=1;
fprintf('%4.1f %4.1f %.1f %d %d\n', ...
    [x;y;m;m<=2;in])

%% 【14】 先筛对数的真数
x = [-2 -1 0 0.5 1 2 3];
z = x.*(x-1);
in = z>0;
ok = false(size(x));
ok(in) = log(z(in))<=log(2);
fprintf('%4.1f %5.2f %d %d\n',[x;z;in;ok])

%% 【15】 端点多算一次会怎样
a = 30:30:360;
u = sind(a);
p = u(1:6)+u(7:12);
v = sind(30:30:390);
fprintf('%d %.6g\n',numel(u),sum(u))
fprintf('%d %.6g\n',numel(v),sum(v))
fprintf('%.6g\n',max(abs(p)))

%% 【16】 等路程与等时间
v = [30 60];
s = [60 60];
t = s./v;
fprintf('%g %g %g\n',[v;s;t])
fprintf('%g %g\n',sum(s)/sum(t),mean(v))
h = [1 1];
fprintf('%g %g\n',sum(v.*h),sum(v.*h)/sum(h))

%% 【17】 先相加还是先平方
f = @(x) x.^2;
g = @(x) x;
h = @(x) x+1;
x = [-1 0 1 2];
L = f(g(x)+h(x));
R = f(g(x))+f(h(x));
fprintf('%2g %g %g %g\n',[x;L;R;L-R])

%% 【18】 从三开始的连续奇数
n = 1:5;
u = 2*n+1;
s = cumsum(u);
p = n.*(n+2);
fprintf('%d %d %d %d %d\n',[n;u;s;p;n.^2])

%% 【19】 首次超过与首次达到
n = 0:6;
y = zeros(size(n));
for k = 2:numel(y)
    y(k) = (y(k-1)+8)/2;
end
a = find(y>=7,1);
b = find(y>7,1);
j = [a b];
fprintf('%d %d %.4f\n',[j;n(j);y(j)])
p = 8*(1-2.^(-n));
fprintf('%g\n',max(abs(y-p)))

%% 【20】 初值已超限或窗口内未超限
n = 0:6;
start = [9 0 0];
q = [7 8 7.99];
for k = 1:numel(q)
    y = 8+(start(k)-8)*2.^(-n);
    j = find(y>q(k),1);
    first = NaN;
    if ~isempty(j)
        first = n(j);
    end
    fprintf('%g %g %g %g\n', ...
        start(k),q(k),y(end),first)
end
