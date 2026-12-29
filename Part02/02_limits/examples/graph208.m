%% 【01】 从五处切线读取斜率
fig = figure;
ax = axes(fig);
x = (-112:512)/100;
f = @(x) 3-(x-2).^2/2;
plot(ax,x,f(x),LineWidth=4)
hold(ax,'on')
a = 0:4;
m = [2 1 0 -1 -2];
for k = 1:5
    d = [-0.4 0.4];
    plot(ax,a(k)+d,f(a(k))+m(k)*d,Color='#C34E12',LineWidth=4)
end
p = plot(ax,a,f(a),'ko',MarkerFaceColor='k',MarkerSize=9);
style206(ax,'上图　曲线和五条短切线','x','y', ...
    [-1.5 5.5],[-2.4 3.9],-1:0.5:5,-2:0.5:3.5)
fprintf('%g %g\n',[p.XData;p.YData])

%% 【02】 把斜率描在同一横坐标处
fig = figure;
ax = axes(fig);
a = 0:4;
m = [2 1 0 -1 -2];
plot(ax,a,m,'--',LineWidth=3.5,Color='#8B3492')
hold(ax,'on')
p = plot(ax,a,m,'ko',MarkerFaceColor='k',MarkerSize=10);
style206(ax,'下图　原图切线的斜率成为纵坐标','x','m', ...
    [-1.5 5.5],[-2.9 2.9],-1:0.5:5,-2.5:0.5:2.5)
fprintf('%g %g\n',[p.XData;p.YData])

%% 【03】 三次曲线与导函数
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
f = @(x) x.^3-3*x+2;
df = @(x) 3*x.^2-3;
p = plot(ax,x,f(x),LineWidth=4);
hold(ax,'on')
q = plot(ax,x,df(x),'--',LineWidth=4);
a = [-1 1];
plot(ax,a,f(a),'ko',MarkerFaceColor='k',MarkerSize=17)
plot(ax,a,df(a),'kd',MarkerFaceColor='#F2B134',MarkerSize=12)
style206(ax,'找原曲线的水平切线，再读导函数的零点','x','y', ...
    [-2.7 2.7],[-4.6 12.5],-2:0.5:2,-4:2:10)
legend(ax,[p q],{'原函数','导函数'},Location='northwest',FontSize=19)
fprintf('%g %g %g\n',[a;f(a);df(a)])

%% 【04】 根式的起点
fig = figure;
ax = axes(fig);
t = (0:200)/100;
p = plot(ax,1+t.^2,t,LineWidth=4);
hold(ax,'on')
q = plot(ax,1+t(2:end).^2,1./(2*t(2:end)),'--',LineWidth=4);
plot(ax,1,0,'ko',MarkerSize=10,MarkerFaceColor='k')
style206(ax,'起点有函数值，右侧的斜率却没有有限上限','x','y', ...
    [-0.6 5.6],[-0.6 3.5],0:0.5:5,0:0.5:3)
legend(ax,[p q],{'原函数','导函数'},Location='northeast',FontSize=19)
fprintf('%g %g\n',[q.XData([1 25 100]);q.YData([1 25 100])])

%% 【05】 在尖角两边分别画导函数
fig = figure;
ax = axes(fig);
x = [-1 1 1 3];
m = [-1 -1 1 1];
p = plot(ax,x(1:2),m(1:2),LineWidth=4);
hold(ax,'on')
q = plot(ax,x(3:4),m(3:4),Color=p.Color,LineWidth=4);
plot(ax,[1 1],[-1 1],'ko',MarkerSize=13, ...
    MarkerFaceColor='w',LineWidth=3)
style206(ax,'同一个横坐标，两边都不能把空心点填实','x','m', ...
    [-1.5 3.5],[-1.8 1.8],-1:0.5:3,-1.5:0.5:1.5)
assert(p.XData(end)==q.XData(1))
fprintf('%g %g\n',[x;m])

%% 【06】 逐级放大后仍留下的折角
fig = figure;
ax = axes(fig);
z = (-100:100)/100;
r = 1;
p = plot(ax,z,(r*z).^2/r,LineWidth=4);
hold(ax,'on')
r = 0.1;
q = plot(ax,z,(r*z).^2/r,'--',LineWidth=4);
s = plot(ax,z,abs(r*z)/r,':',LineWidth=5,Color='#752884');
style206(ax,'把横向距离和高度差同时除以观察半径','z','w', ...
    [-2.2 2.2],[-0.55 1.65],-2:0.5:2,-0.5:0.25:1.5)
daspect(ax,[1 1 1])
legend(ax,[p q s],{'平方，半径 1','平方，半径 0.1','绝对值，两次重合'}, ...
    Location='northwest',Orientation='vertical',FontSize=18)
fprintf('%g %g %g %g\n',[z(151);p.YData(151);q.YData(151);s.YData(151)])

%% 【07】 原函数和前两阶导函数
fig = figure;
ax = axes(fig);
x = (-160:160)/100;
p = plot(ax,x,x.^3-3*x+2,LineWidth=4);
hold(ax,'on')
q = plot(ax,x,3*x.^2-3,'--',LineWidth=4);
s = plot(ax,x,6*x,':',LineWidth=5,Color='#7C288A');
style206(ax,'一阶导数是高度，还是斜率','x','y', ...
    [-2 2],[-11 13],-1.5:0.5:1.5,-10:2:12)
legend(ax,[p q s],{'原函数','一阶导函数','二阶导函数'}, ...
    Location='northwest',FontSize=18)
k = [61 161 261];
fprintf('%g %g %g %g\n',[x(k);p.YData(k);q.YData(k);s.YData(k)])

%% 【08】 等间隔的五个读图点
fig = figure;
ax = axes(fig);
x = (-160:160)/64;
p = plot(ax,x,3-x.^2/2,LineWidth=4);
k = ismember(x,-2:2);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'等间隔的五个读图点','x','y', ...
    [-2.8 2.8],[-0.7 3.6],-2.5:0.5:2.5,-0.5:0.5:3)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【09】 两个转弯处和中间的斜坡
fig = figure;
ax = axes(fig);
x = (-144:144)/64;
p = plot(ax,x,1+(x.^3-3*x)/2,LineWidth=4);
k = ismember(x,-2:2);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'两个转弯处和中间的斜坡','x','y', ...
    [-2.6 2.6],[-1.8 3.8],-2:0.5:2,-1.5:0.5:3.5)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【10】 三条曲线配三种斜率描述
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
p = plot(ax,x,4+x/2,LineWidth=4);
hold(ax,'on')
q = plot(ax,x,1-x.^2/2,'--',LineWidth=4);
r = plot(ax,x,abs(x)-4,'-.',LineWidth=4,Color='#722F96');
style206(ax,'三条曲线配三种斜率描述','x','y', ...
    [-2.5 2.5],[-4.7 7.3],-2:0.5:2,-4:7)
legend(ax,[p q r],{'甲','乙','丙'},Location='northwest', ...
    Orientation='horizontal',FontSize=19)
k = ismember(x,[-1 0 1]);
fprintf('%g %.1f %.1f %.1f\n',[x(k);p.YData(k);q.YData(k);r.YData(k)])

%% 【11】 山峰两侧的坡度
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
p = plot(ax,x,4./(1+x.^2),LineWidth=4);
k = ismember(x,[-2 -1 0 1 2]);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'山峰两侧的坡度','x','y', ...
    [-3.4 3.4],[-0.6 4.7],-3:0.5:3,0:0.5:4)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【12】 双谷之间的小峰
fig = figure;
ax = axes(fig);
x = (-160:160)/100;
p = plot(ax,x,(x.^2-1).^2,LineWidth=4);
k = ismember(x,[-1 -0.5 0 0.5 1]);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'双谷之间的小峰','x','y', ...
    [-1.85 1.85],[-0.4 2.9],-1.5:0.5:1.5,0:0.5:2.5)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【13】 经过原点的两段弯道
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
p = plot(ax,x,2*x./(1+x.^2),LineWidth=4);
k = ismember(x,[-2 -1 0 1 2]);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'经过原点的两段弯道','x','y', ...
    [-3.4 3.4],[-1.4 1.4],-3:0.5:3,-1:0.25:1)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【14】 圆弧两端的走向
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
p = plot(ax,x,sqrt(9-x.^2),LineWidth=4);
k = ismember(x,[-3 -2 0 2 3]);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'圆弧两端的走向','x','y', ...
    [-3.4 3.4],[-0.45 3.5],-3:0.5:3,0:0.5:3)
daspect(ax,[1 1 1])
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【15】 中央变平的一段曲线
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
p = plot(ax,x,2+x.^3/4,LineWidth=4);
k = ismember(x,-2:2);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'中央变平的一段曲线','x','y', ...
    [-2.4 2.4],[-0.55 4.7],-2:0.5:2,0:0.5:4)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【16】 弧线接上斜直线
fig = figure;
ax = axes(fig);
x = (-150:300)/100;
y = x.^2+1;
right = x>1;
y(right) = 3-x(right);
p = plot(ax,x,y,LineWidth=4);
k = ismember(x,[-1 0 1 2 3]);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'弧线接上斜直线','x','y', ...
    [-1.85 3.45],[-0.6 3.8],-1.5:0.5:3,0:0.5:3.5)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【17】 有两段平台的折线
fig = figure;
ax = axes(fig);
x = [-3 -2 -1 1 2 3];
y = [1 3 3 -1 -1 2];
p = plot(ax,x,y,LineWidth=4);
k = ismember(x,-3:3);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'有两段平台的折线','x','y', ...
    [-3.5 3.5],[-1.7 3.8],-3:0.5:3,-1.5:0.5:3.5)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【18】 中央急降的曲线
fig = figure;
ax = axes(fig);
x = (-1000:3000)/1000;
p = plot(ax,x,2-nthroot(x-1,3),LineWidth=4);
k = ismember(x,[0 0.875 1 1.125 2]);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'中央急降的曲线','x','y', ...
    [-1.4 3.4],[-0.45 3.8],-1:0.5:3,0:0.5:3.5)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【19】 薄膜厚度随时间的变化
fig = figure;
ax = axes(fig);
x = (0:600)/100;
p = plot(ax,x,15+60*x.^2./(4+x.^2),LineWidth=4);
k = ismember(x,[0 1 2 4 6]);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'薄膜厚度随时间的变化','t (s)','H (nm)', ...
    [-0.5 6.6],[-8 79],0:0.5:6,0:10:70)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【20】 充电时的容量读数
fig = figure;
ax = axes(fig);
x = (0:400)/10;
p = plot(ax,x,100-80*2.^(-x/10),LineWidth=4);
k = ismember(x,0:10:40);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'充电时的容量读数','t (min)','C (%)', ...
    [-3 44],[-10 109],0:5:40,0:10:100)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【21】 转速与单件耗能
fig = figure;
ax = axes(fig);
x = (100:500)/100;
p = plot(ax,x,1+(x-3).^2/4,LineWidth=4);
k = ismember(x,1:5);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'转速与单件耗能（横轴每单位为千转每分钟）','n','E (kJ)', ...
    [-0.4 5.5],[-0.25 2.4],0:0.5:5,0:0.25:2.25)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【22】 一天内的模拟气温
fig = figure;
ax = axes(fig);
x = (0:2400)/100;
p = plot(ax,x,22-6*cos(pi*(x-4)/12),LineWidth=4);
k = ismember(x,[0 4 10 16 22 24]);
hold(ax,'on')
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'一天内的模拟气温','t (h)','T (°C)', ...
    [-2 26],[-3 33],0:2:24,0:4:32)
fprintf('%g %.4f\n',[x(k);p.YData(k)])

%% 【23】 在抛物线的同一点放大
fig = figure;
ax = axes(fig);
u = (-128:128)/128;
f = @(x) 2*x.^2-1;
w = @(r) (f(1+r*u)-f(1))/r;
p = plot(ax,u,w(1),LineWidth=4);
hold(ax,'on')
q = plot(ax,u,w(1/8),'--',LineWidth=4);
style206(ax,'在抛物线的同一点放大','u','w', ...
    [-1.2 1.2],[-4.7 6.8],-1:0.25:1,-4:6)
legend(ax,[p q],{'r = 1','r = 1/8'},Location='northwest',FontSize=19)
k = [1 129 257];
fprintf('%g %.5f %.5f\n',[u(k);p.YData(k);q.YData(k)])

%% 【24】 在三次曲线的同一点放大
fig = figure;
ax = axes(fig);
u = (-128:128)/128;
f = @(x) x.^3/2;
w = @(r) (f(1+r*u)-f(1))/r;
p = plot(ax,u,w(1),LineWidth=4);
hold(ax,'on')
q = plot(ax,u,w(1/8),'--',LineWidth=4);
style206(ax,'在三次曲线的同一点放大','u','w', ...
    [-1.2 1.2],[-1.9 4.1],-1:0.25:1,-1.5:0.5:3.5)
legend(ax,[p q],{'r = 1','r = 1/8'},Location='northwest',FontSize=19)
k = [1 129 257];
fprintf('%g %.5f %.5f\n',[u(k);p.YData(k);q.YData(k)])

%% 【25】 翻转后沿横坐标比斜率
fig = figure;
ax = axes(fig);
r = (0:300)/100;
x = r.^2-1;
p = plot(ax,x,3-r,LineWidth=3.5);
hold(ax,'on')
j = r>0;
q = plot(ax,x(j),-1./(2*r(j)),'--',LineWidth=4);
plot(ax,-1,3,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'在根号左端分别检查两条曲线','x','y', ...
    [-2 9],[-3.5 4],-1:8,-3:3)
legend(ax,[p q],{'原函数','导函数'},Location='northeast',FontSize=18)
k = [100 200 300];
fprintf('%g %.6f\n',[q.XData(k);q.YData(k)])

%% 【26】 给两条线各留一个断口
fig = figure;
ax = axes(fig);
x = (-500:500)/100;
u = nan(size(x)); v = u;
j = x~=0;
u(j) = x(j)+4./x(j);
v(j) = 1-4./x(j).^2;
p = plot(ax,x,u,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,v,'--',LineWidth=4);
k = abs(x)==2;
plot(ax,x(k),u(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'同一横坐标上的曲线高度与斜率','x','y', ...
    [-5.6 5.6],[-9 10],-5:5,-8:2:8)
legend(ax,[p q],{'原函数','导函数'},Location='northwest',FontSize=18)
fprintf('%g %g %g\n',[x(k);u(k);v(k)])

%% 【27】 两个零分别属于哪一条线
fig = figure;
ax = axes(fig);
x = (-100:150)/100;
p = plot(ax,x,x.^4-4*x,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,4*x.^3-4,'--',LineWidth=4);
style206(ax,'四次曲线与斜率的符号','x','y', ...
    [-1.3 1.8],[-9 11],-1:0.25:1.5,-8:2:10)
legend(ax,[p q],{'原函数','导函数'},Location='northwest',FontSize=18)
k = [101 201 251];
fprintf('%g %g %g\n',[x(k);p.YData(k);q.YData(k)])

%% 【28】 模拟记录中的累计电荷
fig = figure;
ax = axes(fig);
t = 0:2:8;
Q = [0 8 14 18 20];
p = plot(ax,t,Q,'o',MarkerSize=12,MarkerFaceColor='#0072BD');
style206(ax,'各采样时刻的电荷','t / ms','Q / μC', ...
    [-1 9],[-3 23],0:8,0:2:20)
fprintf('%g %g\n',[p.XData;p.YData])

%% 【29】 从五笔电荷估计五处电流
fig = figure;
ax = axes(fig);
t = 0:2:8;
Q = [0 8 14 18 20];
lo = [1 1 2 3 4];
hi = [2 3 4 5 5];
I = (Q(hi)-Q(lo))./(t(hi)-t(lo));
p = plot(ax,t,I,'d',MarkerSize=13,MarkerFaceColor='#0072BD');
style206(ax,'两端用单段，中间跨两段','t / ms','I / mA', ...
    [-1 9],[-0.5 4.8],0:8,0:0.5:4)
fprintf('%g %.1f\n',[p.XData;p.YData])

%% 【30】 把区间温差配回采样时刻
fig = figure;
ax = axes(fig);
t = 0:3:15;
T = [21 30 36 39 40.5 42];
dt = diff(t);
s = diff(T)./dt;
c = (T(3:end)-T(1:end-2))./(dt(1:end-1)+dt(2:end));
v = [s(1) c s(end)];
p = plot(ax,t,v,'o',MarkerSize=12,MarkerFaceColor='#0072BD');
style206(ax,'金属板升温速率的估计','t / s','速率 / (℃/s)', ...
    [-2 17],[-0.4 3.6],0:3:15,0:0.5:3)
fprintf('%g %.2f\n',[p.XData;p.YData])

%% 【31】 非等距温度下的灵敏度
fig = figure;
ax = axes(fig);
T = [0 5 15 20 40];
U = [180 160 140 135 125];
lo = [1 1 2 3 4];
hi = [2 3 4 5 5];
s = (U(hi)-U(lo))./(T(hi)-T(lo));
p = plot(ax,T,s,'o',MarkerSize=12,MarkerFaceColor='#0072BD');
style206(ax,'按实际温差估计灵敏度','T / ℃','灵敏度 / (mV/℃)', ...
    [-5 45],[-4.6 0.8],0:5:40,-4:0.5:0)
fprintf('%g %.4f\n',[p.XData;p.YData])

%% 【32】 两段线在同一横坐标处怎样接续
fig = figure;
ax = axes(fig);
p = plot(ax,[-4 -2 1],[0 2 -1],LineWidth=3.5);
hold(ax,'on')
q = plot(ax,[1 4],[2 3],Color=p.Color,LineWidth=3.5);
u = plot(ax,1,-1,'ko',MarkerFaceColor='k',MarkerSize=12);
v = plot(ax,1,2,'ko',MarkerFaceColor='w',MarkerSize=14,LineWidth=2.2);
style206(ax,'沿折线读出左右两段','x','y', ...
    [-4.6 4.6],[-2 4],-4:4,-1:3)
assert(q.YData(1)==v.YData)
fprintf('%g %g\n',[u.XData v.XData;u.YData v.YData])

%% 【33】 改动一处高度后的折线
fig = figure;
ax = axes(fig);
x = (-300:400)/100;
y = abs(x-1);
y(x==-1) = NaN;
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,-1,2,'ko',MarkerFaceColor='w',MarkerSize=14,LineWidth=2.2);
r = plot(ax,-1,3,'ko',MarkerFaceColor='k',MarkerSize=12);
style206(ax,'原来的位置与实际取值','x','y', ...
    [-3.8 4.8],[-0.8 5],-3:4,0:4)
assert(isnan(p.YData(201)))
fprintf('%g %g %g\n',[q.XData q.YData r.YData])

%% 【34】 在竖直方向检查曲线
fig = figure;
ax = axes(fig);
x = (-4000:4000)/1000;
j = x~=-2;
y = nan(size(x));
y(j) = nthroot(x(j)-1,3)+1./(x(j)+2);
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,1,1/3,'ko',MarkerFaceColor='k',MarkerSize=10);
style206(ax,'同一幅图里的两处陡变','x','y', ...
    [-4.6 4.6],[-5 5],-4:4,-4:4)
k = [5000 5001 5002];
assert(q.XData==1)
fprintf('%.3f %.6f\n',[p.XData(k);p.YData(k)])

%% 【35】 常值段与两条变化曲线
fig = figure;
ax = axes(fig);
x = (-200:100)/100;
y = 2-(x+2).^2/3;
p = plot(ax,[-4 x],[2 y],LineWidth=3.5);
hold(ax,'on')
q = plot(ax,[1 3 5],[0 2 2],LineWidth=3.5,Color=p.Color);
plot(ax,[1 1],[-1 0],'ko',MarkerFaceColor='w',MarkerSize=14,LineWidth=2.2)
r = plot(ax,1,2,'ko',MarkerFaceColor='k',MarkerSize=12);
style206(ax,'三处连接位置','x','y', ...
    [-4.6 5.6],[-2 3],-4:5,-1:2)
fprintf('%g %g %g\n',[p.YData(end) q.YData(1) r.YData])

%% 【36】 放大横坐标 1 附近的曲线
fig = figure;
ax = axes(fig);
f = @(x) x/4+sqrt(abs(x));
a = 1;
z = (-400:400)/400;
p = plot(ax,z,f(a+z)-f(a),LineWidth=3.5);
hold(ax,'on')
r = 1/4;
q = plot(ax,z,(f(a+r*z)-f(a))/r,'--',LineWidth=4);
style206(ax,'局部坐标下的两次观察，a = 1','z','w', ...
    [-2.4 2.4],[-1.6 2.6],-2:0.5:2,-1:0.5:2.5)
legend(ax,[p q],{'半径 1','半径 1/4'},Location='southwest',FontSize=18)
k = [1 401 801];
fprintf('%g %.5f %.5f\n',[z(k);p.YData(k);q.YData(k)])

%% 【37】 放大横坐标 0 附近的曲线
fig = figure;
ax = axes(fig);
f = @(x) x/4+sqrt(abs(x));
a = 0;
z = (-400:400)/400;
p = plot(ax,z,f(a+z)-f(a),LineWidth=3.5);
hold(ax,'on')
r = 1/4;
q = plot(ax,z,(f(a+r*z)-f(a))/r,'--',LineWidth=4);
style206(ax,'局部坐标下的两次观察，a = 0','z','w', ...
    [-2.4 2.4],[-1.6 2.6],-2:0.5:2,-1:0.5:2.5)
legend(ax,[p q],{'半径 1','半径 1/4'},Location='southwest',FontSize=18)
k = [1 401 801];
fprintf('%g %.5f %.5f\n',[z(k);p.YData(k);q.YData(k)])

%% 【38】 以半径 1 比较三个中心
fig = figure;
ax = axes(fig);
g = @(x) nthroot(x.^2-4,3).^2/4;
r = 1;
z = (-400:400)/400;
p = plot(ax,z,(g(-2+r*z)-g(-2))/r,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,z,(g(r*z)-g(0))/r,'--',LineWidth=4);
s = plot(ax,z,(g(2+r*z)-g(2))/r,':',LineWidth=5,Color='#722082');
style206(ax,'三处的局部坐标，半径 1','z','w', ...
    [-1.6 1.6],[-0.6 1.4],-1.5:0.5:1.5,-0.5:0.25:1.25)
legend(ax,[p q s],{'a = −2','a = 0','a = 2'}, ...
    Location='northwest',Orientation='horizontal',FontSize=18)
k = [1 401 801];
fprintf('%g %.5f %.5f %.5f\n',[z(k);p.YData(k);q.YData(k);s.YData(k)])

%% 【39】 以半径 1/4 比较三个中心
fig = figure;
ax = axes(fig);
g = @(x) nthroot(x.^2-4,3).^2/4;
r = 1/4;
z = (-400:400)/400;
p = plot(ax,z,(g(-2+r*z)-g(-2))/r,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,z,(g(r*z)-g(0))/r,'--',LineWidth=4);
s = plot(ax,z,(g(2+r*z)-g(2))/r,':',LineWidth=5,Color='#722082');
style206(ax,'三处的局部坐标，半径 1/4','z','w', ...
    [-1.6 1.6],[-0.6 1.4],-1.5:0.5:1.5,-0.5:0.25:1.25)
legend(ax,[p q s],{'a = −2','a = 0','a = 2'}, ...
    Location='northwest',Orientation='horizontal',FontSize=18)
k = [1 401 801];
fprintf('%g %.5f %.5f %.5f\n',[z(k);p.YData(k);q.YData(k);s.YData(k)])

%% 【40】 比较两处的斜率
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
p = plot(ax,x,x.^2-1,'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,1+x.^3/3-x,'--',LineWidth=4.2, ...
    Color='#B33D00');
style206(ax,'比较两处的斜率','x','y', ...
    [-2.35 2.35],[-1.5 4.6],-2:0.5:2,-1:4)
legend(ax,[p q],{'A','B'}, ...
    Orientation='horizontal',Location='northwest',FontSize=19)
k = [101 201 301];
v = [p.YData(k);q.YData(k)];
fprintf('%g %g %g\n',[x(k);v])

%% 【41】 比较两条曲线的变化
fig = figure;
ax = axes(fig);
x = (-100:300)/100;
p = plot(ax,x,1+x.^2-x.^3/3,'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,2*x-x.^2,'--',LineWidth=4.2, ...
    Color='#B33D00');
style206(ax,'比较两条曲线的变化','x','y', ...
    [-1.4 3.4],[-3.5 4.3],-1:0.5:3,-3:4)
legend(ax,[p q],{'A','B'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [101 151 201];
v = [p.YData(k);q.YData(k)];
fprintf('%g %g %g\n',[x(k);v])

%% 【42】 三条曲线的对应关系
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
p = plot(ax,x,-2+zeros(size(x)),'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,2-x.^2,'--',LineWidth=4.2, ...
    Color='#B33D00');
r = plot(ax,x,-2*x,'-.',LineWidth=4.6, ...
    Color='#0F7253');
style206(ax,'三条曲线的对应关系','x','y', ...
    [-2.4 2.4],[-4.5 6],-2:0.5:2,-4:1:5)
legend(ax,[p q r],{'A','B','C'}, ...
    Orientation='horizontal',Location='northwest',FontSize=19)
k = [101 201 301];
v = [p.YData(k);q.YData(k);r.YData(k)];
fprintf('%g %g %g %g\n',[x(k);v])

%% 【43】 四条曲线的求导次序
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
p = plot(ax,x,3*x,'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,1+x.^3/2-1.5*x,'--',LineWidth=4.2, ...
    Color='#B33D00');
r = plot(ax,x,3+zeros(size(x)),'-.',LineWidth=4.6, ...
    Color='#0F7253');
u = plot(ax,x,1.5*(x.^2-1),':',LineWidth=5.0, ...
    Color='#78249C');
style206(ax,'四条曲线的求导次序','x','y', ...
    [-2.3 2.3],[-6.8 9],-2:0.5:2,-6:2:8)
legend(ax,[p q r u],{'A','B','C','D'}, ...
    Orientation='horizontal',Location='northwest',FontSize=19)
k = [101 201 301];
v = [p.YData(k);q.YData(k);r.YData(k);u.YData(k)];
fprintf('%g %g %g %g %g\n',[x(k);v])

%% 【44】 滑台的三组读数
fig = figure;
ax = axes(fig);
x = (0:400)/100;
p = plot(ax,x,4-2*x,'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,-2+zeros(size(x)),'--',LineWidth=4.2, ...
    Color='#B33D00');
r = plot(ax,x,1+4*x-x.^2,'-.',LineWidth=4.6, ...
    Color='#0F7253');
style206(ax,'滑台的三组读数','t / s','数值', ...
    [-0.35 4.35],[-4.8 7.2],0:0.5:4,-4:6)
legend(ax,[p q r],{'A','B','C'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [101 201 301];
v = [p.YData(k);q.YData(k);r.YData(k)];
fprintf('%g %g %g %g\n',[x(k);v])

%% 【45】 滑台的四组读数
fig = figure;
ax = axes(fig);
x = (0:400)/100;
z = x-2;
p = plot(ax,x,2+z.^3/6-z,'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,ones(size(x)),'--',LineWidth=4.2, ...
    Color='#B33D00');
r = plot(ax,x,z,'-.',LineWidth=4.6, ...
    Color='#0F7253');
u = plot(ax,x,z.^2/2-1,':',LineWidth=5.0, ...
    Color='#78249C');
style206(ax,'滑台的四组读数','t / s','数值', ...
    [-0.35 4.35],[-2.4 4.5],0:0.5:4,-2:4)
legend(ax,[p q r u],{'A','B','C','D'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [101 201 301];
v = [p.YData(k);q.YData(k);r.YData(k);u.YData(k)];
fprintf('%g %g %g %g %g\n',[x(k);v])

%% 【46】 二次函数的两次求导
fig = figure;
ax = axes(fig);
x = (-100:300)/100;
p = plot(ax,x,x.^2-2*x-1,'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,2*x-2,'--',LineWidth=4.2, ...
    Color='#B33D00');
r = plot(ax,x,2*ones(size(x)),'-.',LineWidth=4.6, ...
    Color='#0F7253');
style206(ax,'二次函数的两次求导','x','y', ...
    [-1.4 3.4],[-4.5 6],-1:0.5:3,-4:1:5)
legend(ax,[p q r],{'原函数','一阶','二阶'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [101 201 301];
v = [p.YData(k);q.YData(k);r.YData(k)];
fprintf('%g %g %g %g\n',[x(k);v])

%% 【47】 比较函数值和斜率的变化
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
p = plot(ax,x,2+x.^3/3-x,'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,x.^2-1,'--',LineWidth=4.2, ...
    Color='#B33D00');
r = plot(ax,x,2*x,'-.',LineWidth=4.6, ...
    Color='#0F7253');
style206(ax,'比较函数值和斜率的变化','x','y', ...
    [-2.4 2.4],[-4.5 6],-2:0.5:2,-4:1:5)
legend(ax,[p q r],{'原函数','一阶','二阶'}, ...
    Orientation='horizontal',Location='northwest',FontSize=19)
k = [101 201 301];
v = [p.YData(k);q.YData(k);r.YData(k)];
fprintf('%g %g %g %g\n',[x(k);v])

%% 【48】 从原函数到三阶导数
fig = figure;
ax = axes(fig);
x = (-50:200)/100;
p = plot(ax,x,2*x.^2-x.^3,'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,4*x-3*x.^2,'--',LineWidth=4.2, ...
    Color='#B33D00');
r = plot(ax,x,4-6*x,'-.',LineWidth=4.6, ...
    Color='#0F7253');
u = plot(ax,x,-6*ones(size(x)),':',LineWidth=5.0, ...
    Color='#78249C');
style206(ax,'从原函数到三阶导数','x','y', ...
    [-0.8 2.3],[-9 11],-0.5:0.25:2,-8:2:10)
legend(ax,[p q r u],{'原函数','一阶','二阶','三阶'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [51 151 251];
v = [p.YData(k);q.YData(k);r.YData(k);u.YData(k)];
fprintf('%g %g %g %g %g\n',[x(k);v])

%% 【49】 小车沿标尺运动
fig = figure;
ax = axes(fig);
t = (100:500)/100;
z = t-3;
p = plot(ax,t,6+z+z.^3/2,LineWidth=3.8);
hold(ax,'on')
k = 1:100:401;
plot(ax,t(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'小车沿标尺运动','t / s','s / m', ...
    [-0.4 5.5],[-1.2 13.5],0:0.5:5,0:1.5:12)
fprintf('%g %g\n',[t(k);p.YData(k)])

%% 【50】 与连续运动模型对照
fig = figure;
ax = axes(fig);
x = (100:500)/100;
z = x-3;
p = plot(ax,x,1+1.5*z.^2,'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,3*z,'--',LineWidth=4.2, ...
    Color='#B33D00');
style206(ax,'与连续运动模型对照','t / s','数值', ...
    [-0.4 5.5],[-7 10],0:0.5:5,-6:2:8)
legend(ax,[p q],{'速度 (m/s)','加速度 (m/s²)'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [101 201 301];
v = [p.YData(k);q.YData(k)];
fprintf('%g %g %g\n',[x(k);v])

%% 【51】 尖点两侧的割线
fig = figure;
ax = axes(fig);
u = (-150:150)/100;
x = u.^3-1;
p = plot(ax,x,u.^2,LineWidth=3.8);
hold(ax,'on')
k = [101 151 201];
q = plot(ax,[-1.5 -1 -0.5],[1 0 1],'--',LineWidth=3.5);
r = plot(ax,[-1 -1],[-0.2 2.2],':',LineWidth=4,Color='#78249C');
plot(ax,x(k),p.YData(k),'ko',MarkerSize=13,MarkerFaceColor='k')
style206(ax,'尖点两侧的割线与共同的竖直方向','x','y', ...
    [-5 3],[-0.4 2.7],-4:0.5:2.5,0:0.5:2.5)
assert(q.YData(2)==0 && all(r.XData==-1))
fprintf('%g %g\n',[x(k);p.YData(k)])

%% 【52】 折点两侧的导函数
fig = figure;
ax = axes(fig);
x = (-100:500)/100;
p = plot(ax,x,2*abs(x-2)-1,LineWidth=3.8);
hold(ax,'on')
a = [-1 2 NaN 2 5];
b = [-2 -2 NaN 2 2];
q = plot(ax,a,b,'--',LineWidth=3.8,Color='#B33D00');
plot(ax,[2 2],[-2 2],'o',MarkerSize=12,LineWidth=3.5, ...
    Color='#B33D00',MarkerFaceColor='w')
style206(ax,'折点两侧的导函数','x','y', ...
    [-1.5 5.5],[-3 7],-1:0.5:5,-2:1:6)
legend(ax,[p q],{'原函数','导函数'},Location='north', ...
    Orientation='horizontal',FontSize=19)
fprintf('%g %g %g\n',[p.YData(301) q.YData(1) q.YData(end)])

%% 【53】 半单位一级的量化输出
fig = figure;
ax = axes(fig);
k = -4:3;
a = k/2;
b = (k+1)/2;
x = [a;b;NaN(size(a))];
level = 5+floor(2*a);
y = [level;level;NaN(size(k))];
p = plot(ax,x(:),y(:),LineWidth=4,Color='#005CAB');
hold(ax,'on')
q = plot(ax,a,level,'o',MarkerSize=10,MarkerFaceColor='#005CAB', ...
    Color='#005CAB',LineWidth=3.5);
plot(ax,b,level,'o',MarkerSize=10,MarkerFaceColor='w', ...
    Color='#005CAB',LineWidth=3.5)
plot(ax,2,9,'o',MarkerSize=10,MarkerFaceColor='#005CAB', ...
    Color='#005CAB',LineWidth=3.5)
v = [zeros(2,numel(k));NaN(size(a))];
r = plot(ax,x(:),v(:),'--',Color='#B33D00',LineWidth=4);
plot(ax,[a 2],zeros(1,9),'o',MarkerFaceColor='w', ...
    Color='#B33D00',LineWidth=3.5,MarkerSize=13)
style206(ax,'蓝色阶梯与橙色导函数','x','y', ...
    [-2.4 2.4],[-1.2 10],-2:0.5:2,0:9)
assert(all(isnan(p.YData(3:3:end))) && all(r.YData(1:3:end)==0))
fprintf('%g %g\n',[a(3:5);q.YData(3:5)])

%% 【54】 有绝对值的乘积
fig = figure;
ax = axes(fig);
x = (-300:100)/100;
z = x+1;
p = plot(ax,x,z.*abs(z),LineWidth=3.8);
hold(ax,'on')
q = plot(ax,x,2*abs(z),'--',LineWidth=3.8,Color='#B33D00');
style206(ax,'相接处的一阶导数','x','y', ...
    [-3.4 1.4],[-4.5 6],-3:0.5:1,-4:1:5)
legend(ax,[p q],{'原函数','一阶导函数'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [101 201 301];
fprintf('%g %g %g\n',[x(k);p.YData(k);q.YData(k)])

%% 【55】 直线和折线相减
fig = figure;
ax = axes(fig);
x = (-100:100)/100;
p = plot(ax,x,2*x-3*abs(x),LineWidth=3.8);
hold(ax,'on')
a = [-1 0 NaN 0 1];
b = [5 5 NaN -1 -1];
q = plot(ax,a,b,'--',LineWidth=3.8,Color='#B33D00');
plot(ax,[0 0],[5 -1],'o',MarkerSize=12,LineWidth=3.5, ...
    Color='#B33D00',MarkerFaceColor='w')
style206(ax,'相接处两边的斜率','x','y', ...
    [-1.2 1.2],[-6 8],-1:0.25:1,-5:1:7)
legend(ax,[p q],{'原函数','导函数'},Location='northeast', ...
    Orientation='horizontal',FontSize=19)
fprintf('%g %g %g\n',[q.YData(1) p.YData(101) q.YData(end)])

%% 【56】 跳变与平滑相接
fig = figure;
ax = axes(fig);
x = (200:500)/100;
p = plot(ax,[-2 0],[0 0],LineWidth=4);
hold(ax,'on')
q = plot(ax,[0 2],[3 1],LineWidth=4,Color=p.Color);
r = plot(ax,x,1./(x-1),LineWidth=4,Color=p.Color);
plot(ax,[0 2],[0 1],'ko',MarkerFaceColor='k',MarkerSize=11)
plot(ax,0,3,'ko',LineWidth=3.5,MarkerFaceColor='w',MarkerSize=12)
style206(ax,'先查跳变，再查相接方向','x','y', ...
    [-2.5 5.5],[-0.6 3.6],-2:0.5:5,0:0.5:3)
fprintf('%g %g %g %g\n',[p.YData(end) q.YData r.YData(1)])

%% 【57】 加热后转入恒温
fig = figure;
ax = axes(fig);
x = (0:600)/100;
z = max(4-x,0);
p = plot(ax,x,36-z.^2,'-',LineWidth=3.8, ...
    Color='#005CAB');
hold(ax,'on')
q = plot(ax,x,2*z,'--',LineWidth=4.2, ...
    Color='#B33D00');
style206(ax,'加热后转入恒温','t / s','数值', ...
    [-0.5 6.5],[-4 48],0:0.5:6,0:5:45)
legend(ax,[p q],{'温度 (°C)','升温率 (°C/s)'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [1 201 401 601];
v = [p.YData(k);q.YData(k)];
fprintf('%g %g %g\n',[x(k);v])

%% 【58】 传送带累计行程
fig = figure;
ax = axes(fig);
t = [0 2 3 5 7];
s = [0 4 4 12 14];
p = plot(ax,t,s,'-o',LineWidth=3.8,MarkerSize=10, ...
    MarkerFaceColor='#005CAB');
style206(ax,'传送带的累计行程','t / s','s / m', ...
    [-0.6 7.5],[-1.5 16],0:0.5:7,0:2:14)
fprintf('%g %g\n',[p.XData;p.YData])

%% 【59】 各段速率及其端点
fig = figure;
ax = axes(fig);
t = [0 2 3 5 7];
s = [0 4 4 12 14];
v = diff(s)./diff(t);
x = [t(1:4);t(2:5);NaN(1,4)];
y = [v;v;NaN(1,4)];
p = plot(ax,x(:),y(:),LineWidth=4,Color='#005CAB');
hold(ax,'on')
a = [2 2 3 3 5 5];
b = [2 0 0 4 4 1];
plot(ax,a,b,'o',Color='#005CAB',LineWidth=3.5, ...
    MarkerFaceColor='w',MarkerSize=12)
plot(ax,[0 7],[2 1],'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'传送带速率，首尾采用单侧值','t / s','v / (m/s)', ...
    [-0.6 7.5],[-0.7 5],0:0.5:7,0:0.5:4.5)
fprintf('%g %g %g\n',[t(1:4);t(2:5);v])
