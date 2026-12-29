%% 【01】 从两条线读出组合的极限
fig = figure;
ax = axes(fig);
x = [-2.4 -1 NaN -1 3.4];
b = plot(ax,x,x+2,LineWidth=3);
hold(ax,'on')
c = plot(ax,[-2.4 1 NaN 1 3.4],[-2 -2 NaN -1 1.4], ...
    Color='#BA4800',LineWidth=3);
plot(ax,-1,1,'o',Color=b.Color,MarkerFaceColor='w', ...
    MarkerSize=14,LineWidth=2.5)
plot(ax,-1,3,'o',Color=b.Color,MarkerFaceColor=b.Color,MarkerSize=12)
plot(ax,1,-1,'o',Color=c.Color,MarkerFaceColor='w', ...
    MarkerSize=14,LineWidth=2.5)
plot(ax,1,-2,'o',Color=c.Color,MarkerFaceColor=c.Color,MarkerSize=12)
style902(ax,'实心点取值，空心点不取','x','y',[-2.8 4],[-3 6],-2:3,-2:5)
ax.YTickLabel{1} = '';
ax.YTickLabel{5} = '';
text(ax,-.09,-2.35,'−2',HorizontalAlignment='right',FontSize=20)
text(ax,-.09,2.25,'2',HorizontalAlignment='right',FontSize=20)
legend(ax,[b c],{'f','g'},Location='northwest',FontSize=20)
fprintf('%g %g %g\n',b.YData(2),c.YData(2),c.YData(4))

%% 【02】 孔点与另给的点值
fig = figure;
ax = axes(fig);
x = [0:0.01:2 NaN 2:0.01:4];
y = 1./(x+2);
plot(ax,x,y,LineWidth=3)
hold(ax,'on')
plot(ax,2,0.25,'o',MarkerSize=14,LineWidth=3, ...
    Color='#1463A0',MarkerFaceColor='w')
plot(ax,2,0.5,'o',MarkerSize=12, ...
    Color='#BA4800',MarkerFaceColor='#BA4800')
style902(ax,'蓝线留孔，橙点单独赋值','x','y', ...
    [-0.5 4.4],[-0.12 0.64],0:4,[0 0.25 0.5])
fprintf('%.2f %.2f\n',y(201),0.5)

%% 【03】 距离与方向
fig = figure;
ax = axes(fig);
x = [-1 1 3];
plot(ax,x,abs(x-1),LineWidth=3)
style902(ax,'到 1 的距离','x','y',[-1.4 3.5],[-.6 2.6],-1:3,0:2)
ax.Position = [.06 .15 .37 .68];
ax.Title.Position = [.5 1.14 0];
bx = axes(fig);
plot(bx,[-1 1 NaN 1 3],[-1 -1 NaN 1 1],LineWidth=3)
hold(bx,'on')
plot(bx,[1 1],[-1 1],'o',Color='#1463A0',LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=13)
style902(bx,'距离除以增量','x','y',[-1.4 3.5],[-1.6 1.6],-1:3,-1:1)
bx.YTickLabel{1} = '';
text(bx,-.12,-1.19,'−1',HorizontalAlignment='right',FontSize=20)
bx.Position = [.55 .15 .37 .68];
bx.Title.Position = [.5 1.14 0];
fprintf('%g %g %g\n',abs(x-1))

%% 【04】 在一处接近同一高度
fig = figure;
ax = axes(fig);
u = 0:0.005:2;
plot(ax,[-.5 1],[3 0],LineWidth=3)
hold(ax,'on')
plot(ax,1+u.^2,u,LineWidth=3,Color='#BA4800')
plot(ax,1,0,'o',MarkerSize=15,MarkerFaceColor='w', ...
    Color='#1463A0',LineWidth=3)
style902(ax,'左右两段都趋向零','x','y', ...
    [-1 5.6],[-.75 3.5],0:5,0:3)
fprintf('%g %g\n',1+u(1)^2,u(1))

%% 【05】 最大整数函数的台阶
fig = figure;
ax = axes(fig);
hold(ax,'on')
for n = -3:2
    plot(ax,[n n+1],[n n],Color='#1463A0',LineWidth=4)
    plot(ax,n,n,'o',Color='#1463A0',MarkerSize=12, ...
        MarkerFaceColor='#1463A0')
    plot(ax,n+1,n,'o',Color='#1463A0',MarkerSize=13, ...
        MarkerFaceColor='w',LineWidth=2.5)
end
style902(ax,'每一级左闭右开','x','y',[-3.6 3.6],[-3.7 3],-3:3,-3:2)
ax.YTickLabel{3} = '';
text(ax,.12,-1,'−1',FontSize=20)
fprintf('%g %g %g\n',floor([-2.01 -2 -1.99]))

%% 【06】 振荡与平方包络
fig = figure;
ax = axes(fig);
u = linspace(.006,.35,56);
x = [-fliplr(u) u];
b = x.^2;
y = b.*sin(2./x);
t = linspace(-.35,.35,501);
plot(ax,t,t.^2,'--',t,-t.^2,'--',Color='#BA4800',LineWidth=3)
hold(ax,'on')
plot(ax,x,y,'.',Color='#1463A0',MarkerSize=11)
style902(ax,'平方包络内的取样点','x','y', ...
    [-.42 .42],[-.16 .16],-.3:.1:.3,[-.1 -.05 0 .05 .1])
xticklabels(ax,{})
for v = [-.3 -.2 -.1 .1 .2 .3]
    text(ax,v,-.14,replace(compose('%g',v),'-','−'), ...
        FontSize=20,HorizontalAlignment='center')
end
fprintf('%d %g %g\n',numel(x),min(abs(x)),max(abs(x)))

%% 【07】 两条折线上的标记
fig = figure;
ax = axes(fig);
u = [-3 -2 1 3 5];
v = [1 2 3 2 1];
p = plot(ax,u,v,LineWidth=3);
hold(ax,'on')
h = plot(ax,-2,2,'o',Color='#1463A0',MarkerSize=14, ...
    MarkerFaceColor='w',LineWidth=2.5);
j = plot(ax,-2,4,'o',Color='#B54508',MarkerSize=12, ...
    MarkerFaceColor='#B54508');
style902(ax,'函数 f','x','y',[-3.6 5.6],[-2.6 4.8],-3:5,-2:4)
ax.Position = [0.05 0.13 0.38 0.68];
ax.Title.Position = [0.5 1.15 0];
ax.Title.FontSize = 24;
ax.FontSize = 18;
ax = axes(fig);
s = [-3 -2 1 NaN 1 5];
t = [1 1 4 NaN 2 -2];
q = plot(ax,s,t,LineWidth=3);
hold(ax,'on')
a = plot(ax,1,4,'o',Color='#B54508',MarkerSize=12, ...
    MarkerFaceColor='#B54508');
b = plot(ax,1,2,'o',Color='#1463A0',MarkerSize=14, ...
    MarkerFaceColor='w',LineWidth=2.5);
style902(ax,'函数 g','x','y',[-3.6 5.6],[-2.6 4.8],-3:5,-2:4)
ax.Position = [0.55 0.13 0.38 0.68];
ax.Title.Position = [0.5 1.15 0];
ax.Title.FontSize = 24;
ax.FontSize = 18;
fprintf('%g %g %g %g\n',h.YData,j.YData,a.YData,b.YData)
assert(nnz(isnan(p.XData))==0 && nnz(isnan(q.XData))==1)

%% 【08】 根式分母两侧的高度
fig = figure;
ax = axes(fig);
f = @(x) x./(sqrt(4+5*x)-2);
x = [-0.70:0.01:-0.03 NaN 0.03:0.01:1];
p = plot(ax,x,f(x),LineWidth=3);
style902(ax,'分母为根式差时靠近零','x','y', ...
    [-0.8 1.1],[-0.14 1.18],-0.6:0.3:0.9,[0 0.2 0.4 0.6 0.7 0.9 1])
u = [-0.03 0.03];
fprintf('%.2f  %.5f\n',[u;f(u)])
assert(nnz(isnan(p.YData))==1)

%% 【09】 标出纵轴两旁的读数
fig = figure;
ax = axes(fig);
f = @(x) (sqrt(5+2*x)-sqrt(5))./x;
x = [-.45:.001:-.02 NaN .02:.001:.45];
p = plot(ax,x,f(x),LineWidth=3);
hold(ax,'on')
u = [-0.02 0.02];
plot(ax,u,f(u),'o',Color='#B54508', ...
    MarkerFaceColor='#B54508',MarkerSize=8,LineWidth=2)
text(ax,-0.11,0.53,sprintf('%.3f',f(u(1))), ...
    HorizontalAlignment='right',FontSize=22)
text(ax,0.11,0.53,sprintf('%.3f',f(u(2))),FontSize=22)
style902(ax,'根式差商的两个近轴样点','x','y', ...
    [-.5 .5],[-.1 .65],-.4:.2:.4,[0 .1 .2 .3 .4 .6])
fprintf('%.2f  %.6f\n',[u;f(u)])
assert(nnz(isnan(p.YData))==1)

%% 【10】 余弦曲线与平方界
fig = figure;
ax = axes(fig);
x = (-600:600)/600;
b = 2*x.^2;
y = b.*cos(6*pi*x);
p = plot(ax,x,-b,'--',x,b,'--',x,y,'-',LineWidth=3);
p(1).Color = '#1463A0';
p(2).Color = '#1463A0';
p(3).Color = '#B54508';
style902(ax,'蓝虚线为上下界，橙实线为函数值','x','y', ...
    [-1.15 1.15],[-2.4 2.4],-1:0.5:1,-2:2)
xticklabels(ax,{})
for a = [-1 -.5 .5 1]
    text(ax,a,-2.24,replace(compose('%g',a),'-','−'), ...
        FontSize=20,HorizontalAlignment='center')
end
k = [701 801];
fprintf('%.4f %.4f %.4f %.4f\n', ...
    [x(k);-b(k);y(k);b(k)])

%% 【11】 倒数等距的振荡取点
fig = figure;
ax = axes(fig);
t = linspace(1,25,4801);
x = [-1./t NaN 1./fliplr(t)];
y = abs(x).*sqrt(4+x).*sin(2*pi./x);
u = -1:0.001:1;
b = abs(u).*sqrt(4+u);
p = plot(ax,u,-b,'--',u,b,'--',x,y,'-',LineWidth=2.5);
p(1).Color = '#1463A0';
p(2).Color = '#1463A0';
p(3).Color = '#B54508';
style902(ax,'虚线给出界，实线只画到距零 0.04','x','y', ...
    [-1.15 1.15],[-2.65 2.65],-1:0.5:1,-2:2)
xticklabels(ax,{})
for a = [-1 -.5 .5 1]
    text(ax,a,-2.49,replace(compose('%g',a),'-','−'), ...
        FontSize=20,HorizontalAlignment='center')
end
v = [-0.8 0.8];
a = abs(v).*sqrt(4+v);
fprintf('%.1f %.5f %.5f\n',[v;a.*sin(2*pi./v);a])

%% 【12】 方向开关的三个取值
fig = figure;
ax = axes(fig);
x = [-1 2 NaN 2 5];
plot(ax,x,[1 1 NaN -1 -1],LineWidth=3)
hold(ax,'on')
p = plot(ax,[2 2],[1 -1],'o',Color='#1463A0', ...
    LineWidth=2.5,MarkerSize=14,MarkerFaceColor='w');
q = plot(ax,2,0,'o',MarkerSize=12, ...
    Color='#B54508',MarkerFaceColor='#B54508');
style902(ax,'方向检测器的输出','x','s', ...
    [-1.2 5.2],[-1.6 1.6],[-1 0 1 3 4 5],-1:1)
ax.YTickLabel{3} = '';
text(ax,-.08,1.16,'1',FontSize=20,HorizontalAlignment='right')
text(ax,2.1,0.21,'(2, 0)',FontSize=20)
u = [1.9 2 2.1];
s = sign(2-u);
fprintf('%.1f  %d  %d\n',[u;s;abs(s)])
assert(all(p.XData==q.XData))

%% 【13】 沿半周期判号
fig = figure;
ax = axes(fig);
u = -1:0.5:1;
m = (u(1:4)+u(2:5))/2;
s = sign(sin(2*pi*m));
hold(ax,'on')
for k = 1:4
    plot(ax,u(k:k+1),[s(k) s(k)],'-o', ...
        Color='#1463A0',LineWidth=3, ...
        MarkerFaceColor='w',MarkerSize=12)
end
p = plot(ax,u,zeros(size(u)),'o',MarkerSize=11, ...
    MarkerFaceColor='#B54508',Color='#B54508');
style902(ax,'零点单独取值，段内按中点判号','x/π','g', ...
    [-1.2 1.2],[-1.6 1.6],u,-1:1)
ax.YTickLabel{1} = '';
text(ax,.04,-1,'−1',FontSize=20)
fprintf('%d %d %d %d\n',s)
fprintf('%.3g  %d\n',sin(pi),sign(sin(pi)))
assert(all(p.YData==0))

%% 【14】 分两支画商
fig = figure;
ax = axes(fig);
u = [-1 1];
v = [1 3];
plot(ax,u,-(u+2),v,v+2,LineWidth=3)
hold(ax,'on')
p = plot(ax,[1 1],[-3 3],'o',Color='#1463A0', ...
    MarkerSize=14,MarkerFaceColor='w',LineWidth=2.5);
style902(ax,'绝对值分母两侧的直线','x','g', ...
    [-1.3 3.3],[-4.1 6],-1:3,-3:5)
ax.YTickLabel{2} = '';
text(ax,-.06,-2.38,'−2',FontSize=20,HorizontalAlignment='right')
x = [0.99 1 1.01];
y = (x.^2+x-2)./abs(x-1);
fprintf('%.2f  %.2f\n',[x;y])
assert(all(p.XData==1))

%% 【15】 二次曲线的端点归属
fig = figure;
ax = axes(fig);
u = -2:0.01:-1;
v = -1:0.01:1;
plot(ax,u,u.^2+2,v,(v+2).^2,LineWidth=3)
hold(ax,'on')
p = plot(ax,-1,1,'o',Color='#B54508', ...
    LineWidth=2.5,MarkerSize=14,MarkerFaceColor='w');
q = plot(ax,-1,3,'o',Color='#1463A0', ...
    MarkerSize=12,MarkerFaceColor='#1463A0');
style902(ax,'交接点归入左支','x','f', ...
    [-2.3 1.3],[-1.2 10],-2:1,[0 1 3 5 7 9])
x = [-1.1 -1 -0.9];
k = x<=-1;
y = zeros(size(x));
y(k) = x(k).^2+2;
y(~k) = (x(~k)+2).^2;
fprintf('%.1f  %d  %.2f\n',[x;k;y])
assert(p.XData==q.XData && p.YData~=q.YData)

%% 【16】 两个分界的空实点
fig = figure;
ax = axes(fig);
u = [-4 -1];
v = -1:0.01:2;
w = [2 4];
plot(ax,u,u+3,v,3-v.^2,w,w-1,LineWidth=3)
hold(ax,'on')
openXY = [-1 2; 2 1];
solidXY = [-1 -2; 2 -1];
p = plot(ax,openXY(:,1),openXY(:,2),'o', ...
    Color='#1463A0',MarkerFaceColor='w', ...
    LineWidth=2.5,MarkerSize=14);
q = plot(ax,solidXY(:,1),solidXY(:,2),'o', ...
    Color='#B54508',MarkerSize=12,MarkerFaceColor='#B54508');
style902(ax,'分别检查两处接缝','x','g', ...
    [-4.4 4.4],[-2.8 3.8],-4:4,-2:3)
ax.YTickLabel{6} = '';
text(ax,-.11,3.31,'3',FontSize=20,HorizontalAlignment='right')
fprintf('%d  %d\n',[openXY;solidXY].')

%% 【17】 取整后的余弦
fig = figure;
ax = axes(fig);
t = [0.5 0.75 NaN 0.75 1 NaN 1 1.25 NaN 1.25 1.5];
y = [1 1 NaN 2 2 NaN 2 2 NaN 1 1];
trace = plot(ax,t,y,LineWidth=3,Color='#1463A0');
hold(ax,'on')
hole = plot(ax,[0.75 1 1.25],[1 2 1],'o', ...
    MarkerSize=14,MarkerFaceColor='w',LineWidth=2.5,Color='#1463A0');
u = [0.5 0.75 1 1.25 1.5];
v = [1 2 3 2 1];
dot = plot(ax,u,v,'o',MarkerSize=11, ...
    MarkerFaceColor='#B54508',Color='#B54508');
style902(ax,'取整后的余弦','t','F(t)',[-0.16 1.76], ...
    [-0.45 3.6],0:0.25:1.5,0:3)
fprintf('%.2f %d\n',[u;v])

%% 【18】 两圆与过交点的直线
fig = figure;
ax = axes(fig);
r = 2.4;
X = r^2/4;
Y = r*sqrt(1-(r/4)^2);
s = r*X/(r-Y);
t = linspace(0,2*pi,721);
blue = plot(ax,2+2*cos(t),2*sin(t),LineWidth=3,Color='#1463A0');
hold(ax,'on')
red = plot(ax,r*cos(t),r*sin(t),LineWidth=3,Color='#C43828');
linePQ = plot(ax,[0 s],[r 0],LineWidth=3,Color='#167753');
plot(ax,[0 X s],[r Y 0],'o',MarkerSize=10, ...
    Color='#173B5D',MarkerFaceColor='#173B5D')
style902(ax,'两圆与直线 PQ（r = 2.4）','x','y', ...
    [-3 10.3],[-3.55 3.55],-2:2:8,-2:2:2)
ax.XTickLabel{4} = '';
text(ax,4.23,-.38,'4',FontSize=20)
ax.DataAspectRatio = [1 1 1];
text(ax,[-0.55 X+0.05 s+0.12],[r+0.36 Y+0.5 0.44], ...
    {'P','Q','R'},FontSize=22,FontWeight='bold',Color='#173B5D')
fprintf('%.2f %.2f %.2f\n',X,Y,s)
