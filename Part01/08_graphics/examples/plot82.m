%% 【01】 只给第二路电压
U = [2 3; 4 1; 1 5];
y = U(:,2);
f = figure;
ax = axes(f);
h = plot(ax,y,'-o');
disp([h.XData(:) h.YData(:)])

%% 【02】 横轴换成采样时刻
t = [0 1 4];
U = [2 3; 4 1; 1 5];
y = U(:,2);
f = figure;
ax = axes(f);
h = plot(ax,t,y,'-o');
disp([h.XData(:) h.YData(:)])

%% 【03】 三个时刻只有两个读数
t = [0 1 4];
y = [3 1];
f = figure;
ax = axes(f);
try
    plot(ax,t,y)
catch err
    disp(err.identifier)
end

%% 【04】 单个矩阵按列取数
U = [2 3; 4 1; 1 5];
f = figure;
ax = axes(f);
h = plot(ax,U,'-o');
disp([numel(h) numel(h(1).XData)])
disp(h(1).XData)
disp(h(1).YData)
disp(h(2).YData)

%% 【05】 转置后只交一个矩阵
U = [2 3; 4 1; 1 5];
f = figure;
ax = axes(f);
h = plot(ax,U.','-o');
disp([numel(h) numel(h(1).XData)])
disp(h(1).YData)
disp(h(2).YData)
disp(h(3).YData)

%% 【06】 各列共用一组时刻
t = [0 1 4];
U = [2 3; 4 1; 1 5];
f = figure;
ax = axes(f);
h = plot(ax,t,U,'-o');
disp([numel(h) numel(h(1).XData)])
disp(h(1).XData)
disp(h(1).YData)
disp(h(2).YData)

%% 【07】 各行共用一组时刻
t = [0 1 4];
U = [2 3; 4 1; 1 5];
f = figure;
ax = axes(f);
h = plot(ax,t,U.','-o');
disp([numel(h) numel(h(1).XData)])
disp(h(1).XData)
disp(h(1).YData)
disp(h(2).YData)

%% 【08】 两个方向都匹配
t = [0 1 4];
S = [2 3 7; 4 1 8; 1 5 9];
f = figure;
ax = axes(f);
h = plot(ax,t,S,'-o');
disp([numel(h) numel(h(1).XData)])
disp(h(2).YData)
disp(S(2,:))

%% 【09】 矩阵放在横坐标位置
t = [0 1 4];
U = [2 3; 4 1; 1 5];
f = figure;
ax = axes(f);
h = plot(ax,U,t,'-o');
disp([h(2).XData(:) h(2).YData(:)])

%% 【10】 两路各有自己的时刻
T = [0 0; 1 2; 4 5];
U = [2 3; 4 1; 1 5];
f = figure;
ax = axes(f);
h = plot(ax,T,U,'-o');
disp([h(2).XData(:) h(2).YData(:)])

%% 【11】 只画线
t = [0 4 1];
y = [3 5 1];
f = figure;
ax = axes(f);
h = plot(ax,t,y,'-');
disp(h.XData)
disp(h.LineStyle)
disp(h.Marker)

%% 【12】 只画圆圈
t = [0 4 1];
y = [3 5 1];
f = figure;
ax = axes(f);
h = plot(ax,t,y,'o');
disp(h.XData)
disp(h.LineStyle)
disp(h.Marker)

%% 【13】 红色虚线带圆圈
t = [0 4 1];
y = [3 5 1];
f = figure;
ax = axes(f);
h = plot(ax,t,y,'r--o');
disp(h.XData)
disp(h.LineStyle)
disp(h.Marker)
disp(h.Color)

%% 【14】 单个点没有线段
f = figure;
ax = axes(f);
h = plot(ax,4,5);
disp([h.XData h.YData])
disp(h.LineStyle)
disp(h.Marker)

%% 【15】 给单个点加标记
f = figure;
ax = axes(f);
h = plot(ax,4,5,'o');
disp([h.XData h.YData])
disp(h.LineStyle)
disp(h.Marker)

%% 【16】 分开写属性名和值
t = [0 4 1];
y = [3 5 1];
f = figure;
ax = axes(f);
h = plot(ax,t,y,'Marker','o','LineWidth',2);
disp(h.LineStyle)
disp(h.Marker)
disp(h.LineWidth)

%% 【17】 用等号写名称值参数
t = [0 4 1];
y = [3 5 1];
f = figure;
ax = axes(f);
h = plot(ax,t,y,Marker='o',LineWidth=2);
disp(h.LineStyle)
disp(h.Marker)
disp(h.LineWidth)

%% 【18】 两组坐标与两条线
t = [0 1 4]; y = [3 1 5];
u = [0 3]; v = [2 4];
f = figure; ax = axes(f);
h = plot(ax,t,y,'b-o',u,v,'r--s', ...
    LineWidth=2,MarkerSize=6);
disp([h.LineWidth])
disp([h.MarkerSize])
h(2).MarkerSize = 10;
disp([h.MarkerSize])

%% 【19】 步长改变了什么
x = 0:1:1;
u = 0:0.1:1;
f = figure;
ax = axes(f);
h = plot(ax,x,x.^2,'--o',u,u.^2,'-s', ...
    LineWidth=2);
disp([numel(h(1).XData) numel(h(2).XData)])
disp(any(h(1).XData == 0.5))
disp([h(2).XData(6) h(2).YData(6) 0.5^2])

%% 【20】 通道按行的电流表
t = [0 2 3 7];
I = [1 4 2 8; 6 2 5 3];
f = figure;
ax = axes(f);
h = plot(ax,t,I,'-o');
disp([numel(h) numel(h(1).XData)])
for j = 1:numel(h)
    disp([h(j).XData([1 4]) h(j).YData([1 4])])
end
