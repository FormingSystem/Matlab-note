%% 【01】 两段直线与一段抛物线
fig = figure;
ax = axes(fig);
u = [-5 0];
x = 0:0.1:30;
v = [30 35];
y = 0.8*x - 0.04*x.^2;
plot(ax,u,0.8*u,x,y,v,36-1.6*v,'LineWidth',4)
hold(ax,'on')
plot(ax,[0 30],y([1 end]),'ko','MarkerFaceColor','k','MarkerSize',10)
text(ax,0.7,-1.5,'P (0, 0)','FontSize',20)
text(ax,30.6,-11,'Q (30, −12)','FontSize',20,'BackgroundColor','w')
colororder(ax,{'#12675E','#185A9D','#6C418A'})
style301(ax,'在 P 和 Q 处接上直线','x (m)','y (m)',[-12 42],[-21 7],-10:5:40,-20:4:4)
legend(ax,{'上升直线','抛物线','下降直线'},'Location','south','FontSize',19)
fprintf('P = (0, %g)   Q = (30, %g)\n',y(1),y(end))

%% 【02】 同一对接头，两种高度曲线
fig = figure;
ax = axes(fig);
g = [-2/405 0 4/5 0];
q = [-2/45 14/15 -2/15];
h = [2/405 -4/9 176/15 -292/3];
x = 0:0.1:30;
y = 0.8*x - 0.04*x.^2;
z = polyval(q,x);
z(x<3) = polyval(g,x(x<3));
z(x>27) = polyval(h,x(x>27));
plot(ax,x,y,'--',x,z,'-','LineWidth',3)
hold(ax,'on')
plot(ax,10,y(x==10),'o',10.5,z(x==10.5),'d','MarkerSize',10,'LineWidth',3)
plot(ax,[-5 0 NaN 30 35],[-4 0 NaN -12 -20],'k-','LineWidth',3)
colororder(ax,{'#185A9D','#CA450D'})
style301(ax,'接头位置相同，最高点改变了','x (m)','y (m)',[-12 42],[-21 7],-10:5:40,-20:4:4)
legend(ax,{'原方案','三段方案','原方案顶点','三段方案顶点','两端直线'}, ...
    'Location','south','FontSize',18)
fprintf('at 10 m: %.4f m\nat 10.5 m: %.4f m\n',y(x==10),z(x==10.5))

%% 【03】 接头处的二阶导数
fig = figure;
a = axes(fig);
plot(a,[-5 0 NaN 0 30 NaN 30 35],[0 0 NaN -0.08 -0.08 NaN 0 0], ...
    '--','Color','#185A9D','LineWidth',4)
hold(a,'on')
plot(a,[0 30 0 30],[0 0 -0.08 -0.08],'o','Color','#185A9D','MarkerSize',13, ...
    'MarkerFaceColor','w','LineWidth',3)
b = axes(fig);
x = [-5 0 3 27 30 35];
d = [0 0 -4/45 -4/45 0 0];
plot(b,x,d,'-','Color','#CA450D','LineWidth',4)
hold(b,'on')
plot(b,x(2:5),d(2:5),'o','Color','#CA450D','MarkerFaceColor','#CA450D','MarkerSize',10)
ticks = [-5 0 3 15 27 30 35];
style301(a,'原方案　空圈处没有二阶导数','x (m)','y″ (1/m)', ...
    [-7 37],[-0.11 0.02],ticks,[-0.08 -0.04])
style301(b,'三段方案　各接头的二阶导数连续','x (m)','y″ (1/m)', ...
    [-7 37],[-0.11 0.02],ticks,[-0.08 -0.04])
a.Position = [0.1 0.59 0.80 0.30];
b.Position = [0.1 0.09 0.80 0.30];
a.YLabel.Position = [-5.6 0.033 0];
b.YLabel.Position = [-5.6 0.033 0];
fprintf('x = %g m   d2 = %.5f /m\n',[x(2:5); d(2:5)])
