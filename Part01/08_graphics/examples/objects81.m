%% 【01】 第一幅电流图
A = [10 2 6; 12 3 1; 15 4 4];
t = A(:,1) - A(1,1);
Y = A(:,2:3) .* [2 1];
f = figure;
ax = axes(f);
h = plot(ax,t,Y(:,1),'-o');
xlabel(ax,'时间 (ms)');
ylabel(ax,'电流 (mA)');
disp([t Y])

%% 【02】 从曲线找到图窗
t = [0 2 5];
y = [4 6 8];
f = figure;
ax = axes(f);
h = plot(ax,t,y,'-o');
disp([h.Parent == ax  ax.Parent == f])
disp([h.XData(:) h.YData(:)])

%% 【03】 一个对象的两个名字
y = [4 6 8];
f = figure;
ax = axes(f);
h = plot(ax,[0 2 5],y,'-o');
k = h;
y(2) = 9;
clear h
k.LineWidth = 3;
disp([y(2) k.YData(2) k.LineWidth])

%% 【04】 省略目标轴
t = [0 2 5];
y = [4 6 8];
f = figure;
ax = axes(f);
f2 = figure;
ax2 = axes(f2);
disp([gcf == f2  gca == ax2])
h = plot(t,y,'-o');
disp([h.Parent == ax  h.Parent == ax2])

%% 【05】 写明目标轴
t = [0 2 5];
y = [4 6 8];
f = figure;
ax = axes(f);
f2 = figure;
ax2 = axes(f2);
disp([gcf == f2  gca == ax2])
h = plot(ax,t,y,'-o');
disp([h.Parent == ax  h.Parent == ax2])

%% 【06】 在同一坐标轴重画
t = [0 2 5];
f = figure;
ax = axes(f);
h = plot(ax,t,[4 6 8],'-o');
disp([isgraphics(ax) isgraphics(h)])
h2 = plot(ax,t,[6 1 4],'-o');
disp([isgraphics(h) isgraphics(h2)])
disp([isgraphics(ax) h2.Parent == ax])

%% 【07】 清空坐标轴再关闭图窗
f = figure;
ax = axes(f);
h = plot(ax,[0 2 5],[4 6 8],'-o');
disp([isgraphics(f) isgraphics(ax) isgraphics(h)])
cla(ax)
disp([isgraphics(f) isgraphics(ax) isgraphics(h)])
close(f)
disp([isgraphics(f) isgraphics(ax) isgraphics(h)])

%% 【08】 查询也能创建坐标轴吗
f = figure;
disp(isempty(f.CurrentAxes))
ax = gca;
disp(isempty(f.CurrentAxes))
disp(ax.Parent == f)

%% 【09】 只有一套轴时省略目标
t = [0 2 5];
y = [4 6 8];
f = figure;
ax = axes(f);
h = plot(t,y,'-o');
disp(h.Parent == ax)

%% 【10】 画出第二路电压
t = [0 1 4];
U = [2 3; 4 1; 1 5];
f = figure;
ax = axes(f);
h = plot(ax,t,U(:,2),'-o');
xlabel(ax,'时间 (ms)');
ylabel(ax,'电压 (V)');
disp([h.XData(:) h.YData(:)])
disp(h.Parent == ax)
