%% 【01】 只标出甲路的三个读数
t = [0 2 4]; I = [1 4 2];
f = figure; ax = axes(f);
h = plot(ax,t,I,'bo');
xlim(ax,[0 6]); ylim(ax,[0 6])
disp([h.XData(:) h.YData(:)])
disp(h.LineStyle)

%% 【02】 给同样的三个点加连线
t = [0 2 4]; I = [1 4 2];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
xlim(ax,[0 6]); ylim(ax,[0 6])
disp([h.XData(:) h.YData(:)])
disp(any(h.XData == 1))

%% 【03】 不等间隔的四笔记录
t = [0 2 6 8]; I = [1 4 8 3];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
xlim(ax,[0 8]); ylim(ax,[0 10])
disp(diff(t))
disp([h.XData(2:3); h.YData(2:3)])

%% 【04】 保留计划时刻和缺口
t = [0 2 3 6 8]; I = [1 4 NaN 8 3];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
xlim(ax,[0 8]); ylim(ax,[0 10])
disp([h.XData(3) h.YData(3)])
disp(isnan(h.YData))
disp([numel(h.XData) nnz(isfinite(h.YData))])

%% 【05】 只连接有效的坐标对
t = [0 2 3 6 8]; I = [1 4 NaN 8 3];
ok = isfinite(t) & isfinite(I);
f = figure; ax = axes(f);
h = plot(ax,t(ok),I(ok),'b-o');
xlim(ax,[0 8]); ylim(ax,[0 10])
disp(ok)
disp(h.XData)
disp(h.YData)

%% 【06】 第三笔确实测到零
t = [0 2 3 6 8]; I = [1 4 0 8 3];
ok = isfinite(t) & isfinite(I);
f = figure; ax = axes(f);
h = plot(ax,t(ok),I(ok),'b-o');
xlim(ax,[0 8]); ylim(ax,[0 10])
disp(ok)
disp([h.XData(3) h.YData(3)])

%% 【07】 读数筛过了，时刻却只取前四项
t = [0 2 3 6 8]; I = [1 4 NaN 8 3];
ok = isfinite(t) & isfinite(I);
f = figure; ax = axes(f);
h = plot(ax,t(1:4),I(ok),'b-o');
xlim(ax,[0 8]); ylim(ax,[0 10])
disp(h.XData)
disp(t(ok))
disp(h.YData)

%% 【08】 两处缺测之间的孤立点
t = [0 2 3 6 8]; I = [1 NaN 5 NaN 3];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
xlim(ax,[0 8]); ylim(ax,[0 10])
ok = isfinite(t) & isfinite(I);
disp([t(ok).' I(ok).'])
disp(h.LineStyle)

%% 【09】 按时间比例算一个中间值
t = [2 6]; I = [4 8]; q = 3;
r = (q-t(1))/(t(2)-t(1));
z = I(1) + r*(I(2)-I(1));
f = figure; ax = axes(f);
h = plot(ax,t,I,'b--o',q,z,'rd');
xlim(ax,[0 8]); ylim(ax,[0 10])
disp(r)
disp([q z mean(I)])

%% 【10】 在给定时刻做线性插值
t = [2 6]; I = [4 8]; q = 3;
z = interp1(t,I,q,'linear');
f = figure; ax = axes(f);
h = plot(ax,t,I,'b--o',q,z,'rd');
xlim(ax,[0 8]); ylim(ax,[0 10])
legend(ax,h,'观测与连线','估计')
disp([q z])
disp([h(2).XData h(2).YData])

%% 【11】 按列查询，按原顺序返回
t = [0 2 6 8]; I = [1 4 8 3];
q = [5; 1; 3];
z = interp1(t,I,q);
f = figure; ax = axes(f);
plot(ax,t,I,'b--o',q,z,'rd')
xlim(ax,[0 8]); ylim(ax,[0 10])
disp(size(z))
disp([q z])

%% 【12】 省略时间向量以后
t = [0 2 6 8]; I = [1 4 8 3];
q = 3;
byTime = interp1(t,I,q);
byIndex = interp1(I,q);
f = figure; ax = axes(f);
plot(ax,t,I,'bo',q,byTime,'rd')
xlim(ax,[0 8]); ylim(ax,[0 10])
disp([byTime byIndex])
disp([t(3) I(3)])

%% 【13】 端点、区间外查询与外推
t = [2 6]; I = [4 8]; q = [1 2 6 7];
z = interp1(t,I,q,'linear');
e = interp1(t,I,q,'linear','extrap');
out = isnan(z);
f = figure; ax = axes(f);
plot(ax,t,I,'bo',q(out),e(out),'rx')
xlim(ax,[0 8]); ylim(ax,[0 10])
disp(z)
disp(e)

%% 【14】 用有效读数估计内部缺口
t = [0 2 3 6 8]; I = [1 4 NaN 8 3];
ok = isfinite(t) & isfinite(I);
q = t(~ok);
z = interp1(t(ok),I(ok),q);
f = figure; ax = axes(f);
plot(ax,t,I,'b-o',q,z,'rd')
xlim(ax,[0 8]); ylim(ax,[0 10])
disp([q I(3) z])
disp(isnan(I))

%% 【15】 区分原始读数、估计与未给值
t = [0 2 3 6 8]; I = [1 4 NaN 8 3];
ok = isfinite(t) & isfinite(I);
q = [3; 8; 9]; z = interp1(t(ok),I(ok),q);
seen = ismember(q,t(ok));
estimated = ~seen & isfinite(z);
f = figure; ax = axes(f);
plot(ax,t,I,'bo',q(~seen),z(~seen),'rd')
xlim(ax,[0 9]); ylim(ax,[0 10])
disp([q z seen estimated])

%% 【16】 相同观测允许两种中间过程
t = [0 2 6 8]; I = [1 4 8 3];
u = [2 3 6]; v = [4 10 8];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o',u,v,'r--');
xlim(ax,[0 8]); ylim(ax,[0 12])
legend(ax,h,'观测与连线','假设过程')
disp([any(I > 8) any(v > 8)])
disp([u(2) v(2)])

%% 【17】 用同一掩码找回零值的时刻
t = [0 1 4 5 8]; I = [2 NaN 0 3 5];
ok = isfinite(t) & isfinite(I);
f = figure; ax = axes(f);
h = plot(ax,t(ok),I(ok),'b-o');
xlim(ax,[0 8]); ylim(ax,[0 6])
disp(h.XData)
disp(h.YData)
disp(h.XData(h.YData == 0))

%% 【18】 只给内部缺口标出估计
t = [0 1 4 7 9]; I = [2 NaN 6 3 NaN];
ok = isfinite(t) & isfinite(I);
q = t(~ok); z = interp1(t(ok),I(ok),q);
use = isfinite(z);
f = figure; ax = axes(f);
h = plot(ax,t,I,'bo',q(use),z(use),'rd');
xlim(ax,[0 9]); ylim(ax,[0 8])
legend(ax,h,'观测','估计')
disp([q.' z.' use.'])
