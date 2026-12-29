%% 【01】 六秒的平均变化率
V = @(t) 6*exp(-t/3);
v6 = V(6);
avg = (v6-V(0))/(6-0);
disp(v6)
fprintf('%.8f\n',avg)
fprintf('%.8f\n',(0.812-6)/6)
%% 【02】 固定起点，改变终点
V = @(t) 6*exp(-t/3);
b = [6 3 1 0.1];
r = (V(b)-V(0))./b;
fprintf('%4.1f  %8.5f  %9.5f\n',[b;V(b);r])
%% 【03】 同一组读数，换一组时刻
v = [6 5 3 0];
t = [0 1 3 6];
dv = diff(v);
dt = diff(t);
disp(dv./diff(0:3))
disp(dv./dt)
disp([t(1:end-1);t(2:end);dv;dt].')
%% 【04】 差分的阶数和方向
v = [6 5 3 0];
fprintf('%d %d\n',diff(v,2))
A = [6 8; 5 4; 3 7];
fprintf('%d %d\n',diff(A).')
fprintf('%d %d %d\n',diff(A,1,2))
disp([size(diff(A,2));size(diff(A,3,1))])
%% 【05】 每行一帧，每列一路
t = [0;1;3];
A = [6 8; 5 4; 3 7];
r = diff(A,1,1)./diff(t,1,1);
fprintf('%5.1f %5.1f\n',r.')
one = [6 8];
stamp = 3;
fprintf('one: %d\n',diff(one))
dv = diff(one,1,1);
dt = diff(stamp,1,1);
out = dv./dt;
dims = [size(dv);size(diff(one,2)); ...
        size(dt);size(out)];
fprintf('%d by %d\n',dims.')
%% 【06】 同一通道的行与列
t = [0;1;3];
v = [6 5 3];
wrong = diff(v)./diff(t);
disp(wrong)
assert(isvector(v) && isvector(t))
assert(numel(v)==numel(t))
right = diff(v(:))./diff(t(:));
disp(right)
%% 【07】 重复时刻、倒序和缺测
t = [0 1 1 3 2 4 6];
v = [6 5 4 NaN 3 2 0];
dt = diff(t);
dv = diff(v);
good = isfinite(dt) & dt>0;
ok = good & isfinite(dv);
r = nan(size(dv));
r(ok) = dv(ok)./dt(ok);
fprintf('%2d %d %5.1f\n',[dt;ok;r])
fprintf('%d\n',all(good))
%% 【08】 无符号数与计时器回绕
ticks = uint8([252 1 9]);
mV = uint16([920 900 908]);
disp(diff(mV))
dt = mod(diff(double(ticks)),256);
assert(all(dt>=1 & dt<=20))
t = [0 cumsum(dt)];
r = diff(double(mV))./dt;
fprintf('%d %d\n',dt)
fprintf('%d %d %d\n',t)
fprintf('%d %d\n',r)
w = uint64(2^53)+uint64([0 3]);
disp([double(diff(w)) diff(double(w))])
%% 【09】 从两边靠近空点
f = @(x) (x.^2-1)./(x-1);
h = [0.1 0.01 0.001];
disp([h;f(1-h);f(1+h)].')
disp(f(1))
%% 【10】 跳跃和无界增长
stepAt0 = @(x) double(x>=0);
h = [1 0.1 0.01];
pairs = [h;stepAt0(-h);stepAt0(h);-1./h;1./h];
fprintf('%.2f %d %d %4d %4d\n',pairs)
disp(stepAt0(0))
%% 【11】 两组取点给出两种趋势
k = 1:5;
a = 1./(2*k);
b = 1./(2*k+0.5);
f = @(x) sinpi(1./x);
disp(f(a))
disp(f(b))
%% 【12】 在第三秒的两侧取点
V = @(t) 6*exp(-t/3);
t = 3;
h = [-1 1 -0.1 0.1 -0.001 0.001];
dv = V(t+h)-V(t);
q = dv./h;
fprintf('%7.3f  %10.6f  %10.6f\n',[h;dv;q])
%% 【13】 步长非零，时刻可能相同
V = @(t) 6*exp(-t/3);
t = 3;
h = [1e-4 1e-12 1e-18];
same = t+h==t;
q = (V(t+h)-V(t))./h;
p = V(t)*expm1(-h/3)./h;
fprintf('%.0e %d %.7f %.7f\n',[h;same;q;p])
disp(-2/exp(1))
%% 【14】 尖点的左右差商
f = @(x) abs(x);
h = [-1 -0.01 0.01 1];
q = (f(h)-f(0))./h;
disp([h;f(h);q].')
%% 【15】 R1 从时刻读出区间
t = [1 3 4];
v = [8 4 5];
mid = t(1:end-1)+diff(t)/2;
rate = diff(v)./diff(t);
pairs = [t(1:end-1);t(2:end);mid;rate];
fprintf('%d %d %.1f %+d\n',pairs)
%% 【16】 D1 方向错配的反例
t = [0 2];
v = [9;5];
a = diff(v)./diff(t);
b = diff(v(:))./diff(t(:));
disp([a b])
t = [0 2 3];
v = [9;5;8];
disp(diff(v)./diff(t))
disp(diff(v(:))./diff(t(:)))
%% 【17】 P1 保留每一路的原区间
id = [41;42;43;44];
t = [0;1;3;4];
A = [6 2; NaN 4; 4 0; 1 0];
dt = diff(t);
assert(all(isfinite(dt) & dt>0))
r = diff(A,1,1)./dt;
disp([id(1:end-1) id(2:end) r])
%% 【18】 R2 替换一个点
x = [1.99 2 2.01];
y = 3*x-1;
z = y;
z(x==2) = 0;
disp([x;y;z].')
%% 【19】 D2 再换一组横坐标
f = @(x) double(x>0);
h = 10.^(-1:-1:-4);
disp(f(h))
disp(f(-h))
disp(f(0))
%% 【20】 P2 折点两侧的平均变化率
V = @(t) 5-max(2-t,0)-2*max(t-2,0);
h = [-0.5 -0.01 0.01 0.5];
q = (V(2+h)-V(2))./h;
disp([h;V(2+h);q].')
