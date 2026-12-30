%% 【01】 一条竖线穿过圆的两支
fig = figure;
ax = axes(fig);
x = linspace(-5,5,1201);
y = sqrt(25-x.^2);
plot(ax,x,y,'-',x,-y,'--','LineWidth',4)
hold(ax,'on')
plot(ax,[3 3],[-5.6 5.6],'k:','LineWidth',3)
plot(ax,[3 3],[4 -4],'ko','MarkerSize',11,'MarkerFaceColor','k')
style301(ax,'一条竖线穿过圆的两支','x','y', ...
    [-6 6],[-6 6],-5:5,-5:5)
legend(ax,{'上半圆','下半圆','x = 3','两个交点'}, ...
    'Position',[0.75 0.38 0.22 0.29],'FontSize',19)
fprintf('x = 3    y = %g, %g\n',y(961),-y(961))

%% 【02】 两条切线的斜率互为相反数
fig = figure;
ax = axes(fig);
u = linspace(0,2*pi,1201);
d = [-2 2.5];
plot(ax,5*cos(u),5*sin(u),'LineWidth',4)
hold(ax,'on')
plot(ax,3+d,4-0.75*d,'--',3+d,-4+0.75*d,'-.','LineWidth',4)
plot(ax,[3 3],[4 -4],'ko','MarkerSize',10,'MarkerFaceColor','k')
style301(ax,'两条切线的斜率互为相反数','x','y', ...
    [-6 6],[-6 6],-5:5,-5:5)
legend(ax,{'圆','m = −0.75','m = 0.75','切点'}, ...
    'Position',[0.75 0.38 0.22 0.29],'FontSize',19)
fprintf('slopes = %g, %g\n',-3/4,3/4)

%% 【03】 先验水平切点，再看原点
fig = figure;
ax = axes(fig);
[X,Y] = meshgrid(-2:0.01:6);
Z = X.^3+Y.^3-9*X.*Y;
a = nthroot(54,3);
b = a^2/3;
contour(ax,X,Y,Z,[0 0],'LineWidth',4,'LineColor','#0072BD')
hold(ax,'on')
plot(ax,[1.6 5.6],[b b],'--','Color','#CC5200','LineWidth',3)
plot(ax,a,b,'ko','MarkerSize',10,'MarkerFaceColor','k')
plot(ax,0,0,'ks','MarkerSize',12,'MarkerFaceColor','#FFD453')
style301(ax,'先验水平切点，再看原点','x','y', ...
    [-2 6],[-2 6],-1:5,-1:5)
legend(ax,{'叶形线','水平切线','切点','交叉点'}, ...
    'Position',[0.75 0.38 0.22 0.29],'FontSize',19)
fprintf('top = (%.5f, %.5f)\n',a,b)

%% 【04】 在第二个点比较两种斜率
fig = figure;
ax = axes(fig);
[X,Y] = meshgrid(-1:0.005:3);
Z = sin(X+2*Y)-Y.^2.*cos(X);
x = pi/2; y = pi/4;
m = (y^2-1)/2;
d = [-0.85 1.15];
contour(ax,X,Y,Z,[0 0],'LineWidth',4,'LineColor','#0072BD')
hold(ax,'on')
plot(ax,x+d,y+m*d,'--','Color','#D15300','LineWidth',3)
plot(ax,x+d,y-0.5*d,':','Color','#642A88','LineWidth',4)
plot(ax,x,y,'ko','MarkerSize',10,'MarkerFaceColor','k')
style301(ax,'在第二个点比较两种斜率','x','y', ...
    [-1 3],[-1 3],-0.5:0.5:2.5,-0.5:0.5:2.5)
legend(ax,{'零等值线','切线','漏项后的直线','检验点'}, ...
    'Position',[0.75 0.38 0.22 0.29],'FontSize',19)
fprintf('m = %.5f    wrong = %.5f\n',m,-0.5)

%% 【05】 椭圆的切线与法线
fig = figure;
ax = axes(fig);
[X,Y] = meshgrid(-3:0.01:3);
Z = X.^2+4*Y.^2-5;
contour(ax,X,Y,Z,[0 0],'LineWidth',4,'LineColor','#0072BD')
hold(ax,'on')
s = [-0.42 0.20];
plot(ax,1+8*s,1-2*s,'--','Color','#C44F00','LineWidth',4)
w = [-0.38 0.18];
plot(ax,1+2*w,1+8*w,'-.','Color','#6A308B','LineWidth',3)
plot(ax,1,1,'ko','MarkerSize',10,'MarkerFaceColor','k')
style301(ax,'切线和法线在点 (1, 1) 相交','x','y', ...
    [-3 3],[-3 3],-2:2,-2:2)
legend(ax,{'椭圆','切线','法线','切点'}, ...
    'Position',[0.75 0.38 0.22 0.29],'FontSize',19)
fprintf('F = %g    dot = %g\n',1+4-5,dot([8 -2],[2 8]))

%% 【06】 网格点之间的小圆
fig = figure;
ax = axes(fig);
F = @(x,y) (x-0.5).^2+(y-0.5).^2-0.2^2;
[U,V] = meshgrid(0:1);
[X,Y] = meshgrid(-0.2:0.01:1.2);
Z = F(X,Y);
contour(ax,X,Y,Z,[0 0],'LineWidth',4,'LineColor','#0072BD')
hold(ax,'on')
plot(ax,[0 1 1 0 0],[0 0 1 1 0],'k--','LineWidth',2)
plot(ax,U(:),V(:),'ko','MarkerSize',11,'MarkerFaceColor','k')
plot(ax,0.5,0.5,'s','MarkerSize',11,'MarkerFaceColor','#FFB400')
style301(ax,'四角同号，格子里面仍有零点','x','y', ...
    [-0.2 1.2],[-0.2 1.2],0:0.2:1,0:0.2:1)
legend(ax,{'细网格零线','粗网格边界','四个角点','圆心'}, ...
    'Position',[0.75 0.38 0.22 0.29],'FontSize',19)
fprintf('corners %.2f    center %.2f\n',min(F(U,V),[],'all'),F(0.5,0.5))

%% 【07】 四次曲线的上支与下支
fig = figure;
ax = axes(fig);
[X,Y] = meshgrid(-2.6:0.01:2.6);
Z = X.^4+Y.^4-17;
contour(ax,X,Y,Z,[0 0],'LineWidth',4,'LineColor','#0072BD')
hold(ax,'on')
x = [0.7 1 1.3];
y = (17-x.^4).^(1/4);
plot(ax,x,y,'o','MarkerSize',11,'MarkerFaceColor','#F38926')
plot(ax,x,-y,'s','MarkerSize',11,'MarkerFaceColor','#7E3F96')
style301(ax,'同一横坐标，两组二阶差分','x','y', ...
    [-2.6 2.6],[-2.6 2.6],-2:2,-2:2)
legend(ax,{'四次曲线','上支三点','下支三点'}, ...
    'Position',[0.75 0.4 0.22 0.24],'FontSize',19)
fprintf('step %.1f    middle = %g, %g\n',x(2)-x(1),y(2),-y(2))
