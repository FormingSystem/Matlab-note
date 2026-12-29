%% 【01】 同一个实立方根，两种零点
fig = figure;
ax = axes(fig);
x = linspace(-2,2,801);
r = nthroot(x,3);
plot(ax,x,r.^4,'-',x,r.^2,'--','LineWidth',3)
style301(ax,'看原点附近的方向','x','y',[-2 2],[-0.5 4],-2:0.5:2,0:0.5:3.5)
legend(ax,{'实立方根的四次方','实立方根的平方'},'Location','northwest','FontSize',18)
fprintf('at 0: %g %g\n',r(401)^4,r(401)^2)

%% 【02】 切线与法线的方向
fig = figure;
ax = axes(fig);
x = linspace(0,6,601);
y = x.*sqrt(x);
T = 8+3*(x-4);
N = 8-(x-4)/3;
plot(ax,x,y,'-',x,T,'--',x,N,'-.','LineWidth',3)
hold(ax,'on')
plot(ax,4,8,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'同过一点，沿两个方向走','x','y',[-2.5 6.5],[-5 16],-2:6,-4:2:16)
legend(ax,{'原函数','切线','法线'},'Location','northwest','FontSize',18)
fprintf('at 4: %g %g %g\n',y(401),T(401),N(401))

%% 【03】 相同高度的两个切点
fig = figure;
ax = axes(fig);
p = [1 0 -8 0 5];
x = linspace(-3,3,601);
a = [-2 0 2];
plot(ax,x,polyval(p,x),'LineWidth',3)
hold(ax,'on')
plot(ax,[-3 3],[5 5],'--',[-3 3],[-11 -11],'--','LineWidth',2)
plot(ax,a,polyval(p,a),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'三个切点，两条水平线','x','y',[-3.2 3.2],[-13 16],-3:3,[-11 -5 0 5 10 15])
fprintf('heights: %g %g %g\n',polyval(p,a))

%% 【04】 三个底数的指数曲线
fig = figure;
ax = axes(fig);
x = linspace(-2,1.5,701);
plot(ax,x,2.^x,'-',x,3.^x,'--',x,exp(x),'-.','LineWidth',3)
hold(ax,'on')
plot(ax,[-1 1],[0 2],'k:','LineWidth',3)
style301(ax,'三条曲线同过 (0,1)','x','y',[-2 1.6],[-0.5 5.5],-2:0.5:1.5,0:5)
legend(ax,{'2^x','3^x','e^x','y = 1+x'},'Location','northwest','FontSize',18)
fprintf('at 1: %.3f %.3f %.3f\n',2,3,exp(1))

%% 【05】 从一阶导数过零读原曲线
fig = figure;
ax = axes(fig);
x = linspace(-1.5,1.5,601);
y = exp(x)-2*x;
plot(ax,x,y,'-',x,exp(x)-2,'--',x,exp(x),'-.','LineWidth',3)
hold(ax,'on')
a = log(2);
plot(ax,[a a],[0 2-2*a],'ko','MarkerFaceColor','k','MarkerSize',9)
style301(ax,'同一个横坐标，读两种高度','x','y',[-1.6 1.6],[-2 6.5],-1.5:0.5:1.5,-2:6)
legend(ax,{'原函数','一阶导数','二阶导数'},'Location','northwest','FontSize',18)
fprintf('x = %.4f, y = %.4f\n',a,2-2*a)

%% 【06】 四次函数在五个基点的高度
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
y = x.^4/4-2*x.^2+3;
h1 = plot(ax,x,y,'-',LineWidth=4, ...
    Color='#005CAB');
hold(ax,'on')
a = -2:2;
plot(ax,a,a.^4/4-2*a.^2+3,'ko', ...
    MarkerFaceColor='k',MarkerSize=9)
style301(ax,'四次函数在五个基点的高度','x','y', ...
    [-3.25 3.25],[-2 6.5],-3:0.5:3,-1:1:6)
k = 101:100:501;
v = [h1.YData(k)];
fprintf('%.4f %.4f\n',[x(k);v])

%% 【07】 指数项与二次项叠加后的高度
fig = figure;
ax = axes(fig);
x = (-100:300)/100;
y = exp(x)-2*x.^2+1;
h1 = plot(ax,x,y,'-',LineWidth=4, ...
    Color='#005CAB');
hold(ax,'on')
a = 0:2;
plot(ax,a,exp(a)-2*a.^2+1,'ko', ...
    MarkerFaceColor='k',MarkerSize=9)
style301(ax,'指数项与二次项叠加后的高度','x','y', ...
    [-1.25 3.25],[-1 4],-1:0.5:3,-0.5:0.5:3.5)
k = 101:100:401;
v = [h1.YData(k)];
fprintf('%.4f %.4f\n',[x(k);v])

%% 【08】 在纵轴上画指数曲线的切线
fig = figure;
ax = axes(fig);
x = (-150:120)/100;
f = @(x) 2*exp(x);
L = @(x) 2+2*x;
plot(ax,x,f(x),x,L(x),'--',LineWidth=4)
hold(ax,'on')
plot(ax,0,2,'ko',MarkerSize=10,MarkerFaceColor='k')
style301(ax,'实线为指数曲线，虚线为切线','x','y', ...
    [-1.75 1.5],[-1.5 7.5],-1.5:0.5:1.5,-1:7)
a = [0 1];
fprintf('%g %.3f %.3f\n',[a;f(a);L(a)])

%% 【09】 同一条直线与三次曲线的两个交点
fig = figure;
ax = axes(fig);
x = (-220:200)/100;
y = x.^3-2*x;
h1 = plot(ax,x,y,'-',LineWidth=4, ...
    Color='#005CAB');
hold(ax,'on')
h2 = plot(ax,x,x-2,'--',LineWidth=4, ...
    Color='#B33D00');
plot(ax,[-2 1],[-4 -1],'ko',MarkerSize=9, ...
    MarkerFaceColor='k')
style301(ax,'同一条直线与三次曲线的两个交点','x','y', ...
    [-2.5 2.3],[-7 7],-2:0.5:2,-6:1:6)
legend(ax,[h1 h2],{'曲线','切线'}, ...
    Orientation='horizontal',Location='northwest',FontSize=19)
k = [21 321];
v = [h1.YData(k);h2.YData(k)];
fprintf('%.4f %.4f %.4f\n',[x(k);v])

%% 【10】 水平切线与根式曲线
fig = figure;
ax = axes(fig);
x = (0:400)/100;
y = sqrt(x)-x/2;
h1 = plot(ax,x,y,'-',LineWidth=4, ...
    Color='#005CAB');
hold(ax,'on')
h2 = plot(ax,x,0.5*ones(size(x)),'--',LineWidth=4, ...
    Color='#B33D00');
plot(ax,1,0.5,'ko',MarkerSize=9,MarkerFaceColor='k')
style301(ax,'水平切线与根式曲线','x','y', ...
    [-0.5 4.5],[-0.16 0.8],0:0.5:4,-0.1:0.1:0.7)
legend(ax,[h1 h2],{'曲线','切线'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [1 101 401];
v = [h1.YData(k);h2.YData(k)];
fprintf('%.4f %.4f %.4f\n',[x(k);v])

%% 【11】 四次曲线与三处水平切点
fig = figure;
ax = axes(fig);
x = (-140:140)/100;
p = [1 0 -2 0 2];
h1 = plot(ax,x,polyval(p,x),'-',LineWidth=4, ...
    Color='#005CAB');
hold(ax,'on')
h2 = plot(ax,x,polyval(polyder(p),x),'--',LineWidth=4, ...
    Color='#B33D00');
style301(ax,'四次曲线与三处水平切点','x','y', ...
    [-1.6 1.6],[-6 8],-1.5:0.25:1.5,-5:1:7)
legend(ax,[h1 h2],{'原函数','导函数'}, ...
    Orientation='horizontal',Location='northwest',FontSize=19)
k = [41 141 241];
v = [h1.YData(k);h2.YData(k)];
fprintf('%.4f %.4f %.4f\n',[x(k);v])

%% 【12】 左右等斜率的五次曲线
fig = figure;
ax = axes(fig);
x = (-125:125)/100;
p = [1 0 0 0 -5 2];
h1 = plot(ax,x,polyval(p,x),'-',LineWidth=4, ...
    Color='#005CAB');
hold(ax,'on')
h2 = plot(ax,x,polyval(polyder(p),x),'--',LineWidth=4, ...
    Color='#B33D00');
style301(ax,'左右等斜率的五次曲线','x','y', ...
    [-1.4 1.4],[-6 12],-1.25:0.25:1.25,-5:1:11)
legend(ax,[h1 h2],{'原函数','导函数'}, ...
    Orientation='horizontal',Location='northwest',FontSize=19)
k = [26 76 176 226];
v = [h1.YData(k);h2.YData(k)];
fprintf('%.4f %.4f %.4f\n',[x(k);v])

%% 【13】 四次函数的导数与五个斜率估计
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
a = -2:2;
h = 0.25;
f = @(x) x.^4/4-2*x.^2+3;
df = @(x) x.^3-4*x;
m = (f(a+h)-f(a-h))/(2*h);
p = plot(ax,x,df(x),LineWidth=4);
hold(ax,'on')
q = plot(ax,a,m,'o',LineWidth=3,MarkerSize=13);
style301(ax,'导函数与五个斜率估计','x','m', ...
    [-3.25 3.25],[-17 18],-3:0.5:3,-15:3:15)
legend(ax,[p q],{'导函数','割线斜率'}, ...
    Orientation='horizontal',Location='northwest',FontSize=19)
fprintf('%g %.4f %g\n',[a;m;df(a)])

%% 【14】 指数与二次项的斜率比较
fig = figure;
ax = axes(fig);
x = (-100:300)/100;
a = 0:3;
h = 0.25;
g = @(x) exp(x)-2*x.^2+1;
dg = @(x) exp(x)-4*x;
u = 0:2;
m = (g(u+h)-g(u-h))/(2*h);
p = plot(ax,x,dg(x),LineWidth=4);
hold(ax,'on')
q = plot(ax,u,m,'o',LineWidth=3,MarkerSize=13);
style301(ax,'斜率从正变负再变正','x','m', ...
    [-1.25 3.25],[-3 10],-1:0.5:3,-2:1:9)
legend(ax,[p q],{'导函数','割线斜率'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
fprintf('%g %.4f %.4f\n',[a;[m NaN];dg(a)])

%% 【15】 原曲线在峰顶变平时的另两条曲线
fig = figure;
ax = axes(fig);
x = (4:400)/100;
y = 3*x-(4/3)*x.^(3/2);
h1 = plot(ax,x,y,'-',LineWidth=4, ...
    Color='#005CAB');
hold(ax,'on')
h2 = plot(ax,x,3-2*sqrt(x),'--',LineWidth=4, ...
    Color='#B33D00');
h3 = plot(ax,x,-1./sqrt(x),'-.',LineWidth=4, ...
    Color='#0F7253');
style301(ax,'原曲线在峰顶变平时的另两条曲线','x','y', ...
    [-0.4 4.4],[-5.5 5],0:0.5:4,-5:1:4)
legend(ax,[h1 h2 h3],{'原函数','一阶','二阶'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [97 222 397];
v = [h1.YData(k);h2.YData(k);h3.YData(k)];
fprintf('%.4f %.4f %.4f %.4f\n',[x(k);v])

%% 【16】 指数项与三次项连续求导
fig = figure;
ax = axes(fig);
x = (-100:200)/100;
u = exp(x);
h1 = plot(ax,x,u-x.^3-1,'-',LineWidth=4, ...
    Color='#005CAB');
hold(ax,'on')
h2 = plot(ax,x,u-3*x.^2,'--',LineWidth=4, ...
    Color='#B33D00');
h3 = plot(ax,x,u-6*x,'-.',LineWidth=4, ...
    Color='#0F7253');
style301(ax,'指数项与三次项连续求导','x','y', ...
    [-1.2 2.2],[-6 9],-1:0.25:2,-5:1:8)
legend(ax,[h1 h2 h3],{'原函数','一阶','二阶'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [101 201];
v = [h1.YData(k);h2.YData(k);h3.YData(k)];
fprintf('%.4f %.4f %.4f %.4f\n',[x(k);v])

%% 【17】 滑块运动的三个量按同一时刻对齐
fig = figure;
ax = axes(fig);
x = (0:200)/100;
p = [1 -4 4 -2 0];
d = polyder(p);
h1 = plot(ax,x,polyval(p,x),'-',LineWidth=4, ...
    Color='#005CAB');
hold(ax,'on')
h2 = plot(ax,x,polyval(d,x),'--',LineWidth=4, ...
    Color='#B33D00');
h3 = plot(ax,x,polyval(polyder(d),x),'-.',LineWidth=4, ...
    Color='#0F7253');
style301(ax,'滑块运动的三个量按同一时刻对齐','t (s)','数值', ...
    [-0.2 2.2],[-5 11],0:0.2:2,-4:2:10)
legend(ax,[h1 h2 h3],{'位置 m','速度 m/s','加速度 m/s²'}, ...
    Orientation='horizontal',Location='north',FontSize=19)
k = [1 101 201];
v = [h1.YData(k);h2.YData(k);h3.YData(k)];
fprintf('%.4f %.4f %.4f %.4f\n',[x(k);v])

%% 【18】 指数曲线与两条平行线
fig = figure;
ax = axes(fig);
x = -1.5:0.01:2;
a = log(2);
b = 1-2*a;
plot(ax,x,exp(x)+x-1,LineWidth=4)
hold(ax,'on')
plot(ax,x,3*x+1,'k-.',LineWidth=3)
plot(ax,x,3*x+b,'--',Color='#B33D00',LineWidth=3)
plot(ax,a,exp(a)+a-1,'ko',MarkerFaceColor='k',MarkerSize=10)
style301(ax,'给定直线平移到切点','x','y', ...
    [-1.7 2.2],[-6 9],-1.5:0.5:2,-5:1:8)
fprintf('%.6f\n',[a exp(a)+a-1 b])

%% 【19】 法线与原曲线的两处交点
fig = figure;
ax = axes(fig);
x = -3.6:0.01:3;
a = [1 -3];
plot(ax,x,x.^2/2+1,LineWidth=4)
hold(ax,'on')
plot(ax,x,2.5-x,'--',LineWidth=3,Color='#B33D00')
plot(ax,1,1.5,'ko',MarkerSize=12,MarkerFaceColor='k')
plot(ax,-3,5.5,'bo',MarkerSize=12,MarkerFaceColor='b')
style301(ax,'从黑点作法线，在蓝点再交','x','y', ...
    [-4 3.4],[-1 8],-3:1:3,0:7)
fprintf('%g %g %g\n',[a;a.^2/2+1;2.5-a])

%% 【20】 一处外点与两个切点
fig = figure;
ax = axes(fig);
x = -3:0.01:3;
a = [-2;2];
b = 1-a.^2/2;
plot(ax,x,x.^2/2+1,LineWidth=4)
hold(ax,'on')
plot(ax,x,(a*x+b).','--',LineWidth=3)
plot(ax,a,a.^2/2+1,'ko',MarkerSize=11,MarkerFaceColor='k')
plot(ax,0,-1,'ks',MarkerSize=13,MarkerFaceColor='w',LineWidth=3)
style301(ax,'两条切线经过同一个方框','x','y', ...
    [-3.4 3.4],[-2 6],-3:3,-1:5)
fprintf('%g %g %g\n',[a a.^2/2+1 b].')

%% 【21】 同一横坐标的上下两个外点
fig = figure;
ax = axes(fig);
x = -1.4:0.01:4.4;
a = [0;4];
m = 2*a-2;
b = 2-a.^2;
y = a.^2-2*a+2;
plot(ax,x,x.^2-2*x+2,LineWidth=4)
hold(ax,'on')
plot(ax,x,(m*x+b).','--',LineWidth=3)
plot(ax,a,y,'ko',MarkerSize=11,MarkerFaceColor='k')
plot(ax,[2 2],[-2 4],'ks',LineWidth=3,MarkerSize=13,MarkerFaceColor='w')
style301(ax,'两条虚线只经过下方的方框','x','y', ...
    [-1.7 4.8],[-4 14],-1:4,-2:2:12)
fprintf('%g %g %g\n',[a y m*2+b].')

%% 【22】 连续接头的左右斜率不同
fig = figure;
ax = axes(fig);
x = (-200:250)/100;
y = x.^2+4;
y(x>=1) = 3*x(x>=1)+2;
d = 2*x;
d(x>1) = 3;
d(x==1) = NaN;
plot(ax,x,y,LineWidth=4)
hold(ax,'on')
plot(ax,x,d,'--',Color='#B33D00',LineWidth=3)
plot(ax,[1 1],[2 3],'o',Color='#B33D00', ...
    MarkerSize=11,LineWidth=3,MarkerFaceColor='w')
style301(ax,'实线在接头相连，导数留空','x','y', ...
    [-2.3 2.8],[-5 10],-2:0.5:2.5,-4:2:8)
fprintf('%g %g %g\n',y(x==1),2*1,3)

%% 【23】 两个接头只有一处可微
fig = figure;
ax = axes(fig);
x = (-150:350)/100;
mid = x>0 & x<2;
y = 2*x+3;
y(mid) = -x(mid).^2+2*x(mid)+3;
y(x>=2) = 3;
d = 2*ones(size(x));
d(mid) = 2-2*x(mid);
d(x>2) = 0;
d(x==2) = NaN;
plot(ax,x,y,LineWidth=4)
hold(ax,'on')
plot(ax,x,d,'--',Color='#B33D00',LineWidth=4)
plot(ax,[2 2],[-2 0],'o',Color='#B33D00', ...
    MarkerSize=11,LineWidth=3,MarkerFaceColor='w')
style301(ax,'导函数在第一处连通，在第二处断开','x','y', ...
    [-1.8 3.8],[-3 5],-1.5:0.5:3.5,-2:4)
fprintf('%g %g\n',d(x==0),d(x==2))

%% 【24】 折起后的两处尖角
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
d = 2*x;
d(abs(x)<2) = -d(abs(x)<2);
d(abs(x)==2) = NaN;
plot(ax,x,abs(x.^2-4),LineWidth=4)
hold(ax,'on')
plot(ax,x,d,'--',Color='#B33D00',LineWidth=3)
plot(ax,[-2 -2 2 2],[-4 4 -4 4],'o', ...
    Color='#B33D00',MarkerSize=11,LineWidth=3,MarkerFaceColor='w')
style301(ax,'实线的零点与导函数的零点','x','y', ...
    [-3.3 3.3],[-7 7],-3:3,-6:2:6)
fprintf('%g %g %g\n',d(ismember(x,[-2 0 2])))

%% 【25】 平台与开区间上的零斜率
fig = figure;
ax = axes(fig);
x = (-500:300)/100;
d = zeros(size(x));
d(x < -3) = -2;
d(x > 1) = 2;
d(x==-3 | x==1) = NaN;
plot(ax,x,abs(x+3)+abs(x-1),LineWidth=4)
hold(ax,'on')
plot(ax,x,d,'--',Color='#B33D00',LineWidth=4)
plot(ax,[-3 -3 1 1],[-2 0 0 2],'o', ...
    Color='#B33D00',MarkerSize=11,LineWidth=3,MarkerFaceColor='w')
style301(ax,'平台包括两端，零斜率段不包括','x','y', ...
    [-5.4 3.4],[-3 9],-5:3,-2:8)
fprintf('%g %g %g %g %g\n',d(ismember(x,[-4 -3 -1 1 2])))

%% 【26】 切点平分截距线段
fig = figure;
ax = axes(fig);
x = 1:0.01:6.5;
a = [3 -2];
u = 2*a;
v = 12./a;
plot(ax,x,6./x,LineWidth=4)
hold(ax,'on')
plot(ax,[0 u(1)],[v(1) 0],'--',Color='#B33D00',LineWidth=3)
plot(ax,[0 u(1)],[v(1) 0],'ks',MarkerSize=12,LineWidth=3)
plot(ax,3,2,'ko',MarkerSize=12,MarkerFaceColor='k')
style301(ax,'双曲线切点与两个截距','x','y', ...
    [-0.7 7],[-0.7 6.5],0:6,0:6)
fprintf('%g %g %g\n',[u;v;abs(u.*v)/2])

%% 【27】 两条切线在纵轴上垂直相交
fig = figure;
ax = axes(fig);
x = -4:0.01:4;
a = [-1;1];
b = -1-a.^2/2;
plot(ax,x,x.^2/2-1,LineWidth=4)
hold(ax,'on')
plot(ax,x,(a*x+b).','--',LineWidth=3)
plot(ax,a,a.^2/2-1,'ko',MarkerSize=10,MarkerFaceColor='k')
plot(ax,0,b(1),'ks',MarkerSize=11,LineWidth=3)
style301(ax,'方框是交点，实心圆是切点','x','y', ...
    0.35*[-13.1 13.1],0.35*[-6.78 6.78],-4:4,-2:2)
fprintf('%g %g %g\n',b(1),b(2),prod(a))

%% 【28】 同一条直线在不同位置相切
fig = figure;
ax = axes(fig);
x = -1.5:0.01:4.5;
a = [1 3];
y = [a(1)^2 a(2)^2-4*a(2)+8];
plot(ax,x,x.^2,x,x.^2-4*x+8,LineWidth=4)
hold(ax,'on')
plot(ax,x,2*x-1,'k--',LineWidth=3)
plot(ax,a,y,'ko',MarkerSize=11,MarkerFaceColor='k')
style301(ax,'一条公切线，两个切点','x','y', ...
    [-1.8 4.8],[-3 11],-1:4,-2:2:10)
fprintf('%g %g %g\n',[a;y;2*a-1])
