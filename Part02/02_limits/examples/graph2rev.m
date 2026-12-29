%% 【01】 同样的三笔读数
fig = figure;
ax = axes(fig);
t = [0 1 2];
s = [0 2 4];
p = @(t) 2*t;
q = @(t) 2*t+t.*(t-1).*(t-2);
u = (0:400)/200;
b = plot(ax,u,p(u),'--',LineWidth=4,Color='#1467AA');
hold(ax,'on')
c = plot(ax,u,q(u),LineWidth=4,Color='#C45113');
plot(ax,t,s,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'位置记录与两个候选模型','t (s)','s (mm)', ...
    [-0.2 2.3],[-0.5 4.6],0:0.25:2,0:0.5:4)
leg = legend(ax,[b c],{'直线 p','曲线 q'},FontSize=19);
leg.ItemTokenSize = [60 18];
leg.Units = 'normalized';
leg.Position = [0.25 0.69 0.18 0.12];
fprintf('%g %g %g\n',[t;p(t);q(t)])

%% 【02】 取样方向与点值
fig = figure;
ax = axes(fig);
g = @(x) 2+1./(x-1).^2;
x = [-3.5:0.01:0.6 NaN 1.4:0.01:2 NaN 2:0.01:5.5];
plot(ax,x,g(x),LineWidth=4)
hold(ax,'on')
plot(ax,2,3,'ko',MarkerSize=14,MarkerFaceColor='w',LineWidth=2.5)
p = plot(ax,2,4,'ko',MarkerSize=12,MarkerFaceColor='k');
style206(ax,'看曲线走向，再看给定的点值','x','y', ...
    [-3.5 5.5],[-0.8 7.6],-3:5,0:7)
fprintf('%.3f %.3f %g\n',g([1.5 2.5]),p.YData)

%% 【03】 跳跃的两侧
fig = figure;
ax = axes(fig);
a = [-2 1];
b = [1 4];
p = plot(ax,a,a+1,LineWidth=4);
hold(ax,'on')
q = plot(ax,b,b-2,LineWidth=4);
plot(ax,1,2,'ko',MarkerSize=14,MarkerFaceColor='w',LineWidth=2.5)
plot(ax,1,-1,'ko',MarkerSize=12,MarkerFaceColor='k')
style206(ax,'同一横坐标上的两条支路','x','y', ...
    [-2.5 4.5],[-1.8 2.8],-2:4,-1:2)
fprintf('%g %g\n',p.YData(end),q.YData(1))

%% 【04】 振荡量的上下界
fig = figure;
ax = axes(fig);
x = [(-1200:-30)/2000 (30:1200)/2000];
y = 1+x.^2.*sin(1./x);
a = x<0;
z = [x(a) NaN x(~a)];
w = [y(a) NaN y(~a)];
plot(ax,z,w,LineWidth=3.5,Color='#0068B5')
hold(ax,'on')
plot(ax,z,1+z.^2,'--',LineWidth=3,Color='#B44510')
plot(ax,z,1-z.^2,'--',LineWidth=3,Color='#B44510')
plot(ax,0,1,'ko',MarkerSize=12,MarkerFaceColor='w',LineWidth=2)
style206(ax,'橙色虚线夹住蓝色曲线','x','y', ...
    [-0.68 0.68],[-0.15 1.52],-0.6:0.2:0.6,0:0.2:1.4)
fprintf('%d %d\n',all(1-x.^2<=y),all(y<=1+x.^2))

%% 【05】 按方向核对两条渐近线
fig = figure;
ax = axes(fig);
r = @(x) 1+2./(x-2);
x = [-8:0.01:1.8 NaN 2.2:0.01:12];
plot(ax,x,r(x),LineWidth=4)
hold(ax,'on')
plot(ax,[2 2],[-6 8],'--',Color='#B34411',LineWidth=3)
plot(ax,[-8 12],[1 1],'--',Color='#B34411',LineWidth=3)
style206(ax,'在两条虚线附近，哪一个量走向无穷','x','y', ...
    [-8.7 12.7],[-6 8],-8:2:12,-5:7)
fprintf('%g %g\n',r([1.9 2.1 -198 202]))

%% 【06】 尖角两侧与对称割线
fig = figure;
ax = axes(fig);
x = [-1 2 3 4 7];
y = 1+abs(x-3);
plot(ax,x,y,LineWidth=4)
hold(ax,'on')
plot(ax,x([2 4]),y([2 4]),'--',Color='#B34411',LineWidth=3)
plot(ax,x(2:4),y(2:4),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'橙色割线跨过了蓝线的折角','x','y', ...
    [-1.5 7.5],[-0.7 5.6],-1:7,0:5)
q = diff(y(2:4))./diff(x(2:4));
c = (y(4)-y(2))/(x(4)-x(2));
fprintf('%g %g %g\n',q,c)

%% 【07】 实立方根与竖直切线
fig = figure;
ax = axes(fig);
x = ((-1200:1200)/1000).^3;
y = nthroot(x,3);
plot(ax,x,y,LineWidth=4)
hold(ax,'on')
plot(ax,[-1 0 1],[-1 0 1],'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'实立方根在原点两侧的走向','x','y', ...
    [-1.9 1.9],[-1.4 1.4],-1.5:0.5:1.5,-1:0.5:1)
h = [-1 -0.001 0.001 1];
r = nthroot(h,3);
fprintf('%g %g %g\n',[h;r;r./h])

%% 【08】 三处特殊位置
fig = figure;
ax = axes(fig);
a = (-700:-200)/100;
b = (-200:95)/100;
c = (105:700)/100;
plot(ax,[-7 -3],[-1 -1],'--',Color='#BD5111',LineWidth=3)
hold(ax,'on')
plot(ax,[3 7],[1 1],'--',Color='#BD5111',LineWidth=3)
plot(ax,[a NaN b NaN c], ...
    [-1-2./(a+1) NaN 3+3./(b-1) NaN 1+2./(c-1)], ...
    Color='#1467AA',LineWidth=4)
o = plot(ax,[-2 3],[2 2],'ko',MarkerSize=13, ...
    MarkerFaceColor='w',LineWidth=3);
p = plot(ax,[-2 3],[1 4],'ko',MarkerFaceColor='k',MarkerSize=11);
style206(ax,'沿曲线读数','x','y',[-7 7],[-4.6 5.7],-6:6,-4:5)
fprintf('%g %g\n',[o.XData p.XData;o.YData p.YData])

%% 【09】 按条件拼接三支曲线
fig = figure;
ax = axes(fig);
a = (-700:-105)/100;
b = (-95:200)/100;
c = (200:700)/100;
x = [a NaN b NaN c];
y = [-2-2./(a+1) NaN 4-3./(b+1) NaN 1./(c-1)];
plot(ax,x,y,Color='#1467AA',LineWidth=4)
hold(ax,'on')
o = plot(ax,2,3,'ko',MarkerSize=13,MarkerFaceColor='w',LineWidth=3);
p = plot(ax,2,1,'ko',MarkerSize=11,MarkerFaceColor='k');
style206(ax,'在同一横坐标保留两个高度','x','y', ...
    [-7 7],[-4.5 5.7],-6:6,-4:5)
fprintf('%g %g\n',[o.XData p.XData;o.YData p.YData])

%% 【10】 分支与垂直渐近线
fig = figure;
ax = axes(fig);
r = (1:700)/100;
f = @(x) (2+cos(x-1))./(x-1).^2;
p = plot(ax,1-r,f(1-r),LineWidth=4);
hold(ax,'on')
q = plot(ax,1+r,f(1+r),LineWidth=4,Color=p.Color);
plot(ax,[1 1],[-0.7 7.1],'--',Color='#AE440A',LineWidth=3)
style206(ax,'分开绘制两侧的曲线','x','y', ...
    [-6.6 8.6],[-1 7.5],-6:1:8,-0.5:0.5:7)
ax.YLabel.HorizontalAlignment = 'right';
ax.YLabel.Position(1) = -0.3;
k = [100 300];
x = [p.XData(k) q.XData(k)];
y = [p.YData(k) q.YData(k)];
fprintf('%g %.5f\n',[x;y])

%% 【11】 根式差的两个远端
fig = figure;
ax = axes(fig);
x = (-600:600)/100;
y = sqrt((x+2).^2+1)-sqrt((x-1).^2+1);
plot(ax,[-6.1 6.1],[3 3],'--',Color='#AE440A',LineWidth=3)
hold(ax,'on')
plot(ax,[-6.1 6.1],[-3 -3],'--',Color='#AE440A',LineWidth=3)
p = plot(ax,x,y,Color='#00629C',LineWidth=4);
k = [1 301 901 1201];
plot(ax,x(k),y(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'向左与向右，分别读出曲线的去向','x','y', ...
    [-6.7 6.7],[-3.8 3.8],-6:1:6,-3:1:3)
fprintf('%g %.5f\n',[p.XData(k);p.YData(k)])

%% 【12】 区分跳跃和缺口
fig = figure;
ax = axes(fig);
t = (0:200)/100;
p = plot(ax,-1-t.^2,1+t,LineWidth=4);
hold(ax,'on')
q = plot(ax,[-1 2],[5 2],LineWidth=4);
r = plot(ax,2+t,2+t.^2,LineWidth=4,Color='#753B91');
plot(ax,[-1 2],[1 2],'ko',MarkerSize=14, ...
    MarkerFaceColor='w',LineWidth=3)
plot(ax,-1,5,'ko',MarkerSize=12,MarkerFaceColor='k')
style206(ax,'左接头有两个高度，右接头缺一个点','x','y', ...
    [-5.6 4.6],[-0.8 6.6],-5:1:4,0:1:6)
fprintf('%g %g %g\n',[-1 p.YData(1) q.YData(1)])
fprintf('%g %g %g\n',[2 q.YData(end) r.YData(1)])

%% 【13】 从接头读单侧连续性
fig = figure;
ax = axes(fig);
x = (0:100)/100;
p = plot(ax,x,1+x.^2,LineWidth=4);
hold(ax,'on')
q = plot(ax,[1 3],[4 2],LineWidth=4);
r = plot(ax,[3 5],[2 4],LineWidth=4,Color='#753B91');
s = plot(ax,[5 7.2],[1 1],LineWidth=4,Color='#006956');
a = [1 3 5];
b = [p.YData(end) q.YData(end) s.YData(1)];
plot(ax,[1 5],[4 4],'ko',MarkerSize=14, ...
    MarkerFaceColor='w',LineWidth=3)
plot(ax,[0 a],[1 b],'ko',MarkerSize=12,MarkerFaceColor='k')
style206(ax,'把接头的点值分别与两侧比较','x','y', ...
    [-0.7 7],[-0.6 4.8],0:1:6,0:0.5:4.5)
u = [p.YData(end) q.YData(end) r.YData(end)];
v = [q.YData(1) r.YData(1) s.YData(1)];
fprintf('%g %g %g %g\n',[a;u;b;v])

%% 【14】 在同一轴上核验切点
fig = figure;
ax = axes(fig);
x = (100:270)/100;
p = plot(ax,x,x.^3-3*x,LineWidth=4);
hold(ax,'on')
q = plot(ax,x,2+9*(x-2),'--',Color='#B33D00',LineWidth=4);
plot(ax,2,2,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'三次曲线和切点处的直线','x','y', ...
    [-0.3 3],[-8.5 13.5],0:0.25:2.75,-8:2:12)
k = ismember(x,[1.5 2 2.5]);
u = p.YData(k);
v = q.YData(k);
fprintf('%g %g %g %g\n',[x(k);u;v;u-v])

%% 【15】 单峰曲线上的三点
fig = figure;
ax = axes(fig);
x = (-200:400)/100;
p = plot(ax,x,3-(x-1).^2/2,LineWidth=4);
hold(ax,'on')
k = ismember(x,[-1 1 3]);
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'单峰曲线上的三点','x','y', ...
    [-2.4 4.4],[-2 3.8],-2:0.5:4,-1.5:0.5:3)
fprintf('%g %g\n',[x(k);p.YData(k)])

%% 【16】 同一横坐标处的斜率
fig = figure;
ax = axes(fig);
x = (-200:400)/100;
p = plot(ax,x,1-x,LineWidth=4);
hold(ax,'on')
k = ismember(x,[-1 1 3]);
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'同一横坐标处的斜率','x','y', ...
    [-2.4 4.4],[-3.8 3.8],-2:0.5:4,-3:1:3)
fprintf('%g %g\n',[x(k);p.YData(k)])

%% 【17】 三次曲线上的三点
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
p = plot(ax,x,3*x-x.^3,LineWidth=4);
hold(ax,'on')
k = ismember(x,[-1 0 1]);
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'三次曲线上的三点','x','y', ...
    [-2.4 2.4],[-2.8 2.8],-2:0.5:2,-2:0.5:2)
fprintf('%g %g\n',[x(k);p.YData(k)])

%% 【18】 先降后升再下降时的斜率
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
p = plot(ax,x,3-3*x.^2,LineWidth=4);
hold(ax,'on')
k = ismember(x,[-1 0 1]);
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'先降后升再下降时的斜率','x','y', ...
    [-2.4 2.4],[-10 4.5],-2:0.5:2,-9:1:3)
fprintf('%g %g\n',[x(k);p.YData(k)])

%% 【19】 抛物线和直线相接
fig = figure;
ax = axes(fig);
u = (-300:100)/100;
v = (100:400)/100;
p = plot(ax,u,(u+1).^2/2,LineWidth=4);
hold(ax,'on')
q = plot(ax,v,3-v,LineWidth=4);
plot(ax,1,2,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'两段曲线的接头','x','y', ...
    [-3.5 4.5],[-1.6 2.8],-3:0.5:4,-1:0.5:2)
fprintf('%g %g\n',u(end),p.YData(end),v(1),q.YData(1))

%% 【20】 同一横坐标处的两个空圈
fig = figure;
ax = axes(fig);
u = (-300:100)/100;
v = (100:400)/100;
plot(ax,u,u+1,LineWidth=4)
hold(ax,'on')
plot(ax,v,-ones(size(v)),LineWidth=4)
p = plot(ax,[1 1],[2 -1],'ko',MarkerSize=12, ...
    MarkerFaceColor='w',LineWidth=3);
style206(ax,'接头左右的斜率','x','m', ...
    [-3.5 4.5],[-2.6 2.8],-3:0.5:4,-2:0.5:2)
fprintf('%g %g\n',[p.XData;p.YData])

%% 【21】 根式高度和斜率的端点
fig = figure;
ax = axes(fig);
u = [linspace(4,0.5,351) 2.^(-2:-1:-7) 0];
x = 3-u;
p = plot(ax,x,sqrt(6-2*x),LineWidth=4);
hold(ax,'on')
v = x(x<3);
q = plot(ax,v,-1./sqrt(6-2*v),'--',LineWidth=4,Color='#B33D00');
plot(ax,3,0,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'根式函数和它的导函数','x','y', ...
    [-1.4 3.6],[-5.5 3.9],-1:0.5:3,-5:1:3)
legend(ax,[p q],{'原函数','导函数'},Location='southwest',FontSize=19)
fprintf('%g %g\n',x(end),p.YData(end),v(end),q.YData(end))

%% 【22】 分开画竖直渐近线两侧的曲线
fig = figure;
ax = axes(fig);
u = (-500:95)/100;
v = (105:700)/100;
f = @(x) (x+2)./(x-1);
plot(ax,u,f(u),LineWidth=4,Color='#005CAB')
hold(ax,'on')
plot(ax,v,f(v),LineWidth=4,Color='#005CAB')
xline(ax,1,'--',LineWidth=2.5)
yline(ax,1,'--',LineWidth=2.5)
a = [-1 3];
p = plot(ax,a,f(a),'ko',MarkerFaceColor='k',MarkerSize=10);
style206(ax,'两条渐近线和两支曲线','x','y', ...
    [-5.5 7.5],[-5.8 7.8],-5:1:7,-5:1:7)
fprintf('%g %g\n',[a;p.YData])

%% 【23】 竖直渐近线两侧的斜率
fig = figure;
ax = axes(fig);
u = (-500:95)/100;
v = (105:700)/100;
m = @(x) -3./(x-1).^2;
plot(ax,u,m(u),LineWidth=4,Color='#B33D00')
hold(ax,'on')
plot(ax,v,m(v),LineWidth=4,Color='#B33D00')
xline(ax,1,'--',LineWidth=2.5)
a = [-1 3];
p = plot(ax,a,m(a),'ko',MarkerFaceColor='k',MarkerSize=10);
style206(ax,'两侧斜率的符号和远处趋势','x','m', ...
    [-5.5 7.5],[-6.4 1.4],-5:1:7,-6:1:1)
fprintf('%g %g\n',[a;p.YData])

%% 【24】 沿曲线检查三个特殊位置
fig = figure;
ax = axes(fig);
x = [(-250:-100)/100 ((-100:100)/100).^3 (100:250)/100];
x = unique(x);
f = @(z) nthroot(z,3)+abs(z-1);
u = x(x<=-1);
v = x(x>=-1);
plot(ax,u,f(u),LineWidth=4,Color='#005CAB')
hold(ax,'on')
plot(ax,v,f(v),LineWidth=4,Color='#005CAB')
q = plot(ax,-1,f(-1),'ko',MarkerSize=12, ...
    MarkerFaceColor='w',LineWidth=3);
p = plot(ax,[-1 0 1],[2 f(0) f(1)],'ko', ...
    MarkerFaceColor='k',MarkerSize=10);
style206(ax,'实立方根、绝对值与一处改值','x','y', ...
    [-2.8 2.8],[-0.7 3.6],-2.5:0.5:2.5,0:0.5:3)
fprintf('%g %g\n',[q.XData p.XData;q.YData p.YData])

%% 【25】 三条曲线的配对
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
p = plot(ax,x,x.^2-1,'--',Color='#B33D00',LineWidth=4);
hold(ax,'on')
q = plot(ax,x,x.^3/3-x,'-',Color='#005CAB',LineWidth=4);
r = plot(ax,x,2*x,'-.',Color='#0F7253',LineWidth=4);
style206(ax,'三条曲线的升降和零点','x','y', ...
    [-2.4 2.4],[-4.5 5.8],-2:0.5:2,-4:1:5)
legend(ax,[p q r],{'甲','乙','丙'}, ...
    Orientation='horizontal',Location='northwest',FontSize=19)
k = ismember(x,[-1 0 1]);
v = [p.YData(k);q.YData(k);r.YData(k)];
fprintf('%g %g %.4f %g\n',[x(k);v])

%% 【26】 逐支上升和跨支比较
fig = figure;
ax = axes(fig);
u = (-500:0)/100;
v = (0:500)/100;
plot(ax,u,1./(1-u),LineWidth=4)
hold(ax,'on')
plot(ax,v,2-2./(1+v),LineWidth=4)
plot(ax,[0 0],[1 0],'ko',MarkerFaceColor='w',MarkerSize=12,LineWidth=3)
a = [-1 0.25];
p = plot(ax,a,[1/(1-a(1)) 2-2/(1+a(2))], ...
    'ko',MarkerFaceColor='k',MarkerSize=10);
style206(ax,'逐支上升的两条曲线','x','y', ...
    [-5.6 5.6],[-0.4 2.3],-5:1:5,0:0.25:2)
fprintf('%g %g\n',[a;p.YData])

%% 【27】 六笔缓冲区占用记录
fig = figure;
ax = axes(fig);
t = 0:2:10;
p = [75 65 45 35 35 15];
q = plot(ax,t,p,'k--o',MarkerFaceColor='k',MarkerSize=10,LineWidth=3);
style206(ax,'缓冲区占用率（模拟）','t/ms','p/%', ...
    [-1 11],[-10 90],0:1:10,0:10:80)
k = 3:5;
fprintf('%g %g\n',[t(k);q.YData(k)])

%% 【28】 六个时刻的占用率变化估计
fig = figure;
ax = axes(fig);
t = 0:2:10;
p = [75 65 45 35 35 15];
a = [1 1 2 3 4 5];
b = [2 3 4 5 6 6];
m = (p(b)-p(a))./(t(b)-t(a));
plot(ax,t([1 6]),m([1 6]),'s',MarkerSize=13, ...
    MarkerFaceColor='#B33D00',MarkerEdgeColor='#B33D00')
hold(ax,'on')
q = plot(ax,t(2:5),m(2:5),'o',MarkerSize=12, ...
    MarkerFaceColor='#005CAB',MarkerEdgeColor='#005CAB');
style206(ax,'每毫秒占用率的变化估计','t/ms','百分点/ms', ...
    [-1 11],[-11 2],0:1:10,-10:1:1)
k = 2:4;
fprintf('%g %g\n',[q.XData(k);q.YData(k)])

%% 【29】 模拟加热和冷却过程
fig = figure;
ax = axes(fig);
t = (0:800)/100;
T = @(s) 2*s-s.^2/4;
plot(ax,t,T(t),LineWidth=4)
hold(ax,'on')
u = 0:8;
p = plot(ax,u,T(u),'ko',MarkerFaceColor='k',MarkerSize=9);
style206(ax,'相对初温的温升（模拟）','t/min','T/℃', ...
    [-0.8 8.8],[-0.6 4.8],0:1:8,0:0.5:4)
k = [3 5 7];
fprintf('%g %g %g\n',[u(k);p.YData(k-1);p.YData(k+1)])

%% 【30】 温升曲线的三段割线
fig = figure;
ax = axes(fig);
t = (0:800)/100;
T = @(s) 2*s-s.^2/4;
plot(ax,t,T(t),LineWidth=4)
hold(ax,'on')
for a = [2 4 6]
    x = a+[-1 1];
    p = plot(ax,x,T(x),'--o',LineWidth=3.5,Color='#B33D00', ...
        MarkerSize=9,MarkerFaceColor='#B33D00');
    fprintf('%g %g\n',a,diff(p.YData)/diff(p.XData))
end
style206(ax,'左、右各取一分钟','t/min','T/℃', ...
    [-0.8 8.8],[-0.6 4.8],0:1:8,0:0.5:4)

%% 【31】 孤立的点值和区间高度
fig = figure;
ax = axes(fig);
a = -1:0.5:1;
hold(ax,'on')
for j = 1:numel(a)-1
    plot(ax,a(j:j+1),[-1 -1],LineWidth=4,Color='#005CAB')
end
plot(ax,a,-ones(size(a)),'ko',MarkerSize=12, ...
    MarkerFaceColor='w',LineWidth=3)
v = floor(2*a)+floor(-2*a);
p = plot(ax,a,v,'ko',MarkerFaceColor='k',MarkerSize=10);
style206(ax,'两个下取整之和','x','F', ...
    [-1.2 1.2],[-1.45 0.6],-1:0.25:1,-1.25:0.25:0.5)
fprintf('%g %g\n',[a(2:4);p.YData(2:4)])
