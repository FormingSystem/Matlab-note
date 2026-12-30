%% 【01】 G01 两条公切线，四个切点
x = -2.5:0.01:2.5;
d = -1.3:0.01:1.3;
a = [-2 2];
ax = axes(figure);
lines = plot(ax,x,2+x.^2,'-',d,-3-4*d.^2,'-', ...
    x,4*x-2,'--',x,-4*x-2,'--', ...
    a,[6 6],'o',-a/4,[-4 -4],'s', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'两条公切线，四个切点','x','y', ...
    [-3 3],[-10 10],-2:2,-8:2:8)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'上方曲线','下方曲线','4x - 2','-4x - 2','上切点','下切点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('a %g  d %g    a %g  d %g\n',[a;-a/4])

%% 【02】 G02 水平线与曲线的交点
z = -0.25:0.005:6;
H = z.*exp(-z);
u = [0 6];
ax = axes(figure);
lines = plot(ax,z,H,'-',u,[0.3 0.3],'--', ...
    u,[1 1]/exp(1),':',1,1/exp(1),'o', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'水平线与曲线的交点','z','H', ...
    [-0.6 6.6],[-0.16 0.52],0:6,-0.1:0.1:0.4)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'ze^{-z}','3c = 0.30','3c = 1/e','临界点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('H(1) %.6f   H(6) %.6f\n',H(251),H(end))

%% 【03】 G03 等边三角形的切点与顶点
x = -1.55:0.005:1.55;
a = sqrt(3)/2;
b = 11/4;
d = b/sqrt(3);
ax = axes(figure);
lines = plot(ax,x,2-x.^2,'-',[-d 0 d -d],[0 b 0 0],'-s', ...
    [-a a],[1.25 1.25],'o', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'等边三角形的切点与顶点','x','y', ...
    [-3.6 3.6],[-0.55 3.45],-3:3,0:3)
w = 0.69*9/16*(7.2/4);
ax.Position = [0.5-w/2 0.16 w 0.69];
key = legend(ax,lines,{'抛物线','三角形','切点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('base %.5f  height %.2f\n',2*d,b)

%% 【04】 G04 两条曲线相交时共用一条切线
x = 0:0.005:1.9;
f = x.^3-2*x+2;
g = 3*x.^2-5*x+3;
ax = axes(figure);
lines = plot(ax,x,f,'-',x,g,'--',x,x,':',1,1,'o', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'两条曲线相交时共用一条切线','x','y', ...
    [-0.2 2.2],[-0.6 5.8],0:0.25:2,0:5)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'f','g','y = x','公切点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('f-g at 0.5 and 1.5 : %.3f %.3f\n',f([101 301])-g([101 301]))

%% 【05】 G05 车灯的前方与切线的反向延长
x = -100:0.5:205;
a = [-50 200];
y = a.^2/100;
ax = axes(figure);
lines = plot(ax,x,x.^2/100,'-',[-50 75],[25 -100],'-', ...
    [200 75],[400 -100],'--',a,y,'o',75,-100,'s', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'车灯的前方与切线的反向延长','x / m','y / m', ...
    [-145 260],[-165 490],-100:50:200,-100:100:400)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'道路','前向光路','反向延长','候选车位','目标'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('delta x (m) %g %g\n',75-a)

%% 【06】 G06 整圆与抛物线的两个接触点
t = linspace(0,2*pi,801);
x = -3:0.01:3;
a = sqrt(3)*[-1 1];
ax = axes(figure);
lines = plot(ax,x,x.^2/2,'-',2*cos(t),2.5+2*sin(t),'-', ...
    a,[1.5 1.5],'o',0,2.5,'+', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'整圆与抛物线的两个接触点','x','y', ...
    [-5 5],[-0.7 5.3],-4:4,0:5)
w = 0.69*9/16*(10/6);
ax.Position = [0.5-w/2 0.16 w 0.69];
key = legend(ax,lines,{'抛物线','圆','切点','圆心'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('bottom %.1f   contact %.1f\n',2.5-2,a(2)^2/2)

%% 【07】 G07 两个外切圆的三条公切线
t = linspace(0,2*pi,801);
x = [0 5.2];
s = sqrt(3)/2;
ax = axes(figure);
lines = plot(ax,3*cos(t),3*sin(t),'-',cos(t),4+sin(t),'-', ...
    [-6 6],[3 3],':',x,6-sqrt(3)*x,'--', ...
    -x,6-sqrt(3)*x,'--',s*[-3 -1 0 1 3],[1.5 4.5 3 4.5 1.5],'o', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'两个外切圆的三条公切线','x','y', ...
    [-9 9],[-4 7],-8:2:8,-3:6)
w = 0.69*9/16*(18/11);
ax.Position = [0.5-w/2 0.16 w 0.69];
key = legend(ax,lines,{'大圆','小圆','水平切线','负斜率','正斜率','切点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('positive x contacts %.4f %.4f\n',3*s,s)

%% 【08】 G08 曲柄与连杆的位置
theta = pi/3;
u = 30*cos(theta);
v = 30*sin(theta);
x = u+sqrt(100^2-v^2);
t = linspace(0,theta,80);
ax = axes(figure);
lines = plot(ax,[0 u],[0 v],'-o',[u x],[v 0],'-s', ...
    [u x],[v v],'--',11*cos(t),11*sin(t),'-', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'曲柄与连杆的位置','x / mm','y / mm', ...
    [-17 137],[-22 55],0:20:120,-20:10:50)
w = 0.69*9/16*(2);
ax.Position = [0.5-w/2 0.16 w 0.69];
key = legend(ax,lines,{'曲柄 OA','连杆 AP','过 A 的水平线','转角弧'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('A (%.2f, %.2f)  P (%.2f, 0) mm\n',u,v,x)

%% 【09】 G09 椭圆的切线、法线与四个截距
t = linspace(0,2*pi,801);
u = 3;
v = 3*sqrt(1-u^2/25);
mt = -9*u/(25*v);
mn = -1/mt;
xt = [-1 9]; xn = [-0.3 4.3];
hitsX = [u-v/mt 0 u-v/mn 0];
hitsY = [0 v-mt*u 0 v-mn*u];
ax = axes(figure);
lines = plot(ax,5*cos(t),3*sin(t),'-',xt,v+mt*(xt-u),'-', ...
    xn,v+mn*(xn-u),'--',u,v,'o',hitsX,hitsY,'s', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'椭圆的切线、法线与四个截距','x','y', ...
    [-8 12],[-5.5 5.5],-6:2:10,-5:5)
w = 0.69*9/16*(20/11);
ax.Position = [0.5-w/2 0.16 w 0.69];
key = legend(ax,lines,{'椭圆','切线','法线','切点','截距所在点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('P (%g,%g)  y intercepts %.2f  %.4f\n',u,v,hitsY([2 4]))

%% 【10】 G10 双曲线右支与圆的交角
t = linspace(0,2*pi,601);
y = -2:0.01:2;
x = [2.4 3.3];
ax = axes(figure);
lines = plot(ax,sqrt(8+y.^2),y,'-',3+cos(t),sin(t),'-', ...
    x,1+3*(x-3),'--',[1.5 4.5],[1 1],':',[3 3],[-1 1],'o', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'双曲线右支与圆的交角','x','y', ...
    [-1.1 7.9],[-2.5 2.5],0:7,-2:2)
w = 0.69*9/16*(9/5);
ax.Position = [0.5-w/2 0.16 w 0.69];
key = legend(ax,lines,{'右支','圆','双曲线的切线','圆的切线','交点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('angle %.4f deg\n',atand(3))

%% 【11】 G11 从焦点出发的光线
y = -1.8:0.01:3.5;
x = [-0.4 1.2];
ax = axes(figure);
lines = plot(ax,y.^2/8,y,'-',x,2*x+1,'--',[2 0.5],[0 2],'-o', ...
    [0.5 6],[2 2],'-',[0.5 6],[2 2],'>', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'从焦点出发的光线','x','y', ...
    [-1.5 9.5],[-2.2 3.8],-1:9,-2:3)
w = 0.69*9/16*(11/6);
ax.Position = [0.5-w/2 0.16 w 0.69];
key = legend(ax,lines,{'抛物线','切线','入射段','反射段','出射方向'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('P (0.5,2)  horizontal travel %.1f\n',6-0.5)

%% 【12】 G12 不同入射高度的反射光线
t = linspace(pi/2,3*pi/2,601);
h = [2 1 0.25];
u = sqrt(16-h.^2);
r = -8./u;
x = [ones(1,3);-u;r];
y = [h;h;zeros(1,3)];
ax = axes(figure);
lines = plot(ax,4*cos(t),4*sin(t),'-',x(:,1),y(:,1),'-', ...
    x(:,2),y(:,2),'--',x(:,3),y(:,3),':',r,[0 0 0],'o',-2,0,'+', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'不同入射高度的反射光线','x','y', ...
    [-5.4 2.6],[-1.2 2.8],-5:2,-1:2)
w = 0.69*9/16*(2);
ax.Position = [0.5-w/2 0.16 w 0.69];
key = legend(ax,lines,{'球面镜','h = 2','h = 1','h = 0.25','交点','极限位置'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('crossing %.5f  %.5f  %.5f\n',r)

%% 【13】 G13 中点处的切线穿过剩下的根
x = -2.3:0.01:5.4;
y = (x+2).*(x-2).*(x-5);
u = [0 1.5 3.5];
v = (u+2).*(u-2).*(u-5);
d = [0 3.5];
ax = axes(figure);
lines = plot(ax,x,y,'-',x,-4*(x-5),'--',d,-12.25*(d-2),'-.', ...
    x,-2.25*(x+2),':',u,v,'o',[-2 2 5],[0 0 0],'s', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'中点处的切线穿过剩下的根','x','y', ...
    [-3 6],[-18 32],-2:5,-15:5:25)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'三次曲线','中点 0','中点 1.5','中点 3.5','切点','零点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('midpoint heights %.3f  %.3f  %.3f\n',v)

%% 【14】 G14 两个切点共用同一条直线
x = -2.7:0.005:2.7;
y = (x.^2-4).^2+3*x-5;
ax = axes(figure);
lines = plot(ax,x,y,'-',x,3*x-5,'--',[-2 2],[-11 1],'o', ...
    [-1.6 1.6],11+3*[-1.6 1.6],':', ...
    'LineWidth',3.5,'MarkerSize',11);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886','#734310','#12688A'})
style301(ax,'两个切点共用同一条直线','x','y', ...
    [-3.2 3.2],[-16 19],-3:3,-15:5:15)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'四次曲线','双切线','两个切点','同斜率的另一条切线'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',18);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('intercepts %.0f  %.0f\n',-5,11)
