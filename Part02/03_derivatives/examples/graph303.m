%% 【01】 沿正弦曲线读斜率
fig = figure;
ax = axes(fig);
x = linspace(-pi,pi,801);
plot(ax,x,sin(x),'-',x,cos(x),'--','LineWidth',4)
hold(ax,'on')
u = -1:0.5:1;
a = pi*u;
v = sinpi(u);
m = cospi(u);
for j = 1:numel(u)
    w = [-0.34 0.34];
    plot(ax,a(j)+w,v(j)+m(j)*w,'Color','#6740AF','LineWidth',5)
end
plot(ax,a,v,'ko','MarkerFaceColor','k','MarkerSize',10,'LineWidth',2)
colororder(ax,{'#185A9D','#BB420C'})
style301(ax,'正弦曲线上五处切线的斜率','x','y', ...
    [-3.8 3.8],[-1.35 1.9],-3:3,-1:0.5:1.5)
legend(ax,{'sin x','cos x','切线段'}, ...
    'Location','northwest','Orientation','horizontal','FontSize',18)
fprintf('slopes %g %g %g %g %g\n',m)

%% 【02】 乘积和它的导数
fig = figure;
ax = axes(fig);
x = linspace(-pi,pi,801);
y = x.*sin(x);
d = sin(x)+x.*cos(x);
plot(ax,x,y,'-',x,d,'--','LineWidth',4)
hold(ax,'on')
plot(ax,[pi pi],[0 -pi],'ko:','LineWidth',2,'MarkerFaceColor','k')
colororder(ax,{'#185A9D','#BB420C'})
style301(ax,'乘积为零，斜率也为零吗','x','y', ...
    [-3.65 3.65],[-3.6 4.65],-3:3,-3:4)
legend(ax,{'x sin x','导函数','同一横坐标'}, ...
    'Location','northwest','Orientation','horizontal','FontSize',18)
fprintf('at pi: value %.4f slope %.4f\n',y(end),d(end))

%% 【03】 原分式的孔与水平切线
fig = figure;
ax = axes(fig);
pole = [-3 1]*pi/4;
hole = [-1 1]*pi/2;
t = [-1 3]*pi/4;
y = [1 -1]/sqrt(2);
edge = sort([-pi pole hole pi]);
hold(ax,'on')
for j = 1:5
    x = linspace(edge(j),edge(j+1),603);
    x = x(1+(j>1):end-(j<5));
    f = 1./(cos(x)-sin(x));
    plot(ax,x,f,'Color','#185A9D','LineWidth',4);
end
xline(ax,pole,':','Color','#834919','LineWidth',3);
plot(ax,hole,[1 -1],'ko','MarkerSize',13, ...
    'MarkerFaceColor','w','LineWidth',3);
for j = 1:2
    w = [-0.50 0 0.50];
    plot(ax,t(j)+w,y(j)+0*w,'-o','MarkerIndices',2, ...
        'Color','#C73328','LineWidth',4,'MarkerFaceColor','#C73328');
end
style301(ax,'先排除孔和极点，再画水平切线','x','y', ...
    [-3.5 3.5],[-2.5 2.5],-3:3,-2:2)
fprintf('tangent levels %.5f %.5f\n',y)

%% 【04】 一个周期内的三个读数
fig = figure;
ax = axes(fig);
t = linspace(0,2*pi,801);
s = 6*cos(t);
v = -6*sin(t);
a = -6*cos(t);
plot(ax,t,s,'-',t,v,'--',t,a,'-.','LineWidth',4)
hold(ax,'on')
plot(ax,[pi/2 3*pi/2],[-6 6],'ko','MarkerFaceColor','k','MarkerSize',8)
colororder(ax,{'#185A9D','#BB420C','#007169'})
style301(ax,'位移、速度和加速度随时间的变化','t (s)','数值', ...
    [-0.55 6.95],[-7.5 10.5],0:6,-6:3:9)
legend(ax,{'位移 (mm)','速度 (mm/s)','加速度 (mm/s²)'}, ...
    'Location','northeast','Orientation','horizontal','FontSize',18)
fprintf('first crossing %.4f s, velocity %.1f mm/s\n',t(201),v(201))

%% 【05】 单位圆上的三个面积
fig = figure;
ax = axes(fig);
h = pi/4;
u = linspace(0,h,201);
c = cos(h);
s = sin(h);
plot(ax,[0 1 1 0],[0 0 tan(h) 0],'-','Color','#9C410A','LineWidth',4)
hold(ax,'on')
plot(ax,cos(u),sin(u),'-','Color','#185A9D','LineWidth',5)
plot(ax,[c 1],[s 0],'--','Color','#007169','LineWidth',4)
plot(ax,0.21*cos(u),0.21*sin(u),'k','LineWidth',2)
style301(ax,'单位圆内的三角形、扇形与外侧三角形','x','y', ...
    [-0.61 2.095],[-0.2 1.2],0:0.5:2,0:0.5:1)
axis(ax,'equal')
xlim(ax,[-0.61 2.095])
ylim(ax,[-0.2 1.2])
text(ax,[-0.10 1.00 c-0.10 1.04 0.24],[-0.07 -0.08 s+0.04 1.02 0.10], ...
    {'O','A','B','C','h'},'FontSize',21,'FontWeight','bold')
legend(ax,{'外三角形 OAC','圆弧 AB','内三角形的边 AB'}, ...
    'Location','east','FontSize',18)
fprintf('twice area %.5f %.5f %.5f\n',s,h,tan(h))

%% 【06】 换过系数后重新寻找切点
fig = figure;
ax = axes(fig);
pole = -atan(2)+[0 1]*pi;
hole = [-1 1]*pi/2;
t = atan(0.5)+[-1 0]*pi;
y = [-1 1]/sqrt(5);
edge = sort([-pi pole hole pi]);
hold(ax,'on')
for j = 1:5
    x = linspace(edge(j),edge(j+1),603);
    x = x(1+(j>1):end-(j<5));
    f = 1./(2*cos(x)+sin(x));
    plot(ax,x,f,'Color','#185A9D','LineWidth',4);
end
xline(ax,pole,':','Color','#834919','LineWidth',3);
plot(ax,hole,[-1 1],'ko','MarkerSize',13, ...
    'MarkerFaceColor','w','LineWidth',3);
for j = 1:2
    w = [-0.35 0 0.35];
    plot(ax,t(j)+w,y(j)+0*w,'-o','MarkerIndices',2, ...
        'Color','#C73328','LineWidth',4,'MarkerFaceColor','#C73328');
end
style301(ax,'换过系数，孔、极点和水平切点怎样移动','x','y', ...
    [-3.5 3.5],[-1.65 1.65],-3:3,-1.5:0.5:1.5)
fprintf('tangent levels %.5f %.5f\n',y)
