%% 【01】 下臂电阻的允许范围
V = @(R) 5*R./(1000+R);
R = [0 2000 4000];
v = V(R);
ok = R>=0 & R<=2000;
fprintf('%4d  %.4f  %d\n',[R;v;ok])

%% 【02】 按挡位查表
x = [0 1 2];
y = [1 2 5];
for q = [0 1 0.5]
    hit = x==q;
    value = NaN;
    if nnz(hit)==1
        value = y(hit);
    end
    fprintf('%.1f  %d  %g\n',q,nnz(hit),value)
end
disp(y(1))

%% 【03】 同一个公式接收三个输入
f = @(x) 1+x.^2;
x = [0 1 2];
y = f(x);
disp([x;y])
disp(size(y))
disp(size(f(x.')))

%% 【04】 先代入再作差
f = @(x) 1+x.^2;
a = 1;
h = [0.5 -0.5];
b = a+h;
y = f(b);
dy = y-f(a);
s = dy./h;
fprintf('%4.1f %3.1f %.2f %5.2f %.1f\n', ...
    [h;b;y;dy;s])

%% 【05】 用两个公式核对三个读数
u = @(t) 1+t.^2;
w = @(t) u(t)+t.*(t-1).*(t-2);
t = [0 1 2 0.5];
fprintf('%.1f  %.3f  %.3f\n',[t;u(t);w(t)])

%% 【06】 由周长求矩形面积
x = [0 1 3 5 6];
len = 6-x;
ok = x>0 & len>0;
areaCm = NaN(size(x));
areaCm(ok) = x(ok).*len(ok);
fprintf('%d  %d  %3g\n',[x;len;areaCm])

%% 【07】 根式和分母的共同限制
x = [-3 -2 0 1 2 3];
ok = abs(x)<=2 & x~=1;
z = x(ok);
y = NaN(size(x));
y(ok) = sqrt(4-z.^2)./(z-1);
fprintf('%2d %d %4g\n',[x;ok;y])

%% 【08】 一次命中与一个不同的值
x = [1 1 2 2];
y = [3 3 4 5];
for q = [0 1 2]
    hit = x==q;
    vals = unique(y(hit));
    fprintf('%d  %d  %d\n',q,nnz(hit),numel(vals))
end

%% 【09】 两段的分界点归谁
x = [-2 -1 -0.5 0 0.5 1 2];
left = x>=-1 & x<0;
right = x>=0 & x<=1;
count = left+right;
y = NaN(size(x));
y(left) = 1-x(left);
y(right) = x(right).^2;
fprintf('%4.1f  %d  %4g\n',[x;count;y])

%% 【10】 向下取整与右端点
x = [-0.1 0 0.9 1 1.9 2 3];
ok = x>=0 & x<3;
y = NaN(size(x));
y(ok) = floor(x(ok));
fprintf('%4.1f  %3g\n',[x;y])

%% 【11】 成对取值查对称
f = @(x) x.^2+x.*(x.^2-1);
x = [0 1 0.5];
gap = f(x)-f(-x);
total = f(x)+f(-x);
fprintf('%.1f  %5.2f  %.2f\n',[x;gap;total])

%% 【12】 按输入顺序检查增减
x = [2 0 3 1];
y = [3 1 4 3];
[t,k] = sort(x);
v = y(k);
d = diff(v);
disp(v)
disp(d)
disp([all(d>0) all(d>=0)])

%% 【13】 R1 查表与冲突
id = [4 6 4 6];
v = [2 1 2 3];
for q = 4:6
    rows = id==q;
    volts = unique(v(rows));
    fprintf('%d  %d  %d\n',q,nnz(rows),numel(volts))
end

%% 【14】 D1 逐项平方
bad = @(x) 1+x^2;
good = @(x) 1+x.^2;
A = [1 2;3 4];
disp([bad(2) good(2)])
disp(bad(A))
disp(good(A))

%% 【15】 P1 从图写分段
x = [-3 -2 -0.5 0 0.5 2 3];
a = x>=-2 & x<0;
b = x>=0 & x<=2;
y = NaN(size(x));
y(a) = -x(a);
y(b) = 1;
fprintf('%4.1f  %d  %3g\n',[x;a+b;y])

%% 【16】 R2 约束的交集
x = -1:5;
ok = x>=0 & x<=2 & x~=2;
r = x(ok);
y = NaN(size(x));
y(ok) = sqrt(2-r)./(r-2);
fprintf('%2d %d %6.3f\n',[x;ok;y])

%% 【17】 D2 只比较端点
f = @(x) x.*(4-x);
x = [0 2 3];
y = f(x);
fprintf('%d  %.2f\n',[x;y])
fprintf('%.2f  %.2f\n',y(3)-y(1),y(3)-y(2))

%% 【18】 P2 奇偶性的取点
f = @(x) x+(x.^2-1).*(x.^2-4);
x = [1 2 0.5];
s = f(x)+f(-x);
fprintf('%.1f  %.4f\n',[x;s])
