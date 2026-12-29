%% 【01】 固定起点，改变割线的另一端
fig = figure;
ax = axes(fig);
V = @(t) 6*exp(-t/3);
t = [0 3 6];
v = V(t);
a = fplot(ax,V,[0 6],Color='#00689D',LineWidth=3);
hold(ax,'on')
b = plot(ax,t([1 3]),v([1 3]),'--',Color='#B34000',LineWidth=3);
c = plot(ax,t(1:2),v(1:2),'-.',Color='#6C3696',LineWidth=3);
plot(ax,t,v,'ko',MarkerFaceColor='k',MarkerSize=10)
hold(ax,'off')
style902(ax,'同一个起点，两条割线','t (s)','U (V)', ...
    [-0.6 6.8],[-0.7 7],0:6,0:6)
legend(ax,[a b c],{'放电模型','0 到 6 s','0 到 3 s'}, ...
    Location='northeast',FontSize=20)
disp([t.' v.'])
disp((v(2:3)-v(1))./(t(2:3)-t(1)))

%% 【02】 四个采样点与三个时间间隔
fig = figure;
ax = axes(fig);
t = [0 1 3 6];
v = [6 5 3 0];
dt = diff(t);
mid = t(1:end-1) + dt/2;
a = plot(ax,t,v,'--',Color='#00689D',LineWidth=2.5);
hold(ax,'on')
b = plot(ax,t,v,'ko',MarkerSize=12,MarkerFaceColor='#DC6713');
hold(ax,'off')
style902(ax,'四个采样点之间隔了多久？','t (s)','U (V)', ...
    [-0.6 6.8],[-0.7 7],0:6,0:6)
text(ax,mid,v(1:end-1)+0.3,compose('间隔 %d s',dt), ...
    HorizontalAlignment='center',FontSize=22,FontWeight='bold')
legend(ax,[b a],{'采样点','连接相邻点的辅助线'}, ...
    Location='northeast',FontSize=20)
disp([t(1:end-1).' t(2:end).' dt.' mid.'])

%% 【03】 在空点的横坐标另给一个值
fig = figure;
ax = axes(fig);
x = [-1 3];
plot(ax,x,x+1,Color='#00689D',LineWidth=3)
hold(ax,'on')
plot(ax,1,2,'o',MarkerSize=15,MarkerFaceColor='w', ...
    Color='#00689D',LineWidth=3)
plot(ax,1,4,'ko',MarkerSize=13,MarkerFaceColor='#DC6713')
hold(ax,'off')
style902(ax,'把 x = 1 处的函数值定为 4','x','y', ...
    [-1.5 3.65],[-0.6 4.9],-1:3,0:2:4)
text(ax,1.12,4,'函数值 4',FontSize=21)
text(ax,1.24,1.77,'极限 2',FontSize=21)
u = [0.99 1 1.01];
y = u+1;
y(u==1) = 4;
disp([u.' y.'])

%% 【04】 绝对值函数在原点的两侧
fig = figure;
ax = axes(fig);
x = [-2 0 2];
y = abs(x);
plot(ax,x,y,Color='#00689D',LineWidth=3)
hold(ax,'on')
plot(ax,0,0,'ko',MarkerSize=12,MarkerFaceColor='#DC6713')
hold(ax,'off')
style902(ax,'绝对值函数在原点形成尖角','x','y', ...
    [-2.4 2.4],[-0.38 2.5],-2:2,0:0.5:2)
k = diff(y)./diff(x);
text(ax,[-1 1],[1.7 1.7],compose('斜率  %+d',k), ...
    HorizontalAlignment='center',FontSize=22)
disp(k)
