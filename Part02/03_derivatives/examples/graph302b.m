%% 【01】 钟形曲线与下降的切线
fig = figure;
ax = axes(fig);
x = -3:0.01:3;
y = 2./(1+x.^2);
T = 2-x;
plot(ax,x,y,'-',x,T,'--','LineWidth',3)
hold(ax,'on')
plot(ax,1,1,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'在 (1, 1) 处相切','x','y',[-3 3],[-1.2 5.2],-2:2,-1:5)
legend(ax,{'原曲线','切线'},'Location','northeast','FontSize',19)
fprintf('x = 1   y = %g   T = %g\n',y(x==1),T(x==1))

%% 【02】 有理函数与上升的切线
fig = figure;
ax = axes(fig);
x = -4:0.01:4;
y = 5*x./(x.^2+4);
T = (3*x+2)/5;
plot(ax,x,y,'-',x,T,'--','LineWidth',3)
hold(ax,'on')
plot(ax,1,1,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'切点左边还有交点','x','y',[-4 4],[-2.2 3],-3:3,-2:2)
legend(ax,{'原曲线','切线'},'Location','northwest','FontSize',19)
fprintf('x = 1   y = %g   T = %g\n',y(x==1),T(x==1))

%% 【03】 乘积与它的导函数
fig = figure;
ax = axes(fig);
x = -4:0.005:0.8;
y = (x.^2-1).*exp(x);
d = (x.^2+2*x-1).*exp(x);
a = -1+[-1 1]*sqrt(2);
plot(ax,x,y,'-',x,d,'--','LineWidth',3)
hold(ax,'on')
plot(ax,a,[0 0],'ko','MarkerFaceColor','k','MarkerSize',9)
style301(ax,'导数变号的位置与曲线的转向','x','y', ...
    [-4 1],[-1.6 3],-3.5:0.5:0.5,-1.5:0.5:2.5)
legend(ax,{'f','f′'},'Location','northwest','FontSize',19)
fprintf('x = %.5f   f = %.5f\n',[a; (a.^2-1).*exp(a)])

%% 【04】 商与前两阶导函数
fig = figure;
ax = axes(fig);
x = -3:0.005:3;
w = x.^2+1;
y = (2*x.^2-1)./w;
d = 6*x./w.^2;
dd = 6*(1-3*x.^2)./w.^3;
plot(ax,x,y,'-',x,d,'--',x,dd,'-.','LineWidth',3)
colororder(ax,{'#185A9D','#CA450D','#177749'})
style301(ax,'二阶导数变号时，一阶导数怎样变化','x','y', ...
    [-3.25 3.25],[-2.1 7],-3:0.5:3,-2:6)
legend(ax,{'f','f′','f″'},'Location','northeast','FontSize',19)
fprintf('x = 0   f = %g   d = %g   dd = %g\n',y(x==0),d(x==0),dd(x==0))

%% 【05】 两条折线
fig = figure;
ax = axes(fig);
u = [-2 0 6];
f = [4 3 6];
v = [-2 2 3 6];
g = [1 5 2 5];
plot(ax,u,f,'-o','LineWidth',3,'MarkerSize',9,'MarkerFaceColor','#0072BD')
hold(ax,'on')
plot(ax,v,g,'--s','LineWidth',3,'MarkerSize',9,'MarkerFaceColor','#D95319')
style301(ax,'按相邻顶点读取折线','x','y',[-2.5 6.5],[-0.5 6.5],-2:6,1:6)
legend(ax,{'f','g'},'Location','northwest','FontSize',19)
fprintf('f: %d vertices   g: %d vertices\n',numel(u),numel(v))

%% 【06】 一段抛物线和三段直线
fig = figure;
ax = axes(fig);
u = 0:0.01:2;
F = u.^2-2*u+3;
x = [u 8];
y = [F 6];
v = [0 3 8];
G = [1 4 -1];
plot(ax,x,y,'-','LineWidth',3)
hold(ax,'on')
plot(ax,v,G,'--s','LineWidth',3,'MarkerSize',9,'MarkerFaceColor','#D95319')
plot(ax,[0 1 2 8],[3 2 3 6],'o','Color','#0072BD', ...
    'MarkerSize',9,'MarkerFaceColor','#0072BD')
style301(ax,'抛物线的最低点与折线的转折点','x','y', ...
    [-1.5 8.5],[-1.5 7],-1:8,-1:6)
legend(ax,{'F','G'},'Location','northwest','FontSize',19)
fprintf('F, G on [%g, %g]\n',x(1),x(end))
