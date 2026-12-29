%% 【01】 四笔样本会漏过改点
fig = figure;
ax = axes(fig);
x = linspace(1,3,4);
y = 2*x-1;
p = plot(ax,x,y,'o-',LineWidth=3,MarkerSize=11, ...
    MarkerFaceColor='#0072BD');
hold(ax,'on')
plot(ax,2,3,'o',Color=p.Color,MarkerSize=17, ...
    LineWidth=3,MarkerFaceColor='w')
q = plot(ax,2,6,'o',Color='#AE4014', ...
    MarkerFaceColor='#AE4014',MarkerSize=14);
style902(ax,'四个采样点和一个被漏掉的点','x','y', ...
    [-0.3 3.7],[-0.75 7.2],0:3,0:6)
fprintf('%d %d %g\n',numel(x),any(x==2),q.YData)

%% 【02】 从图上分别读三件事
fig = figure;
ax = axes(fig);
x = [0.5 1 NaN 1 2 NaN 2 3 NaN 3 3.75];
y = [1.5 2 NaN 2 3 NaN 1 2 NaN 2 2.75];
p = plot(ax,x,y,LineWidth=3);
hold(ax,'on')
u = [1 2 3];
v = [2 1 2];
plot(ax,u,v,'o',Color=p.Color,MarkerSize=15, ...
    LineWidth=3,MarkerFaceColor='w')
q = plot(ax,[2 3],[3 4],'o',Color=p.Color, ...
    MarkerFaceColor=p.Color,MarkerSize=13);
style902(ax,'三个位置，三种不连续的原因','x','y', ...
    [-0.5 4.2],[-0.5 4.8],0:4,0:4)
assert(isequal(q.YData,[3 4]))
fprintf('%g %g\n',[u;v])

%% 【03】 向下取整的开闭端点
fig = figure;
ax = axes(fig);
hold(ax,'on')
for j = -2:1
    p = plot(ax,[j j+1],[j j],Color='#11699E',LineWidth=4);
    plot(ax,j+1,j,'o',Color=p.Color,MarkerSize=15, ...
        MarkerFaceColor='w',LineWidth=3)
    plot(ax,j,j,'o',Color=p.Color,MarkerSize=13, ...
        MarkerFaceColor=p.Color)
end
style902(ax,'向下取整：从左端开始，到右端以前','x','y', ...
    [-2.6 2.6],[-2.7 1.8],-2:2,[0 1])
text(ax,0.07,-2,'−2',FontSize=20)
text(ax,0.07,-1,'−1',FontSize=20)
z = [-1.25 -1 -0.75];
fprintf('%g %g\n',[z;floor(z)])

%% 【04】 两个端点只看区间内侧
fig = figure;
ax = axes(fig);
t = linspace(0,pi,501);
x = 2*cos(t);
y = sqrt(max(0,4-x.^2));
p = plot(ax,x,y,LineWidth=3);
hold(ax,'on')
q = plot(ax,[-2 2],[0 0],'o',Color=p.Color, ...
    MarkerFaceColor=p.Color,MarkerSize=13);
style902(ax,'闭区间两端各看一侧','x','y', ...
    [-2.8 2.8],[-0.55 2.6],-2:2,0:1)
plot(ax,[-1.1 0],[2 2],'--',Color=ax.YColor,LineWidth=1.6)
text(ax,-1.14,2,'2',FontSize=20,HorizontalAlignment='right')
fprintf('%g %g\n',[q.XData;q.YData])

%% 【05】 复合函数的两个区间
fig = figure;
ax = axes(fig);
x = [linspace(0.005,1.997,2000) NaN linspace(2.003,5,2000)];
y = (log(x)+atan(x))./(x-2);
p = plot(ax,x,y,LineWidth=3);
style902(ax,'对数的边界与分母的零点','x','y', ...
    [-0.7 5.6],[-6.9 6.9],[0 2 3 4 5],-6:2:6)
hold(ax,'on')
plot(ax,[1 1],[0 0.24],Color=ax.XColor,LineWidth=1.6)
text(ax,1,0.6,'1',FontSize=20,HorizontalAlignment='center')
assert(isnan(p.XData(2001)))
fprintf('%d %d %d\n',any(x<=0),any(x==2),nnz(isnan(y)))

%% 【06】 同一高度出现三次
fig = figure;
ax = axes(fig);
x = linspace(0.5,3.5,601);
f = @(x) 2+(x-1).*(x-2).*(x-3);
p = plot(ax,x,f(x),LineWidth=3);
hold(ax,'on')
plot(ax,[0.5 3.5],[2 2],'--',Color='#B44216',LineWidth=2)
u = [1 2 3];
q = plot(ax,u,f(u),'o',Color=p.Color, ...
    MarkerFaceColor=p.Color,MarkerSize=13);
style902(ax,'从低到高，途中三次遇到同一个值','x','y', ...
    [-0.4 4.1],[-0.45 4.6],0:0.5:3.5,0:4)
assert(all(q.YData==2))
fprintf('%g %g\n',[u;f(u)])

%% 【07】 传感器输出达到三伏
fig = figure;
ax = axes(fig);
t = linspace(0,2,401);
V = @(t) 1+t.^2;
p = plot(ax,t,V(t),LineWidth=3);
hold(ax,'on')
plot(ax,[0 2],[3 3],'--',Color='#B44216',LineWidth=2)
u = [1 2];
q = plot(ax,u,V(u),'o',Color=p.Color, ...
    MarkerFaceColor=p.Color,MarkerSize=13);
style902(ax,'在前两秒内寻找三伏交点','t (s)','V (V)', ...
    [-0.25 2.36],[-0.5 5.8],0:0.5:2,0:5)
fprintf('%g %g\n',[u;V(u)])

%% 【08】 在交点附近放大
fig = figure;
ax = axes(fig);
h = linspace(0,25,251);
t = 1.4+h/1000;
e = 1000*(t.^2-2);
p = plot(ax,h,e,LineWidth=3);
hold(ax,'on')
u = [10 15];
v = 1000*((1.4+u/1000).^2-2);
plot(ax,u,v,'o',Color=p.Color,MarkerFaceColor=p.Color,MarkerSize=12)
style902(ax,'放大交点附近的电压差','h (ms)','e (mV)', ...
    [-3 28],[-47 38],[0 5 10 20 25],-40:10:30)
plot(ax,[15 15],[0 -3],Color=ax.XColor,LineWidth=1.6)
text(ax,15,-6,'15',FontSize=20,HorizontalAlignment='center')
fprintf('%g %.3f\n',[u;v])

%% 【09】 折线上的三处接缝
fig = figure;
ax = axes(fig);
x = [1 3 NaN 3 5 NaN 5 7 9];
y = [2 4 NaN 2 1 NaN 3 5 3];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,[3 5 7],[2 1 5],'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,[1 3 5 7 9],[2 4 3 2 3],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'沿着折线从两边靠近','x','y', ...
    [-0.8 9.8],[-0.6 5.8],0:9,0:5)
assert(isequal(o.YData,[2 1 5]))
fprintf('%g %g\n',[p.XData;p.YData])

%% 【10】 两支曲线和一条线段
fig = figure;
ax = axes(fig);
u = linspace(1,3.5,501);
v = linspace(4.5,6,301);
x = [u NaN v NaN 6 8];
y = [1+4./(u-4).^2 NaN 1+4./(v-4).^2 NaN 4 3];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,[2 6 6],[2 2 4],'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,[2 6],[5 3],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'曲线与线段上的空圈和实点','x','y', ...
    [-0.65 8.7],[-0.72 7.5],0:8,0:7)
assert(isequal(o.YData,[2 2 4]))
fprintf('%g %g\n',[p.XData;p.YData])

%% 【11】 折点和另外给出的值
fig = figure;
ax = axes(fig);
x = [1 2 NaN 2 4 6 8];
y = [3 3 NaN 1 5 1 3];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,[2 4],[3 5],'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,[2 4],[1 3],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'先找横坐标，再读高度','x','y', ...
    [-0.65 8.7],[-0.6 5.8],0:8,0:5)
fprintf('%g %g %g\n',[o.XData;o.YData;p.YData])

%% 【12】 曲线与折线的接点
fig = figure;
ax = axes(fig);
u = [linspace(1,1.5,101) NaN linspace(2.5,4,301)];
x = [u 6 NaN 6 8];
y = [1+4./(u-2).^2 4 NaN 2 2];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,[4 6],[2 2],'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,[2 6],[3 4],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'沿曲线和线段读数','x','y', ...
    [-0.65 8.7],[-0.72 7.5],0:8,0:7)
assert(isequal(p.YData,[3 4]))
fprintf('%g %g\n',[o.XData;o.YData])

%% 【13】 避开极点再改点
fig = figure;
ax = axes(fig);
u = linspace(1,3.75,551);
v = linspace(4.25,7,551);
x = [u NaN v];
y = 1+1./(x-4).^2;
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,3,2,'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,[3 4],[4 1],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'两处另给的点值','x','y', ...
    [-0.65 7.7],[-0.72 7.5],0:7,0:7)
assert(o.YData==2)
fprintf('%g %g\n',[p.XData;p.YData])

%% 【14】 改值与改变一侧的高度
fig = figure;
ax = axes(fig);
x = [0.5 2 NaN 2 7];
y = [1 1 NaN 3 3];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,[2 5],[1 3],'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,[2 5],[3 5],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'跳跃和可去间断','x','y', ...
    [-0.6 7.6],[-0.65 5.8],0:7,0:5)
fprintf('%g %g %g\n',[o.XData;o.YData;p.YData])

%% 【15】 两端都取高值
fig = figure;
ax = axes(fig);
x = [0.5 2 NaN 2 6 NaN 6 8];
y = [1 1 NaN 4 4 NaN 1 1];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,[2 6],[1 1],'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,[2 6],[4 4],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'中间一段含两端','x','y', ...
    [-0.65 8.65],[-0.6 4.8],0:8,0:4)
fprintf('%g %g %g\n',[p.XData;o.YData;p.YData])

%% 【16】 两边都不取时的点值
fig = figure;
ax = axes(fig);
x = [0.5 3 NaN 3 5 NaN 5 8];
y = [1 1 NaN 2 2 NaN 5 5];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,[3 5 5],[2 2 5],'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,[3 5],[1 4],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'独立于两边的点值','x','y', ...
    [-0.65 8.65],[-0.6 5.8],0:8,0:5)
assert(isequal(o.YData,[2 2 5]))
fprintf('%g %g\n',[p.XData;p.YData])

%% 【17】 两个高速采样时段
fig = figure;
ax = axes(fig);
x = [1 2 NaN 2 4 NaN 4 7 NaN 7 9 NaN 9 10];
y = [1 1 NaN 4 4 NaN 1 1 NaN 4 4 NaN 1 1];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,[2 4 7 9],[1 4 1 4],'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,[1 2 4 7 9 10],[1 4 1 4 1 1],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'采样率设定值随时间的变化','t','s', ...
    [-0.8 10.8],[-0.6 4.8],0:10,0:4)
assert(isequal(o.XData,p.XData(2:5)))
fprintf('%g %g\n',[p.XData;p.YData])

%% 【18】 倒数的两支
fig = figure;
ax = axes(fig);
x = [linspace(1,2.9,381) NaN linspace(3.1,5,381)];
y = 2./(x-3);
l = plot(ax,x,y,LineWidth=3.5);
style902(ax,'同一分母两种符号','x','y', ...
    [-0.5 5.6],[-5.6 5.6],0:5,-5:1:5)
u = [2.5 2.75 3.25 3.5];
assert(isnan(l.XData(382)))
fprintf('%g %g\n',[u;2./(u-3)])

%% 【19】 两支之间另给点值
fig = figure;
ax = axes(fig);
x = [linspace(1,2.9,381) NaN linspace(3.1,5,381)];
y = 2./(x-3);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
p = plot(ax,3,3,'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'在分母为零处单独画点','x','y', ...
    [-0.5 5.6],[-5.6 5.6],0:5,-5:1:5)
u = [2.75 3 3.25];
v = 3*ones(size(u));
k = u~=3;
v(k) = 2./(u(k)-3);
assert(p.XData==3 && p.YData==3)
fprintf('%g %g\n',[u;v])

%% 【20】 直线与指数曲线
fig = figure;
ax = axes(fig);
u = linspace(2,4,201);
x = [0.5 2 NaN u];
y = [1.5 3 NaN 2.^(u-2)];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,2,1,'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,2,3,'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'等号属于直线段','x','y', ...
    [-0.42 4.6],[-0.58 4.8],0:0.5:4,0:4)
assert(p.YData-o.YData==2)
fprintf('%g %g %g\n',y(2),p.YData,y(4))

%% 【21】 约分式与点值
fig = figure;
ax = axes(fig);
x = linspace(0.5,3.5,301);
y = (x+1)./(x+2);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,2,0.75,'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,2,2,'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'先画约分式再标出例外','x','y', ...
    [-0.38 4],[-0.24 2.3],0:0.5:3.5,[0 0.5 0.75 1 1.5 2])
assert(o.YData==0.75)
fprintf('%g %g %g\n',x(151),y(151),p.YData)

%% 【22】 两段在空圈处相接
fig = figure;
ax = axes(fig);
u = linspace(1,2,101);
v = linspace(2,3,101);
x = [u NaN v];
y = [2+cos(pi*(u-2)) NaN 3-(v-2).^2];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,2,3,'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,2,1,'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'余弦段与抛物线段','x','y', ...
    [-0.3 3.5],[-0.48 3.6],0:0.5:3,0:0.5:3)
assert(o.YData==3)
fprintf('%g %g %g\n',y(101),p.YData,y(103))

%% 【23】 分子分母同时为零
fig = figure;
ax = axes(fig);
x = [0.5 4];
y = x+4;
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,2,6,'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,2,3,'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'直线上的例外','x','y', ...
    [-0.4 4.5],[-0.9 8.8],0:0.5:4,0:8)
fprintf('%g %g %g\n',o.XData,o.YData,p.YData)

%% 【24】 在两个奇整数处断开
fig = figure;
ax = axes(fig);
x = (-125:125)/50;
k = abs(x)~=1;
y = NaN(size(x));
y(k) = 1./sqrt(1+cos(pi*x(k)));
l = plot(ax,x,y,LineWidth=3.5);
style902(ax,'分母在两个位置趋于零','x','y', ...
    [-2.65 2.65],[-1 7.2],-2:2,0:2:6)
m = (x==-2) | (x==0) | (x==2);
fprintf('%g %.6f\n',[x(m);l.YData(m)])

%% 【25】 同一横坐标上的两个极限
fig = figure;
ax = axes(fig);
x = (-100:500)/100;
k = x~=2;
y = NaN(size(x));
y(k) = 2+atan(1./(x(k)-2));
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
b = 2+[-pi/2 pi/2];
p = plot(ax,[2 2],b,'o',Color=l.Color,MarkerFaceColor='w', ...
    MarkerSize=16,LineWidth=3);
style902(ax,'左右极限之差的绝对值为 π','x','y', ...
    [-1.3 5.3],[-0.6 4.3],-1:5,0:4)
c = 2;
z = 2+atan(1/(c-2));
assert(abs(diff(p.YData)-pi)<1e-13)
fprintf('%.6f\n',[b z])

%% 【26】 在右侧取值的接点
fig = figure;
ax = axes(fig);
u = linspace(-1.5,1,251);
v = linspace(3,5,201);
x = [u NaN 1 v];
y = [u.^2+1 NaN 3 15./v];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
a = [1 3];
left = [1^2+1 3+2];
right = [1+2 15/3];
plot(ax,1,left(1),'o',Color=l.Color,MarkerFaceColor='w', ...
    MarkerSize=16,LineWidth=3)
p = plot(ax,a,right,'o',Color=l.Color,MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'先查 1，再查 3','x','y', ...
    [-1.8 5.3],[-0.8 5.8],-1:5,[0 2 3 4 5])
fprintf('%g %g %g %g\n',[a;left;p.YData;right])

%% 【27】 同一个横坐标上的两个高度
fig = figure;
ax = axes(fig);
u = linspace(-2,1,301);
v = linspace(4,6,201);
a = [1 4];
mid = 5-a;
x = [u NaN a NaN v];
y = [1+2.^(u-1) NaN mid NaN 1+sqrt(v)];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
left = [1+2^(a(1)-1) mid(2)];
right = [mid(1) 1+sqrt(v(1))];
plot(ax,a,right,'o',Color=l.Color,MarkerFaceColor='w', ...
    MarkerSize=16,LineWidth=3)
p = plot(ax,a,left,'o',Color=l.Color,MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'两个接点都取左侧高度','x','y', ...
    [-2.3 6.3],[-0.7 4.8],-2:6,0:4)
fprintf('%g %g %g %g\n',[a;left;p.YData;right])

%% 【28】 共同极限与另给的点值
fig = figure;
ax = axes(fig);
u = linspace(-2,1,301);
x = [u 3 NaN 3 5];
y = [1+exp(u-1) 4 NaN 4 2];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
a = [1 3];
left = [1+exp(0) 3+1];
right = [1+1 7-3];
plot(ax,3,left(2),'o',Color=l.Color,MarkerFaceColor='w', ...
    MarkerSize=16,LineWidth=3)
p = plot(ax,a,[2 1],'o',Color=l.Color,MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'先看两边，再查实点','x','y', ...
    [-2.3 5.3],[-0.7 4.8],-2:5,0:4)
fprintf('%g %g %g %g\n',[a;left;p.YData;right])

%% 【29】 空圈之间的单独赋值
fig = figure;
ax = axes(fig);
x = [1 2 NaN 2 5];
y = [2 2 NaN 6 6];
l = plot(ax,x,y,LineWidth=3);
hold(ax,'on')
plot(ax,[1 5],[4 4],'--',Color='#A44500',LineWidth=2)
plot(ax,[2 2],[2 6],'o',Color=l.Color,MarkerFaceColor='w', ...
    MarkerSize=16,LineWidth=3)
p = plot(ax,[1 2 5],[2 5 6],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'两端跨过 4，曲线能否取到 4','x','y', ...
    [-0.5 5.8],[-0.75 7.3],0:5,0:6)
fprintf('%g %g\n',[p.XData;p.YData])

%% 【30】 三次式在舍入区间内的局部图
fig = figure;
ax = axes(fig);
t = linspace(-5,5,401);
x = 1.213+t/10000;
y = x.^3+x-3;
l = plot(ax,t,1000*y,LineWidth=3);
style902(ax,'三次式在 1.213 附近的残差','t','v', ...
    [-6 6],[-5.9 1.8],[-5 -3 -1 0 1 3],[-5 -4 -3 -1 0 1])
j = [1 201 401];
hold(ax,'on')
plot(ax,[5 5],[0 -0.3],Color=ax.XColor,LineWidth=1.6)
text(ax,5,-0.63,'5',FontSize=20,HorizontalAlignment='center')
assert(isequal(l.XData([1 401]),[-5 5]))
fprintf('%.4f %.8f\n',[x(j);y(j)])

%% 【31】 放大末位的分界线
fig = figure;
ax = axes(fig);
t = (-160:2:720)/1000;
x = 1.0105+t/1e6;
y = atan(x-1)+x-1.021;
l = plot(ax,t,1e6*y,LineWidth=3);
style902(ax,'根在 1.0105 的哪一侧','t','v', ...
    [-0.18 0.75],[-0.85 1.3],[-0.1 0 0.1 0.3 0.5 0.6], ...
    [-0.6 -0.2 0 0.4 0.8 1.2])
j = [81 131 181];
fprintf('%.7f %.6f\n',[x(j);1e6*y(j)])
