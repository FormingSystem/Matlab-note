%% 【01】 GC 同一个横坐标处的两个增量
x = 0:0.01:2.2;
y = x.^2;
L = 1+2*(x-1);
ax = axes(figure);
lines = plot(ax,x,y,'-',x,L,'--',[1 2],[1 1],':', ...
    [2 2],[1 3],'-o',[2 2],[3 4],'-s','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'同一个横坐标处的两个增量','x','y', ...
    [-0.2 2.5],[-1.3 5],0:0.5:2, -1:5)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'x^2','L','y = 1','dy','Δy - dy'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('dy %g   change %g\n',L(201)-1,y(201)-1)

%% 【02】 G66 函数的奇性与导函数的偶性
x = linspace(-pi,pi,801);
f = x.*exp(cos(x));
d = exp(cos(x)).*(1-x.*sin(x));
ax = axes(figure);
lines = plot(ax,x,f,'-',x,d,'--','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'函数的奇性与导函数的偶性','x','y', ...
    [-3.5 3.5],[-3 3.2],-3:3,-2:3)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'f','一阶导数'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('slope: %.4f %.4f %.4f\n',d([401 601 801]))

%% 【03】 G67a 同一条曲线的两个切点
x = 0:0.01:6;
f = x.*sqrt(6-x);
a = 1.5*x+1;
b = 12.5-1.5*x;
ax = axes(figure);
lines = plot(ax,x,f,'-',x,a,'--',x,b,'-.',[2 5],[4 5],'o','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'同一条曲线的两个切点','x','y', ...
    [-0.3 6.4],[-0.7 13],0:6,0:2:12)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'f','x = 2 处切线','x = 5 处切线','切点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('height: %g %g\n',f([201 501]))

%% 【04】 G67b 有限的高度和越来越陡的切线
x = 0:0.01:6;
u = 0:0.01:5.9;
f = x.*sqrt(6-x);
d = (12-3*u)./(2*sqrt(6-u));
ax = axes(figure);
lines = plot(ax,x,f,'-',u,d,'--','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'有限的高度和越来越陡的切线','x','y', ...
    [-0.4 6.4],[-10 7],0:6,-8:2:6)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'f','一阶导数'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('at 4: %.4f %g   last slope %.4f\n',f(401),d(401),d(end))

%% 【05】 G68 两次求导，分别观察过零位置
x = -1:0.002:1;
f = 2*x-tan(x);
d = 2-sec(x).^2;
a = -2*sec(x).^2.*tan(x);
ax = axes(figure);
lines = plot(ax,x,f,'-',x,d,'--',x,a,'-.','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'两次求导，分别观察过零位置','x','y', ...
    [-1.1 1.1],[-11 11],-1:0.2:1,-10:2:10)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'f','一阶导数','二阶导数'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('at zero: %g %g %.1f\n',f(501),d(501),a(501))

%% 【06】 G74 从折线的斜率读出导数
x = [0 3 6];
f = [5 2 8];
v = [0 6 6];
ax = axes(figure);
lines = plot(ax,x,f,'-o',x,v,'--s','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'从折线的斜率读出导数','x','y', ...
    [-0.4 6.5],[-0.5 8.5],0:6,0:8)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'f','g'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('slopes f: %g %g   g: %g %g\n',diff(f)./diff(x),diff(v)./diff(x))

%% 【07】 G86 区间两端与指定位置
x = 0:0.01:7;
f = @(u) u+2*sin(u);
t = 1:4;
ax = axes(figure);
lines = plot(ax,x,f(x),'-',t,f(t),'o','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'区间两端与指定位置','x','y', ...
    [-0.5 7.5],[-1 9],0:7,0:8)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'f','指定位置'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('heights: %.4f %.4f %.4f %.4f\n',f(t))

%% 【08】 G93 位置、速度与加速度随时间的变化
t = 0:0.005:3;
y = t.^3-3*t.^2+2;
v = 3*t.*(t-2);
a = 6*(t-1);
ax = axes(figure);
lines = plot(ax,t,y,'-',t,v,'--',t,a,'-.','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'位置、速度与加速度随时间的变化','t / s','数值', ...
    [-0.2 3.3],[-7 13],0:0.5:3,-6:2:12)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'位置 mm','速度 mm/s','加速度 mm/s^2'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('distance_mm: %g\n',sum(abs(diff(y))))

%% 【09】 G104 斜段的水平跨距和升高
x = [0 600];
y = [0 250];
ax = axes(figure);
lines = plot(ax,x,y,'-o',[0 600 600],[0 0 250],'--','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'斜段的水平跨距和升高','x / mm','y / mm', ...
    [-65 695],[-55 325],0:100:600,0:50:250)
daspect(ax,[1 1 1])
text(ax,155,190,'沿带向右上方  130 mm/s','FontSize',21)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'输送带','水平与竖直投影'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('length_mm: %g\n',hypot(x(2),y(2)))

%% 【10】 G106 圆弧、切线与误差边界
x = linspace(-4,4,801);
y = sqrt(16-x.^2);
p = [-1 1]*sqrt(63)/8;
ax = axes(figure);
lines = plot(ax,x,y,'-',[-4 4],[4 4],'-.', ...
    [-4 4],[1 1]*31/8,'--',p,[1 1]*31/8,'o','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'圆弧、切线与误差边界','x','y', ...
    [-4.5 4.5],[-0.25 4.4],-4:4,0:4)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'圆弧','切线','允许下限','边界点'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('bounds: %.6f %.6f\n',p)

%% 【11】 G107 立方根近似的绝对误差
x = linspace(-1/3,1,1201);
e = abs(1+x-nthroot(1+3*x,3));
ax = axes(figure);
lines = plot(ax,x,e,'-',[-1/3 1],[0.1 0.1],'--','LineWidth',4);
colororder(ax,{'#16548C','#BD4016','#00725D','#783886'})
style301(ax,'立方根近似的绝对误差','x','y', ...
    [-0.38 1.08],[-0.06 0.75],(-3:10)/10,0:0.1:0.7)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'绝对误差','限值 0.1'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('end errors: %.6f %.6f\n',e([1 end]))
