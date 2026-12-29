%% 【01】 同一段曲线的三个版本
fig = figure;
f = @(x) (x-2)./(x.^2-4);
x = [0:0.01:1.99 NaN 2.01:0.01:4];
y = f(x);
values = [NaN 1/4 1/2];
names = ["没有点值" "补在孔上" "另定点值"];
panels = [axes(fig) axes(fig) axes(fig)];
for k = 1:3
    ax = panels(k);
    plot(ax,x,y,LineWidth=3)
    hold(ax,'on')
    plot(ax,2,1/4,'o',MarkerSize=13,MarkerFaceColor='w', ...
        Color='#1463A0',LineWidth=2.5)
    plot(ax,2,values(k),'o',MarkerSize=11, ...
        MarkerFaceColor='#B54508',Color='#B54508')
    style902(ax,names(k),'x','y',[-0.6 4.3],[-0.08 0.68],0:2:4,[0 0.25 0.5])
    ax.Position = [0.043+0.331*(k-1) 0.15 0.25 0.68];
    ax.Title.Position = [0.5 1.15 0];
    ax.Title.FontSize = 24;
    ax.FontSize = 18;
end
fprintf('%g  %g  %g\n',values)

%% 【02】 放大根式商的图像
fig = figure;
f = @(t) (sqrt(4+t.^2)-2)./t.^2;
g = @(t) 1./(sqrt(4+t.^2)+2);
span = [2 1e-7];
names = ["原区间，t = 2z" "局部，t = 10⁻⁷z"];
panels = [axes(fig) axes(fig)];
for k = 1:2
    ax = panels(k);
    z = [-1:0.002:-0.002 NaN 0.002:0.002:1];
    t = span(k)*z;
    y = f(t);
    plot(ax,z,y,'-',z,g(t),'--',LineWidth=2.6);
    colororder(ax,{'#1463A0','#B54508'})
    style902(ax,names(k),'z','y',[-1.15 1.15],[-0.08 0.55],-1:0.5:1,[0 0.2 0.4])
    ax.Position = [0.065+0.495*(k-1) 0.13 0.38 0.68];
    ax.Title.Position = [0.5 1.16 0];
    ax.Title.FontSize = 24;
    ax.FontSize = 18;
    hold(ax,'on')
    plot(ax,0,0.25,'o',Color='#B54508',MarkerFaceColor='w',MarkerSize=11,LineWidth=2)
    if k==2
        plot(ax,0,0,'o',Color='#1463A0',MarkerFaceColor='w',MarkerSize=12,LineWidth=2)
    end
    fprintf('%g  %g  %g\n',span(k),min(y),max(y))
end

%% 【03】 实点和空圈分别记录什么
fig = figure;
ax = axes(fig);
x = [-2 0 NaN 0 2 NaN 2 4];
u = [0 0 NaN 3.3 3.3 NaN 3.3 3.3];
plot(ax,x,u,LineWidth=4)
hold(ax,'on')
plot(ax,[0 2],[0 3.3],'o',MarkerSize=14,LineWidth=2.5, ...
    Color='#1463A0',MarkerFaceColor='w')
plot(ax,[0 2],[3.3 1],'o',MarkerSize=12, ...
    Color='#B54508',MarkerFaceColor='#B54508')
style902(ax,'先沿左右两段读，再找实点','t (ms)','U (V)', ...
    [-2.4 4.5],[-0.9 4.4],-2:4,[0 1 2 3.3])
ax.YTickLabel = {'','1','2',''};
text(ax,-0.13,3.52,'3.3',HorizontalAlignment='right',FontSize=20)
fprintf('%g %g\n',[0 2;3.3 1])

%% 【04】 观察有限个周期
fig = figure;
ax = axes(fig);
n = 1:4;
p = 1./(2*n);
q = 1./(2*n+0.5);
f = @(x) sin(pi./x);
x = linspace(0.11,0.54,3200);
plot(ax,x,f(x),LineWidth=3)
hold(ax,'on')
plot(ax,p,f(p),'o',MarkerSize=11,MarkerFaceColor='#B54508',Color='#B54508')
plot(ax,q,f(q),'s',MarkerSize=11,MarkerFaceColor='#007965',Color='#007965')
style902(ax,'只画出距离零点还有一段的曲线','x','y', ...
    [-0.04 0.59],[-1.4 1.4],[0 0.1 0.2 0.3 0.4 0.5],-1:1)
ax.XTickLabel = {};
text(ax,0.1:0.1:0.5,-1.27*ones(1,5),{'0.1','0.2','0.3','0.4','0.5'}, ...
    FontSize=20,HorizontalAlignment='center')
fprintf('%.3f  %.3f\n',[p;q])

%% 【05】 两支曲线要分开画
fig = figure;
ax = axes(fig);
x = [linspace(-2,1.9,400) NaN linspace(2.1,5,400)];
y = (x+1)./(x-2);
plot(ax,x,y,LineWidth=3.5)
hold(ax,'on')
plot(ax,[2 2],[-12 12],'--',Color='#B54508',LineWidth=2.5)
style902(ax,'分母变号，左右两支不相连','x','y', ...
    [-2.5 5.6],[-12 12],-2:5,-10:5:10)
ax.XTickLabel = {'−2','−1','','1','','3','4','5'};
text(ax,2,-1.2,'2',FontSize=20,HorizontalAlignment='center',BackgroundColor='w')
fprintf('%.1f %g\n',[x([400 402]);y([400 402])])

%% 【06】 正切和对数的不同边界
fig = figure;
ax = axes(fig);
a = pi/2;
x = linspace(-2.8,2.8,1501);
y = tan(x);
y(abs(cos(x))<0.04) = NaN;
plot(ax,x,y,LineWidth=3.2)
hold(ax,'on')
plot(ax,[-a -a NaN a a],[-6 6 NaN -6 6],'--',LineWidth=2.2,Color='#B54508')
style902(ax,'正切的相邻两条渐近线','x','y',[-3 3],[-6 6],[-a 0 a],-4:2:4)
ax.XTickLabel = {};
text(ax,[-a a],[-0.85 -0.85],{'−π/2','π/2'},FontSize=18, ...
    HorizontalAlignment='center',BackgroundColor='w')
ax.Position = [0.055 0.12 0.39 0.71];
ax.Title.Position = [0.5 1.13 0];
ax.Title.FontSize = 24;
ax.FontSize = 18;
ax = axes(fig);
t = logspace(-3,log10(4),600);
plot(ax,t,log(t),LineWidth=3.2)
style902(ax,'自然对数只画正半轴','x','y',[-1 4.5],[-6 2],0:4,-4:2:2)
ax.XTickLabel = {};
text(ax,1:4,-0.46*ones(1,4),{'1','2','3','4'},FontSize=18,HorizontalAlignment='center')
ax.Position = [0.555 0.12 0.39 0.71];
ax.Title.Position = [0.5 1.13 0];
ax.Title.FontSize = 24;
ax.FontSize = 18;
fprintf('%.5f %.5f\n',a,log(t(1)))

%% 【07】 沿线段读两个指定位置
fig = figure;
ax = axes(fig);
hold(ax,'on')
x = [2 4];
y = x/2;
plot(ax,[0.3 2],[2 3],Color='#1463A0',LineWidth=3.5)
plot(ax,[2 5.8],[1 2.9],Color='#1463A0',LineWidth=3.5)
plot(ax,x,y,'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,2,3,'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'沿线段读两个指定位置','x','y', ...
    [-0.3 6.4], [-0.4 4.5], 0:6, 0:4)
fprintf('%g  %g\n',x,y)

%% 【08】 从两侧靠近同一竖线
fig = figure;
ax = axes(fig);
hold(ax,'on')
u = @(x) 2+(x-3).^2;
v = @(x) 5-(x-3).^2;
s = linspace(1.2,3);
t = linspace(3,4.8);
plot(ax,s,u(s),Color='#1463A0',LineWidth=3.5)
plot(ax,t,v(t),Color='#1463A0',LineWidth=3.5)
plot(ax,[3 3],[u(3) v(3)],'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,3,4,'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'从两侧靠近同一竖线','x','y', ...
    [-0.3 6.4], [-0.45 6.6], 0:6, 0:6)
fprintf('%.4f  %.4f  %.4f\n',u(2.99),4,v(3.01))

%% 【09】 在三个位置分别读左右两侧
fig = figure;
ax = axes(fig);
hold(ax,'on')
f = @(x) 3+sin(2*pi./(x-5));
x = linspace(5.125,7,5001);
plot(ax,[0.3 3],[1.3 4],Color='#1463A0',LineWidth=3.5)
plot(ax,[3 5],[6 3],Color='#1463A0',LineWidth=3.5)
plot(ax,x,f(x),Color='#1463A0',LineWidth=3.5)
n = [2 8 16];
u = 5+1./n;
v = 5+1./(n+0.25);
plot(ax,[1 3 5],[2 6 3],'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,3,4,'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'在三个位置分别读左右两侧','x','y', ...
    [-0.4 7.6], [-0.5 7.25], 0:7, 0:7)
fprintf('%d  %.6f  %.6f\n',[n;f(u);f(v)])

%% 【10】 从图上按条件找位置
fig = figure;
ax = axes(fig);
hold(ax,'on')
plot(ax,[0.25 1],[1.25 2],Color='#1463A0',LineWidth=3.5)
plot(ax,[1 3],[4 2],Color='#1463A0',LineWidth=3.5)
plot(ax,[3 5.5],[5 2.5],Color='#1463A0',LineWidth=3.5)
x = 1:4;
L = [2 3 2 4];
R = [4 3 5 4];
value = [NaN NaN 5 1];
known = isfinite(value);
agreeLR = L==R;
plot(ax,[1 1 2 3 4],[2 4 3 2 4],'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,[3 4],[5 1],'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'从图上按条件找位置','x','y', ...
    [-0.3 6.4], [-0.45 6.6], 0:6, 0:6)
fprintf('%d\n',x(known & ~agreeLR))
fprintf('%d\n',x(~known & agreeLR))
fprintf('%d  %d\n',x(~agreeLR))
fprintf('%d\n',x(known & R==value & L~=value))

%% 【11】 在两处分别追踪曲线的去向
fig = figure;
ax = axes(fig);
hold(ax,'on')
f = @(x) 2./(x-2).^2+1./(5-x);
x1 = linspace(0.5,1.98,401);
x2 = linspace(2.02,4.98,801);
x3 = linspace(5.02,6.8,401);
plot(ax,x1,f(x1),Color='#1463A0',LineWidth=3.5)
plot(ax,x2,f(x2),Color='#1463A0',LineWidth=3.5)
plot(ax,x3,f(x3),Color='#1463A0',LineWidth=3.5)
a = [2 5];
hold(ax,'off')
style902(ax,'在两处分别追踪曲线的去向','x','y', ...
    [-0.4 7.4], [-6.5 8.5], 0:7, -6:2:8)
ax.XTickLabel(7:8) = {'' ''};
text(ax,[6 7],[0.8 0.8],{'6','7'},HorizontalAlignment='center', ...
    FontSize=20,Color=ax.XColor)
fprintf('%g  %.2f  %.2f\n',[a;f(a-0.01);f(a+0.01)])

%% 【12】 逐段追踪四支曲线
fig = figure;
ax = axes(fig);
hold(ax,'on')
f = @(x) -1./(x-1).^2+1./(x-3).^2+1./(x-5);
edges = [0.15 1 3 5 6.85];
for k = 1:4
    x = linspace(edges(k)+0.01,edges(k+1)-0.01,501);
    plot(ax,x,f(x),Color='#1463A0',LineWidth=3.5)
end
a = [1 3 5];
hold(ax,'off')
style902(ax,'逐段追踪四支曲线','x','y', ...
    [-0.4 7.4], [-8.5 8.5], [0 1 3 5 7], -8:2:8)
fprintf('%g  %.2f  %.2f\n',[a;f(a-0.01);f(a+0.01)])

%% 【13】 周期复位的给定电压
fig = figure;
ax = axes(fig);
hold(ax,'on')
for k = 0:2:6
    plot(ax,k+[0 2],[3 1],Color='#1463A0',LineWidth=3.5)
end
t = [3.99 4 4.01];
u = 3-mod(t,2);
plot(ax,2:2:8,ones(1,4),'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,0:2:8,3*ones(1,5),'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'周期复位的给定电压','t (ms)','U (V)', ...
    [-0.6 8.6], [-0.3 3.6], 0:8, 0:0.5:3)
ax.YTickLabel{7} = '';
text(ax,-0.21,3,'3',HorizontalAlignment='right',FontSize=20,Color=ax.YColor)
fprintf('%.2f  %.2f\n',[t;u])

%% 【14】 在两个接缝处检查各段的高度
fig = figure;
ax = axes(fig);
hold(ax,'on')
u = linspace(-1,1);
v = [1 4];
w = linspace(4,6);
a = 1+exp(u-1);
b = v+1;
c = 2+log(w-3);
plot(ax,u,a,Color='#1463A0',LineWidth=3.5)
plot(ax,v,b,Color='#1463A0',LineWidth=3.5)
plot(ax,w,c,Color='#1463A0',LineWidth=3.5)
plot(ax,[4 4],[5 2],'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,1,2,'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'在两个接缝处检查各段的高度','x','y', ...
    [-1.4 6.5], [-0.45 6.6], -1:6, 0:6)
fprintf('%g  %g  %g  %g\n',a(end),b,c(1))

%% 【15】 用实立方根画出左段
fig = figure;
ax = axes(fig);
hold(ax,'on')
u = linspace(0.2,2);
v = [2 4];
w = linspace(4,5.3);
a = 3+nthroot(u-3,3);
c = 4+(w-4).^2;
plot(ax,u,a,Color='#1463A0',LineWidth=3.5)
plot(ax,v,v,Color='#1463A0',LineWidth=3.5)
plot(ax,w,c,Color='#1463A0',LineWidth=3.5)
plot(ax,4,4,'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,2,2,'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'用实立方根画出左段','x','y', ...
    [-0.3 6.4], [-0.45 6.6], 0:6, 0:6)
fprintf('%g  %g  %g  %g\n',a(end),v,c(1))

%% 【16】 根式在零点左右的两支
fig = figure;
ax = axes(fig);
hold(ax,'on')
f = @(x) 3+x.*sqrt(1+4./x.^2);
r = linspace(0.001,1,500);
plot(ax,-r,f(-r),Color='#1463A0',LineWidth=3.5)
plot(ax,r,f(r),Color='#1463A0',LineWidth=3.5)
h = [0.1 0.01 0.001];
plot(ax,[0 0],[1 5],'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
hold(ax,'off')
style902(ax,'根式在零点左右的两支','x','y', ...
    [-1.1 1.1], [-0.45 6.6], -1:0.25:1, 0:6)
ax.YTickLabel = {};
text(ax,-1.17*ones(1,6),1:6,compose('%d',1:6), ...
    HorizontalAlignment='right',FontSize=20,Color=ax.YColor)
fprintf('%g  %.6f  %.6f\n',[h;f(-h);f(h)])

%% 【17】 分别计算零点两侧的指数商
fig = figure;
ax = axes(fig);
hold(ax,'on')
f = @(x) (4*exp(1./x)+1)./(exp(1./x)+1);
g = @(x) (4+exp(-1./x))./(1+exp(-1./x));
r = linspace(0.001,1,500);
plot(ax,-r,f(-r),Color='#1463A0',LineWidth=3.5)
plot(ax,r,g(r),Color='#1463A0',LineWidth=3.5)
h = [0.1 0.001];
plot(ax,[0 0],[1 4],'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
hold(ax,'off')
style902(ax,'分别计算零点两侧的指数商','x','y', ...
    [-1.1 1.1], [-0.45 6.6], -1:0.25:1, 0:6)
ax.YTickLabel = {};
text(ax,-1.17*ones(1,6),1:6,compose('%d',1:6), ...
    HorizontalAlignment='right',FontSize=20,Color=ax.YColor)
fprintf('%g  %.6f  %.6f\n',[h;f(-h);g(h)])
fprintf('%g  %g\n',f(h(2)),g(h(2)))

%% 【18】 给一个横坐标安排三种高度
fig = figure;
ax = axes(fig);
hold(ax,'on')
left = @(x) 3-x;
right = @(x) 6-x/2;
u = [0.2 2];
v = [2 5.8];
plot(ax,u,left(u),Color='#1463A0',LineWidth=3.5)
plot(ax,v,right(v),Color='#1463A0',LineWidth=3.5)
mid = 3;
plot(ax,[2 2],[left(2) right(2)],'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,2,mid,'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'给一个横坐标安排三种高度','x','y', ...
    [-0.3 6.4], [-0.45 6.6], 0:6, 0:6)
fprintf('%.2f  %.2f  %.2f\n',left(1.9),mid,right(2.1))

%% 【19】 用一条斜线满足三个方向的要求
fig = figure;
ax = axes(fig);
hold(ax,'on')
f = @(x) 5-x;
u = [0.2 4];
plot(ax,u,f(u),Color='#1463A0',LineWidth=3.5)
plot(ax,[4 5.8],[3 3],Color='#1463A0',LineWidth=3.5)
a = [1 4];
L = f(a);
R = [f(1) 3];
value = [5 2];
plot(ax,[1 4 4],[4 1 3],'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,a,value,'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'用一条斜线满足三个方向的要求','x','y', ...
    [-0.3 6.4], [-0.45 6.6], 0:6, 0:6)
fprintf('%g  %g  %g  %g\n',[a;L;R;value])

%% 【20】 从右极限确定斜线的起点
fig = figure;
ax = axes(fig);
hold(ax,'on')
a = [1 3];
value = [4 1];
g = @(x) 6-x;
v = [1 5.5];
plot(ax,[0.2 1],[2 2],Color='#1463A0',LineWidth=3.5)
plot(ax,v,g(v),Color='#1463A0',LineWidth=3.5)
plot(ax,[1 1 3],[2 5 3],'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,a,value,'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'从右极限确定斜线的起点','x','y', ...
    [-0.3 6.4], [-0.45 6.6], 0:6, 0:6)
fprintf('%g  %g\n',g(a),value)

%% 【21】 按规定分配两条边界
fig = figure;
ax = axes(fig);
hold(ax,'on')
a = [1 4];
b = a+1;
plot(ax,[0.2 1],[4 4],Color='#1463A0',LineWidth=3.5)
plot(ax,a,b,Color='#1463A0',LineWidth=3.5)
plot(ax,[4 5.8],[3 3],Color='#1463A0',LineWidth=3.5)
L = [4 b(2)];
R = [b(1) 3];
value = [b(1) 1];
plot(ax,[1 4 4],[4 5 3],'o',Color='#1463A0', ...
    MarkerFaceColor='w',MarkerSize=15,LineWidth=3)
plot(ax,a,value,'o',Color='#AE4400', ...
    MarkerFaceColor='#AE4400',MarkerSize=14,LineWidth=2)
hold(ax,'off')
style902(ax,'按规定分配两条边界','x','y', ...
    [-0.3 6.4], [-0.45 6.6], 0:6, 0:6)
fprintf('%g  %g  %g  %g\n',[a;L;R;value])

%% 【22】 对数差商在横坐标 2 处的空点
fig = figure;
ax = axes(fig);
f = @(x) (log(x)-log(2))./(x-2);
u = linspace(1,1.999,400);
v = linspace(2.001,4,800);
p = plot(ax,u,f(u),Color='#1463A0',LineWidth=3.5);
hold(ax,'on')
q = plot(ax,v,f(v),Color='#1463A0',LineWidth=3.5);
r = plot(ax,2,0.5,'o',MarkerSize=16,LineWidth=3, ...
    Color='#BB5500',MarkerFaceColor='w');
hold(ax,'off')
style902(ax,'空心圆标出数表估计的高度','x','y', ...
    [-0.4 4.6],[-0.1 0.8],0:0.5:4,0:0.1:0.7)
x = [p.XData(end) q.XData(1)];
fprintf('%.3f %.3f\n',x)
fprintf('%.7f %.7f\n',f(x))

%% 【23】 把两条渐近线之间的一段单独画出
fig = figure;
ax = axes(fig);
f = @(x) (x.^2+1)./(x.^2-4);
u = linspace(-5,-2.01,401);
v = linspace(-1.99,1.99,501);
w = -fliplr(u);
p = plot(ax,u,f(u),v,f(v),w,f(w),LineWidth=3.5);
set(p,'Color','#1463A0')
xline(ax,[-2 2],'--',Color='#BB5500',LineWidth=2)
style902(ax,'两处断开，三段分别取点','x','y', ...
    [-5.4 5.4],[-8.5 8.5],-5:5,-8:2:8)
ax.XTickLabel = {};
delete(findobj(ax,'Tag','origin'))
xt = -5:5;
text(ax,xt,-9.1*ones(size(xt)),string(xt), ...
    FontSize=20,HorizontalAlignment='center',Color=ax.XColor)
z = [-2.01 -1.99 1.99 2.01];
fprintf('%.2f  %.3f\n',[z;f(z)])

%% 【24】 把立方分母的两支分开画
fig = figure;
ax = axes(fig);
f = @(x) 1./(x.^3-8);
u = linspace(-1,1.998,801);
v = linspace(2.002,5,801);
p = plot(ax,u,f(u),v,f(v),LineWidth=3.5);
set(p,'Color','#1463A0')
xline(ax,2,'--',Color='#BB5500',LineWidth=2)
style902(ax,'分母在 2 处变号','x','y', ...
    [-1.2 5.3],[-1.1 1.1],-1:5,-1:0.25:1)
ax.XTickLabel = {};
delete(findobj(ax,'Tag','origin'))
xt = -1:5;
text(ax,xt,-1.18*ones(size(xt)),string(xt), ...
    FontSize=20,HorizontalAlignment='center',Color=ax.XColor)
z = [1.9 2.1];
fprintf('%.1f  %.4f\n',[z;f(z)])

%% 【25】 在两个横轴范围内读余弦差与平方之商
fig = figure;
panels = [axes(fig) axes(fig)];
f = @(x) (cos(3*x)-cos(x))./x.^2;
for k = 1:2
    ax = panels(k);
    if k==1
        r = 1;
        label = '先看整体趋势';
    else
        r = 0.1;
        label = '再把横向范围缩至十分之一';
    end
    x = linspace(r/500,r,500);
    p = plot(ax,-x,f(-x),x,f(x),LineWidth=3.5);
    set(p,'Color','#1463A0')
    style902(ax,label,'x','y',1.15*[-r r],[-4.8 0.8],r*(-1:0.5:1),-4:0)
    hold(ax,'on')
    plot(ax,0,-4,'o',MarkerSize=11,LineWidth=2.5, ...
        MarkerFaceColor='w',Color='#1463A0')
    ax.YTickLabel = {};
    text(ax,-1.18*r*ones(1,4),-4:-1,string(-4:-1), ...
        FontSize=19,HorizontalAlignment='right',Color=ax.YColor)
    fprintf('%g  %.7f\n',r,f(x(1)))
    ax.Position = [0.06+0.49*(k-1) 0.10 0.37 0.72];
    ax.Title.Position = [0.5 1.15 0];
    ax.Title.FontSize = 24;
    ax.FontSize = 19;
end

%% 【26】 比较两侧的幂值和参照高度
fig = figure;
ax = axes(fig);
f = @(x) exp(log1p(2*x)./x);
u = linspace(-0.3,-0.0001,500);
v = linspace(0.0001,0.8,500);
p = plot(ax,u,f(u),v,f(v),LineWidth=3.5);
set(p,'Color','#1463A0')
hold(ax,'on')
plot(ax,[-0.36 0.86],exp(2)*[1 1],'--',Color='#BB5500',LineWidth=2)
style902(ax,'从两边靠近同一条水平虚线','x','y', ...
    [-0.36 0.86],[-2 23],[-0.3 -0.15 0 0.2 0.4 0.6 0.8],0:5:20)
plot(ax,0,exp(2),'o',MarkerSize=11,LineWidth=2.5, ...
    MarkerFaceColor='w',Color='#1463A0')
fprintf('%.6f  %.6f  %.6f\n',f(u(end)),exp(2),f(v(1)))

%% 【27】 用横向距离重画对数项
fig = figure;
panels = [axes(fig) axes(fig)];
f = @(x) exp(x)+log(abs(x-2));
for k = 1:2
    ax = panels(k);
    if k==1
        u = 0:0.01:1.99;
        v = 2.01:0.01:6;
        p = plot(ax,u,f(u),v,f(v),LineWidth=3);
        set(p,'Color','#1463A0')
        style902(ax,'等间距，左右各留出 0.01','x','y', ...
            [-0.7 6.5],[-60 450],0:6,0:100:400)
        fprintf('%.2f  %.5f\n',[u(end) v(1);f(u(end)) f(v(1))])
    else
        d = 1:0.05:10;
        h = 10.^(-d);
        p = plot(ax,d,f(2-h),'-',d,f(2+h),'--',LineWidth=3);
        colororder(ax,{'#1463A0','#BB5500'})
        style902(ax,'每向右走一格，距离缩至十分之一','d','y', ...
            [-1.5 11],[-18 8],0:10,-15:5:5)
        ax.XTickLabel = {};
        text(ax,1:10,-19*ones(1,10),string(1:10), ...
            FontSize=18,HorizontalAlignment='center',Color=ax.XColor)
        fprintf('%g  %.5f  %.5f\n',[d([1 end]);f(2-h([1 end]));f(2+h([1 end]))])
    end
    ax.Position = [0.06+0.49*(k-1) 0.10 0.37 0.72];
    ax.Title.Position = [0.5 1.15 0];
    ax.Title.FontSize = 24;
    ax.FontSize = 19;
end

%% 【28】 对照正常取点和极小取点
fig = figure;
panels = [axes(fig) axes(fig)];
f = @(x) (tan(2*x)-2*x)./x.^3;
for k = 1:2
    ax = panels(k);
    if k==1
        r = 0.5;
        label = '横坐标 u，原输入 x = 0.5u';
    else
        r = 1e-7;
        label = '横坐标 u，原输入 x = 10⁻⁷u';
    end
    t = [-1:0.002:-0.002 0.002:0.002:1];
    x = t*r;
    y = f(x);
    plot(ax,t,y,'.',MarkerSize=9,Color='#1463A0')
    hold(ax,'on')
    ring = [f(0.001) 0];
    plot(ax,0,ring(k),'o',MarkerSize=13,LineWidth=2.5, ...
        Color='#B54508',MarkerFaceColor='w')
    style902(ax,label,'u','y',[-1.2 1.2],[-1 6],-1:0.5:1,0:5)
    ax.YTickLabel = {};
    text(ax,-1.24*ones(1,5),1:5,string(1:5), ...
        FontSize=19,HorizontalAlignment='right',Color=ax.YColor)
    fprintf('%g  %.5f  %.5f  %d\n',r,min(y),max(y),nnz(y==0))
    ax.Position = [0.06+0.49*(k-1) 0.10 0.37 0.72];
    ax.Title.Position = [0.5 1.15 0];
    ax.Title.FontSize = 24;
    ax.FontSize = 19;
end

%% 【29】 按正切的相邻分支断开曲线
fig = figure;
ax = axes(fig);
x = linspace(-pi,pi,6002);
x = x(2:end-1);
u = pi*sin(x);
y = tan(u);
branch = floor(u/pi+0.5);
cut = find(diff(branch)~=0);
y([cut cut+1]) = NaN;
plot(ax,x,y,LineWidth=3,Color='#1463A0')
style902(ax,'在正切分支改变处断开','x','y', ...
    [-3.4 3.4],[-8.6 8.6],-3:3,-8:2:8)
ax.XTickLabel = {};
delete(findobj(ax,'Tag','origin'))
xt = -3:3;
text(ax,xt,-9.18*ones(size(xt)),string(xt), ...
    FontSize=20,HorizontalAlignment='center',Color=ax.XColor)
fprintf('%.4f  %.4f\n',[x(cut);x(cut+1)])
