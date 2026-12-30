%% 【01】 用整段斜率补出二次项
x = [1.8 2 2.2];
z = x-2;
A = -1/2;
L = 7+3*z;
P = L+A*z.^2;
slope = 3+2*A*z;
fprintf(' x      L      P    slope\n')
fprintf('%.1f  %5.2f  %5.2f  %4.1f\n', ...
    [x;L;P;slope])

%% 【02】 同一转角下的两种估计
x = [0 0.5 1 2 3];
f = cos(x);
L = ones(size(x));
P = 1-x.^2/2;
fprintf(' x     cos x   |L-f|   |P-f|\n')
fprintf('%.1f  %7.4f %7.4f %7.4f\n', ...
    [x;f;abs(L-f);abs(P-f)])

%% 【03】 两侧的误差边界
P = @(x) 1-x.^2/2;
E = @(x) cos(x)-P(x);
g = @(x) E(x)-0.1;
lo = fzero(g,[-2 0]);
hi = fzero(g,[0 2]);
x = [lo hi];
fprintf('   x_rad       residual\n')
fprintf('%+.9f  %+.3e\n',[x;g(x)])

%% 【04】 第一次超限发生在哪笔
x = 0:0.01:2;
err = abs(cos(x)-(1-x.^2/2));
k = find(err>0.1,1);
if isempty(k)
    fprintf('none\n')
else
    j = max(1,k-1):k;
    fprintf('index  rad   error\n')
    fprintf('%4d  %.2f  %.7f\n', ...
        [j;x(j);err(j)])
end

%% 【05】 在局部坐标零点验三项
a = 6;
x = [5 6 8];
z = x-a;
p = [-2 4 3];
d1 = polyder(p);
d2 = polyder(d1);
test = [polyval(p,0) polyval(d1,0) polyval(d2,0)];
fprintf('at a: %g %g %g\n',test)
fprintf(' x    z    P\n')
fprintf('%2d  %3d  %3d\n',[x;z;polyval(p,z)])

%% 【06】 坐标用错也能算完
raw = uint8([5 6 8]);
a = 6;
z = double(raw)-a;
late = double(raw-a);
p = [-2 4 3];
ok = polyval(p,z);
wrong = polyval(p,double(raw));
bad = polyval(p,late);
fprintf(' z  late    P   rawArg  lateP\n')
fprintf('%2d   %2d    %2d    %4d    %2d\n', ...
    [z;late;ok;wrong;bad])
center = uint8(6);
mixed = [raw;z];
fprintf('raw cast only: %d\n',double(5)-center)
fprintf('mixed offset: %d\n',mixed(2,1))

%% 【07】 把根号内的量还原为横坐标
u = [8.7 9.6];
x = u-5;
z = x-4;
f = sqrt(u);
L = 3+z/6;
P = polyval([-1/216 1/6 3],z);
fprintf(' x     L-f        P-f\n')
fprintf('%.1f  %+.5e %+.5e\n',[x;L-f;P-f])

%% 【08】 改到定义域端点和远处
x = [-5 4 11 31];
t = sqrt(x+5);
z = x-4;
L = 3+z/6;
P = L-z.^2/216;
fprintf(' x    f       L       P\n')
fprintf('%2d  %.1f  %7.4f %7.4f\n',[x;t;L;P])

%% 【09】 由升阶导数生成降幂系数
k = 0:4;
d = [1 0 -1 0 1];
b = d./factorial(k);
p = fliplr(b);
fprintf('k   d   k!   b\n')
fprintf('%d  %2d  %2d  %+.6f\n', ...
    [k;d;factorial(k);b])
fprintf('T4(1) = %.8f\n',polyval(p,1))

%% 【10】 用另一个点检查系数顺序
d = [1 0 -1 0 1];
b = d./factorial(0:4);
p = fliplr(b);
short = p(p~=0);
x = [0 1 2];
fprintf(' x    T4     asc     short\n')
fprintf('%2d %7.4f %7.4f %7.4f\n', ...
    [x;polyval(p,x);polyval(b,x); ...
    polyval(short,x)])

%% 【11】 四个阶数共用一行导数
d = [1 0 -1 0 1 0 -1 0 1];
b = d./factorial(0:8);
x = [1;5];
orders = [2 4 6 8];
Y = zeros(numel(x),numel(orders));
for j = 1:numel(orders)
    n = orders(j);
    p = fliplr(b(1:n+1));
    Y(:,j) = polyval(p,x);
end
fprintf(' n   Tn(1)      Tn(5)\n')
fprintf('%2d  %.7f  %10.6f\n',[orders;Y])

%% 【12】 按列比较每阶的样点误差
x = (0:0.25:5).';
b = [1 0 -1 0 1 0 -1 0 1]./factorial(0:8);
orders = [2 4 6 8];
Y = zeros(numel(x),4);
for j = 1:4
    n = orders(j);
    Y(:,j) = polyval(fliplr(b(1:n+1)),x);
end
E = abs(Y-cos(x));
[peak,idx] = max(E,[],1);
fprintf(' n  max_error  at_rad\n')
fprintf('%2d %10.6f  %5.2f\n', ...
    [orders;peak;reshape(x(idx),1,[])])

%% 【13】 每一列各找首个超限点
x = (0:0.25:2).';
b = [1 0 -1 0 1 0 -1 0 1]./factorial(0:8);
orders = [2 4 6 8];
first = NaN(1,4);
for j = 1:4
    n = orders(j);
    y = polyval(fliplr(b(1:n+1)),x);
    k = find(abs(y-cos(x))>0.01,1);
    if ~isempty(k)
        first(j) = x(k);
    end
end
fprintf(' n  first_rad\n')
fprintf('%2d  %6.2f\n',[orders;first])

%% 【14】 T1　复核标定点的三个条件
p = [-0.002/2 0.02 1.5];
d1 = polyder(p);
d2 = polyder(d1);
v = [polyval(p,0) polyval(d1,0) polyval(d2,0)];
target = [1.5 0.02 -0.002];
fprintf('U     %+.3f V\n',v(1))
fprintf('dU    %+.3f V/code\n',v(2))
fprintf('d2U   %+.3f V/code^2\n',v(3))
fprintf('match %d %d %d\n',v==target)

%% 【15】 T1　由原码估计电压
c = uint16([99 100 102]);
z = double(c)-100;
p = [-0.002/2 0.02 1.5];
U = polyval(p,z);
late = polyval(p,double(c-100));
fprintf('code   z    U_V   late_V\n')
fprintf('%4d  %2d  %.3f  %.3f\n', ...
    [double(c);z;U;late])

%% 【16】 T2　按列检查投影误差
x = (0:0.25:1).';
b = [0 1 0 -1 0 1]./factorial(0:5);
p = fliplr(b);
Y = [polyval(p(3:end),x) polyval(p,x)];
E = abs(Y-sin(x));
peak = max(E,[],1);
first = NaN(1,2);
for j = 1:2
    k = find(E(:,j)>1e-3,1);
    if ~isempty(k)
        first(j) = x(k);
    end
end
fprintf(' n   max_error   first_rad\n')
fprintf('%2d  %.8f  %6.2f\n',[3 5;peak;first])
