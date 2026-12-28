%% 【01】 两路的第二个有效点
t = [0 1 4]; A = [5 NaN 3]; B = [2 7 3];
id = [31 32 33];
f = figure; ax = axes(f);
plot(ax,t,A,'bo',t,B,'rx')
xlim(ax,[0 5]); ylim(ax,[0 8])
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
r = find(isfinite(A)); k = r(2);
disp([k id(k) t(k) A(k)])
disp([2 id(2) t(2) B(2)])

%% 【02】 读两段电流的变化率
t = [0 2 5]; I = [4 6 8];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o',LineWidth=2);
xlim(ax,[0 6]); ylim(ax,[0 10])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
disp(h.XData)
disp(h.YData)

%% 【03】 看清方阵的哪两个值连成一条线
t = [0 4]; Y = [1 7; 6 3];
f = figure; ax = axes(f);
h = plot(ax,t,Y,'-o');
xlim(ax,[0 5]); ylim(ax,[0 8])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
disp([h(1).YData; h(2).YData])

%% 【04】 更新后再在同一轴上重画
t = [0 2 5]; I = [4 6 8];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
clear I
h.YData(end) = 9;
disp([isgraphics(h) h.YData(end)])
g = plot(ax,t,[1 5 3],'r-s');
xlim(ax,[0 6]); ylim(ax,[0 10])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
disp([isgraphics(h) isgraphics(g)])

%% 【05】 再画一条线后检查它落在哪一格
t = [0 2 5]; A = [4 6 8]; B = [1 5 3];
f = figure; tl = tiledlayout(f,2,1);
a = nexttile(tl);
b = nexttile(tl);
g = plot(b,t,B,'r-s');
h = plot(t,A,'b-o');
xlim(a,[0 6]); ylim(a,[0 10])
xlim(b,[0 6]); ylim(b,[0 10])
disp([h.Parent == a isgraphics(g)])

%% 【06】 指定上轴再检查下轴的线
t = [0 2 5]; A = [4 6 8]; B = [1 5 3];
f = figure; tl = tiledlayout(f,2,1);
a = nexttile(tl);
b = nexttile(tl);
g = plot(b,t,B,'r-s');
h = plot(a,t,A,'b-o');
xlim(a,[0 6]); ylim(a,[0 10])
xlim(b,[0 6]); ylim(b,[0 10])
disp([h.Parent == a isgraphics(g)])

%% 【07】 核对乙路在中间时刻的读数
t = [0 2 5]; Y = [4 1; 6 5; 3 3];
f = figure; ax = axes(f);
h = plot(ax,t,Y(:,1),'r-s');
xlim(ax,[0 6]); ylim(ax,[0 8])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
disp([h.XData(2) h.YData(2) h.YData(end)])

%% 【08】 按表头选择乙路
t = [0 2 5]; Y = [4 1; 6 5; 3 3];
f = figure; ax = axes(f);
h = plot(ax,t,Y(:,2),'r-s');
xlim(ax,[0 6]); ylim(ax,[0 8])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
disp([h.XData(2) h.YData(2) h.YData(end)])

%% 【09】 筛完以后再连线
t = [0 2 3 6]; I = [2 NaN 8 5];
ok = isfinite(I);
f = figure; ax = axes(f);
h = plot(ax,t(ok),I(ok),'b-o');
xlim(ax,[0 7]); ylim(ax,[0 10])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
disp(h.XData)
disp(h.YData)

%% 【10】 保留计划中的缺测位置
t = [0 2 3 6]; I = [2 NaN 8 5];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
xlim(ax,[0 7]); ylim(ax,[0 10])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
disp(h.XData)
disp(h.YData)

%% 【11】 时间列和轴名是否一致
t = [0 2 5]; I = [4 6 8];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
xlim(ax,[0 6]); ylim(ax,[0 10])
xlabel(ax,'时间 (s)'); ylabel(ax,'电流 (mA)')
disp(ax.XLabel.String)
disp(h.XData)

%% 【12】 让标明的单位与输入相符
t = [0 2 5]; I = [4 6 8];
f = figure; ax = axes(f);
h = plot(ax,t,I,'b-o');
xlim(ax,[0 6]); ylim(ax,[0 10])
xlabel(ax,'时间 (ms)'); ylabel(ax,'电流 (mA)')
disp(ax.XLabel.String)
disp(h.XData)

%% 【13】 分别查两路的有效帧号
id = 41:45; t = [0 2 3 6 8];
A = [2 NaN 8 5 9]; B = [5 7 0 NaN 4];
f = figure; tl = tiledlayout(f,2,1);
a = nexttile(tl); plot(a,t,A,'b-o')
b = nexttile(tl); plot(b,t,B,'r-s')
xlim(a,[0 8]); ylim(a,[0 10])
xlim(b,[0 8]); ylim(b,[0 10])
disp(id(isfinite(A)))
disp(id(isfinite(B)))

%% 【14】 在缺测时刻另画估计点
t = [0 2 3 6 8]; A = [2 NaN 8 5 9];
B = [5 7 0 NaN 4];
p = isfinite(A); q = isfinite(B);
u = interp1(t(p),A(p),t(~p));
v = interp1(t(q),B(q),t(~q));
f = figure; tl = tiledlayout(f,2,1);
a = nexttile(tl); plot(a,t,A,'b-o',t(~p),u,'kd')
b = nexttile(tl); plot(b,t,B,'r-s',t(~q),v,'kd')
xlim(a,[0 8]); ylim(a,[0 10])
xlim(b,[0 8]); ylim(b,[0 10])
disp([t(~p) u t(~q) v])

%% 【15】 只在原始记录中找第一笔越限
id = 41:45; t = [0 2 3 6 8]; L = 5;
A = [2 NaN 8 5 9]; B = [5 7 0 NaN 4];
i = find(isfinite(A) & A > L,1);
j = find(isfinite(B) & B > L,1);
f = figure; tl = tiledlayout(f,2,1);
a = nexttile(tl); plot(a,t,A,'b-o',t(i),A(i),'kx')
b = nexttile(tl); plot(b,t,B,'r-s',t(j),B(j),'kx')
xlim(a,[0 8]); ylim(a,[0 10])
xlim(b,[0 8]); ylim(b,[0 10])
disp([id(i) t(i) A(i)])
disp([id(j) t(j) B(j)])

%% 【16】 有效值不变，把缺口移到下一帧
id = 41:45; t = [0 2 3 6 8]; L = 5;
A = [2 8 NaN 5 9]; B = [5 7 0 NaN 4];
p = isfinite(A); q = isfinite(B);
u = interp1(t(p),A(p),t(~p));
v = interp1(t(q),B(q),t(~q));
f = figure; tl = tiledlayout(f,2,1);
a = nexttile(tl); plot(a,t,A,'b-o',t(~p),u,'kd')
b = nexttile(tl); plot(b,t,B,'r-s',t(~q),v,'kd')
xlim(a,[0 8]); ylim(a,[0 10])
xlim(b,[0 8]); ylim(b,[0 10])
i = find(p & A > L,1);
disp([id(i) t(i) A(i) u v])
