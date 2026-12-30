%% 【01】 N01 最大值、下标和时刻
t = 0:3;
q = 73-4*(t-1.5).^2;
[peak,k] = max(q);
fprintf(' t_s  q_KiB\n')
fprintf('%4g %6g\n',[t;q])
fprintf('peak=%g  k=%d  t=%g s\n',peak,k,t(k))

%% 【02】 N02 保留所有并列位置
t = 0:3;
q = 73-4*(t-1.5).^2;
peak = max(q);
hit = q==peak;
idx = find(hit);
fprintf('hit: %d %d %d %d\n',hit)
fprintf('k=%d  t=%g s  q=%g KiB\n', ...
    [idx;t(idx);q(idx)])

%% 【03】 N03 窗口内的下标与原始位置
t = 0:3;
q = 73-4*(t-1.5).^2;
keep = t>1 & t<=3;
pos = find(keep);
[peak,j] = max(q(pos));
k = pos(j);
fprintf('pos: %d %d\n',pos)
fprintf('j=%d  k=%d  q=%g KiB\n',j,k,peak)
fprintf('t(j)=%g s  t(k)=%g s\n',t(j),t(k))

%% 【04】 N04 同一模型的两种采样间隔
for dt = [1 0.5]
    t = 0:dt:3;
    q = 73-4*(t-1.5).^2;
    [peak,k] = max(q);
    fprintf('dt=%.1f  n=%d  k=%d\n', ...
        dt,numel(t),k)
    fprintf('t=%.1f s  peak=%g KiB\n',t(k),peak)
end

%% 【05】 N05 等步长序列和右端点
t = 0:0.4:1;
q = 73-4*(t-1.5).^2;
fprintf('t: %.1f %.1f %.1f s\n',t)
fprintf('sample %.2f KiB\n',max(q))
tc = [t 1];
qc = 73-4*(tc-1.5).^2;
[peak,k] = max(qc);
fprintf('model %.2f KiB at %g s\n',peak,tc(k))
fprintf('gap %.2f KiB\n',peak-max(q))

%% 【06】 N06 从一个角度核对面积公式
s = 2;
h = 10;
a = 60;
wall = 6*s*h;
scale = 1.5*s^2;
sn = sind(a);
cs = cosd(a);
S = wall+scale*(sqrt(3)-cs)/sn;
fprintf('sin=%.6f  cos=%.6f\n',sn,cs)
fprintf('base=%g  scale=%g\n',wall,scale)
fprintf('S=%.6f mm^2\n',S)

%% 【07】 N07 四档角度的面积和首个最小项
a = [60 40 50 70];
S = 120+6*(sqrt(3)-cosd(a))./sind(a);
[best,k] = min(S);
fprintf(' deg   S_mm2     shown\n')
fprintf('%4d %10.6f %7.1f\n',[a;S;S])
fprintf('k=%d  deg=%d  S=%.6f\n',k,a(k),best)
fprintf('gap=%.6f mm^2\n',S(1)-best)

%% 【08】 N08 先舍入和增加候选
a = [60 40 50 70];
S = 120+6*(sqrt(3)-cosd(a))./sind(a);
R = round(S,1);
[r,j] = min(R);
fprintf('rounded first: %d deg\n',a(j))
fprintf('ties:')
fprintf(' %d',a(R==r))
fprintf(' deg\n')
b = [a 55];
U = 120+6*(sqrt(3)-cosd(b))./sind(b);
[best,k] = min(U);
fprintf('new: %d deg  %.6f mm^2\n',b(k),best)
fprintf('saved %.6f mm^2\n',min(S)-best)

%% 【09】 N09 T1 两个时段内的全部峰值
t = [12 17 23 31 46 58 67];
u = [8 14 9 14 11 14 7];
windows = [true(size(t));t>17 & t<=58];
for j = 1:2
    keep = windows(j,:);
    peak = max(u(keep));
    idx = find(keep & (u==peak));
    fprintf('max=%d mV  first=%d ms\n', ...
        peak,t(idx(1)))
    fprintf('k=%d  t=%d ms\n',[idx;t(idx)])
end

%% 【10】 N10 T2 分频数和目标频率
d = [17 14 19 16];
f = 48./d;
e = abs(f-2.92);
[best,k] = min(e);
[r,j] = min(round(e,1));
fprintf('d    MHz     error   1dp\n')
fprintf('%d %7.4f %7.4f %5.1f\n', ...
    [d;f;e;round(e,1)])
fprintf('raw %d  rounded %d\n',d(k),d(j))

%% 【11】 N11 T2 加入频率上限
d = [17 14 19 16];
target = 2.92;
f = 48./d;
pos = find(f<=target);
if isempty(pos)
    fprintf('min %.6f MHz > limit\n',min(f))
else
    [best,j] = min(abs(f(pos)-target));
    k = pos(j);
    fprintf('k=%d  d=%d\n',k,d(k))
    fprintf('f=%.6f MHz\n',f(k))
    fprintf('error=%.6f MHz\n',best)
end

%% 【12】 N12 T2 恰好达标与全部超限
d = [17 14 19 16];
f = 48./d;
for target = [3 2.5]
    fprintf('target=%g MHz\n',target)
    pos = find(f<=target);
    if isempty(pos)
        fprintf('min %.6f MHz > limit\n',min(f))
    else
        [best,j] = min(abs(f(pos)-target));
        k = pos(j);
        fprintf('j=%d k=%d d=%d\n',j,k,d(k))
        fprintf('f=%g MHz\n',f(k))
        fprintf('error=%g MHz\n',best)
    end
end
