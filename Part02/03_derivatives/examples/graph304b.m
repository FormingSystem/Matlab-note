%% 【01】 过中点的切线
ax = axes(figure);
x = (-200:200)/100;
y = 4./(1+exp(-2*x));
T = 2+2*x;
plot(ax,x,y,'-',x,T,'--','LineWidth',3)
hold(ax,'on')
plot(ax,0,2,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'曲线从切线的一侧移到另一侧','x','y',[-2.3 2.3],[-2.4 6.4],-2:0.5:2,-2:6)
legend(ax,{'原曲线','切线'},'Location','northwest','FontSize',19)
fprintf('gap at -1, 0, 1: % .5f % .5f % .5f\n',y(101:100:301)-T(101:100:301))

%% 【02】 两个切点共用一条切线
ax = axes(figure);
a = sqrt(8);
x = [-a (-282:282)/100 a];
y = abs(x).*sqrt(max(0,8-x.^2));
T = 4*ones(size(x));
plot(ax,x,y,'-',x,T,'--','LineWidth',3)
hold(ax,'on')
plot(ax,[-2 2],[4 4],'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'同一高度的两个切点','x','y',[-3.2 3.2],[-0.6 5.6],-3:0.5:3,0:5)
legend(ax,{'原曲线','切线'},'Location','northwest','FontSize',19)
fprintf('height at -2, 0, 2: %g %g %g\n',y(ismember(x,[-2 0 2])))

%% 【03】 根式乘积和它的导数
ax = axes(figure);
x = (-2000:2000)/1000;
y = x.*sqrt(4-x.^2);
u = x(2:end-1);
d = (4-2*u.^2)./sqrt(4-u.^2);
plot(ax,x,y,'-',u,d,'--','LineWidth',3)
hold(ax,'on')
plot(ax,[-2 2],[0 0],'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'黑点只属于原曲线','x','y',[-2.35 2.35],[-5.5 4],-2:0.5:2,-5:3)
legend(ax,{'函数值','导数值'},'Location','northwest','FontSize',19)
fprintf('slope at -1.9, 0, 1.9: %.4f %.4f %.4f\n',d(ismember(u,[-1.9 0 1.9])))

%% 【04】 内层的速度改变导数大小
ax = axes(figure);
x = (-500:500)*pi/500;
u = x+0.25*sin(2*x);
y = sin(u);
d = cos(u).*(1+0.5*cos(2*x));
plot(ax,x,y,'-',x,d,'--','LineWidth',3)
style301(ax,'正弦的输入随横坐标变速','x','y',[-3.5 3.5],[-1.8 2.2],-3:3,-1.5:0.5:2)
legend(ax,{'函数值','导数值'},'Location','northwest','FontSize',19)
fprintf('slope at 0: %.2f   at pi/2: %.2e\n',d(501),d(751))

%% 【05】 两条折线的各段斜率
ax = axes(figure);
xf = [-1 0 2 6];
yf = [1 0 4 2];
xg = [-1 0 3 6];
yg = [2 4 1 4];
plot(ax,xf,yf,'-o',xg,yg,'--s','LineWidth',3,'MarkerSize',11)
style301(ax,'圆圈和方框标出每段的端点','x','y',[-1.4 6.5],[-0.5 5.4],-1:6,0:5)
legend(ax,{'f','g'},'Location','northeast','Orientation','horizontal','FontSize',19)
sf = diff(yf)./diff(xf);
sg = diff(yg)./diff(xg);
fprintf('f segments: %g %g %g\ng segments: %g %g %g\n',sf,sg)

%% 【06】 从曲线估计两处的斜率
ax = axes(figure);
f = @(x) 0.5*(x-2).^2+2;
x = 0:0.01:4;
plot(ax,x,f(x),'LineWidth',3)
style301(ax,'从网格读取相邻两点的高度差','x','y',[-0.3 4.4],[-0.3 4.6],0:0.5:4,0:0.5:4)
a = [1 f(1)];
h = 0.5;
s = (f(a+h)-f(a-h))/(2*h);
fprintf('at x = %.1f and %.1f: %.2f %.2f\n',a,s)

%% 【07】 由一条已知切线读取数据
ax = axes(figure);
x = (0:500)/100;
T = 6-x;
y = T+0.5*(x-2).^2;
plot(ax,x,y,'-',x,T,'--','LineWidth',3)
hold(ax,'on')
plot(ax,2,4,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'黑点是切点，虚线是切线','x','y',[-0.4 5.5],[-0.6 9],0:5,0:8)
legend(ax,{'f','切线'},'Location','northeast','FontSize',19)
fprintf('f(2) = %g   tangent slope = %g\n',y(x==2),(T(end)-T(1))/5)
