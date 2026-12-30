%% 【01】 横坐标与正弦相乘
fig = figure;
ax = axes(fig);
a = pi/2;
x = sort([-1:0.01:3 a]);
y = x.*sin(x);
T = x;
plot(ax,x,y,'-',x,T,'--','LineWidth',3)
hold(ax,'on')
plot(ax,a,a,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'正弦的顶点与乘积的切线','x','y',[-1 3],[-1.3 3.3],-0.5:0.5:2.5,-1:0.5:3)
legend(ax,{'原曲线','切线'},'Location','northwest','FontSize',19)
fprintf('x = %.6f   y = %.6f   T = %.6f\n',a,y(x==a),T(x==a))

%% 【02】 一次项与余弦相加
fig = figure;
ax = axes(fig);
a = pi/6;
x = sort([-1:0.01:4 a]);
y = x+2*cos(x);
T = a+sqrt(3)+zeros(size(x));
plot(ax,x,y,'-',x,T,'--','LineWidth',3)
hold(ax,'on')
plot(ax,a,T(x==a),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'两项斜率之和为零','x','y',[-1 4],[-0.5 3.3],-0.5:0.5:3.5,0:0.5:3)
legend(ax,{'原曲线','切线'},'Location','northeast','FontSize',19)
fprintf('x = %.6f   y = %.6f   T = %.6f\n',a,y(x==a),T(x==a))

%% 【03】 只在正割的一条分支上比较
fig = figure;
ax = axes(fig);
x = -1.25:0.005:1.25;
y = 2*sec(x)-x;
d = 2*sec(x).*tan(x)-1;
a = asin(sqrt(2)-1);
plot(ax,x,y,'-',x,d,'--','LineWidth',3)
hold(ax,'on')
plot(ax,a,0,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'导数从负到正的转折','x','y',[-1.4 1.4],[-22 20],-1.2:0.3:1.2,-20:5:15)
legend(ax,{'f','f′'},'Location','northwest','FontSize',19)
fprintf('x = %.6f   f = %.6f\n',a,2*sec(a)-a)

%% 【04】 同看函数与两阶导数
fig = figure;
ax = axes(fig);
x = -3:0.005:1;
y = exp(x).*sin(x);
d = exp(x).*(sin(x)+cos(x));
dd = 2*exp(x).*cos(x);
plot(ax,x,y,'-',x,d,'--',x,dd,'-.','LineWidth',3)
style301(ax,'两次求导与曲线的转向','x','y',[-3 1.2],[-0.8 4.2],-2.5:0.5:1,-0.5:0.5:4)
legend(ax,{'f','f′','f″'},'Location','northwest','FontSize',19)
fprintf('x = 0   f = %g   d = %g   dd = %g\n',y(x==0),d(x==0),dd(x==0))
