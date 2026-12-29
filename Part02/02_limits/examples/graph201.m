%% 【01】 从固定点引两条割线和一条切线
fig = figure;
ax = axes(fig);
f = @(x) x.^2+1;
a = 2;
q = [1 3];
m = (f(q)-f(a))./(q-a);
x = 0:0.01:3.5;
u = [1.1 3.2];
p = plot(ax,x,f(x),'-',[0.6 3],f(a)+m(1)*([0.6 3]-a),'--', ...
    u,f(a)+m(2)*(u-a),'-.',u,f(a)+4*(u-a),'-',LineWidth=3.5);
colororder(ax,{'#1463A0','#BB5500','#7139A1','#007965'})
hold(ax,'on')
plot(ax,q,f(q),'ko',MarkerFaceColor='k',MarkerSize=11)
plot(ax,a,f(a),'kd',MarkerFaceColor='k',MarkerSize=14)
hold(ax,'off')
style902(ax,'两条割线都经过 P，斜率分居 4 的两侧','x','y', ...
    [-0.3 3.9],[-1.2 14],0:0.5:3.5,[0 1 2 4 5 6 8 10 12])
text(ax,[0.58 2.07 2.53],[2.36 4.3 10.65],{'Q₁ (1, 2)','P (2, 5)','Q₂ (3, 10)'},FontSize=20)
legend(ax,p,{'抛物线','左割线，斜率 3','右割线，斜率 5','切线，斜率 4'}, ...
    Position=[0.2 0.53 0.22 0.26],FontSize=20)
fprintf('%g  %g\n%g  %g  %g\n',a,f(a),m,4)

%% 【02】 六秒的平均变化率和第三秒末的局部斜率
fig = figure;
ax = axes(fig);
U = @(t) 6*exp(-t/3);
t = 0:0.01:6;
ends = [0 6];
rate = diff(U(ends))/diff(ends);
h = [-0.001 0.001];
m = mean((U(3+h)-U(3))./h);
u = [1 5];
p = plot(ax,t,U(t),'-',ends,U(ends),'--',u,U(3)+m*(u-3),'-.',LineWidth=3.5);
colororder(ax,{'#1463A0','#BB5500','#007965'})
hold(ax,'on')
plot(ax,ends,U(ends),'ko',MarkerFaceColor='k',MarkerSize=11)
plot(ax,3,U(3),'kd',MarkerFaceColor='k',MarkerSize=14)
hold(ax,'off')
style902(ax,'通过首尾两点的割线并不经过第 3 秒处的 P','t (s)','U (V)', ...
    [-0.5 6.7],[-0.7 7],0:6,0:6)
text(ax,2.9,1.61,'P',FontSize=23)
legend(ax,p,{'放电曲线','六秒割线','过 P 的估计线'},Location='northeast',FontSize=21)
fprintf('%.6f  %.6f  %.6f\n',U(3),rate,m)

%% 【03】 在电荷估计线上读横向与纵向的变化
fig = figure;
ax = axes(fig);
t = 0:4;
q = [12 8.4 6 4.4 3.2];
m = mean(diff(q(2:4))./diff(t(2:4)));
u = [1 3];
v = q(3)+m*(u-t(3));
p = plot(ax,[0.6 3.5],q(3)+m*([0.6 3.5]-2),'-', ...
    [1 1 3],[v(1) v(2) v(2)],'--',u,v,'s',t,q,'o',LineWidth=3);
colororder(ax,{'#BB5500','#007965','#BB5500','#1463A0'})
p(3).MarkerFaceColor = 'w';
p(3).MarkerSize = 10;
p(4).MarkerFaceColor = p(4).Color;
p(4).MarkerSize = 10;
style902(ax,'以 2 ms 的剩余电荷为基点估计斜率','t (ms)','Q (μC)', ...
    [-0.38 4.45],[-1.4 14],0:4,0:2:12)
text(ax,[0.94 1.94 2.94],[7.5 5.61 3.5],{'(1, 8)','P (2, 6)','(3, 4)'}, ...
    FontSize=20,HorizontalAlignment='right')
legend(ax,p([4 1 2 3]),{'模拟读数','估计线','读图辅助线','线上取点'},Location='northeast',FontSize=21)
fprintf('%g  %g\n',[u;v])
fprintf('%.1f\n',m)

%% 【04】 从下落距离读平均速度和瞬时速度
fig = figure;
ax = axes(fig);
s = @(t) 4.9*t.^2;
t = 0:0.01:3;
u = [2 3];
v = diff(s(u))/diff(u);
z = [1.2 3];
p = plot(ax,t,s(t),'-',z,s(2)+v*(z-2),'--', ...
    z,s(2)+19.6*(z-2),'-.',LineWidth=3.5);
colororder(ax,{'#1463A0','#BB5500','#007965'})
hold(ax,'on')
plot(ax,u,s(u),'ko',MarkerFaceColor='k',MarkerSize=12)
hold(ax,'off')
style902(ax,'下落方向为正，2 s 后一秒内的平均速度较大','t (s)','s (m)', ...
    [-0.25 3.35],[-5 49],0:0.5:3,0:10:40)
text(ax,[1.48 2.38],[20.8 44.1],{'P (2, 19.6)','Q (3, 44.1)'},FontSize=20)
legend(ax,p,{'下落距离','割线，24.5 m/s','切线，19.6 m/s'}, ...
    Position=[0.2 0.56 0.24 0.21],FontSize=21)
fprintf('%.1f  %.1f\n',[s(u) v 19.6])

%% 【05】 从剩余水量表画出局部估计线
fig = figure;
ax = axes(fig);
t = 0:2:10;
V = [90 64 42 26 14 6];
m = (V(4)-V(2))/(t(4)-t(2));
u = [2 6];
v = V(3)+m*(u-t(3));
p = plot(ax,[1 7],V(3)+m*([1 7]-4),'-',t,V,'o',u,v,'s',LineWidth=3);
colororder(ax,{'#BB5500','#1463A0','#BB5500'})
p(2).MarkerFaceColor = p(2).Color;
p(2).MarkerSize = 10;
p(3).MarkerFaceColor = 'w';
p(3).MarkerSize = 10;
style902(ax,'在 4 min 处估计剩余水量的变化率','t (min)','V (L)', ...
    [-0.8 11],[-10 105],0:2:10,0:20:100)
text(ax,[0.67 4.2 4.72],[56 48 17],{'(2, 61)','P (4, 42)','(6, 23)'},FontSize=20)
legend(ax,p([2 1 3]),{'模拟读数','估计线','线上取点'},Location='northeast',FontSize=21)
fprintf('%g  %g\n',[u;v])
fprintf('%.1f\n',m)

%% 【06】 一条余弦曲线在零点附近的方向
fig = figure;
ax = axes(fig);
f = @(x) cos(pi*x/2);
q = [0.5 1.75];
m = (f(q)-f(1))./(q-1);
h = [-1e-5 1e-5];
b = mean((f(1+h)-f(1))./h);
x = 0:0.005:2;
u = [0.1 1.9];
p = plot(ax,x,f(x),'-',u,f(1)+m(1)*(u-1),'--',u,f(1)+m(2)*(u-1),'-.', ...
    u,f(1)+b*(u-1),'-',LineWidth=3);
colororder(ax,{'#1463A0','#BB5500','#7139A1','#007965'})
hold(ax,'on')
plot(ax,q,f(q),'ko',MarkerFaceColor='k',MarkerSize=11)
plot(ax,1,f(1),'kd',MarkerFaceColor='k',MarkerSize=14)
hold(ax,'off')
style902(ax,'在 x = 1 处比较两条割线与切线的方向','x','y', ...
    [-0.18 2.2],[-1.62 1.62],[0 0.5 1 1.5 1.75 2],-1:0.5:1)
legend(ax,p,{'余弦曲线','左割线','右割线','估计切线'},Location='northeast',FontSize=20)
fprintf('%.6f  %.6f  %.6f\n',m,b)

%% 【07】 用相邻记录估计小车在第三秒末的速度
fig = figure;
ax = axes(fig);
t = 0:6;
s = [0 1 4 9 15 22 32];
m = (s(5)-s(3))/(t(5)-t(3));
u = [1 5];
v = s(4)+m*(u-t(4));
p = plot(ax,u,v,'-',t,s,'o',u,v,'s',LineWidth=3);
colororder(ax,{'#BB5500','#1463A0','#BB5500'})
p(2).MarkerFaceColor = p(2).Color;
p(2).MarkerSize = 10;
p(3).MarkerFaceColor = 'w';
p(3).MarkerSize = 10;
style902(ax,'过 3 s 的位置记录画估计线','t (s)','s (m)', ...
    [-0.5 6.7],[-7 35],0:6,0:5:30)
ax.XTickLabel{2} = '';
text(ax,0.91,-2,'1',HorizontalAlignment='right',Color=ax.XColor,FontSize=20)
text(ax,[1.18 2.25 5.16],[-3.5 10 18.6],{'(1, −2)','P (3, 9)','(5, 20)'},FontSize=20)
legend(ax,p([2 1 3]),{'模拟位置','估计线','线上取点'},Position=[0.21 0.56 0.2 0.2],FontSize=21)
fprintf('%g  %g\n',[u;v])
fprintf('%.1f\n',m)

%% 【08】 改变观察范围和动点间隔
fig = figure;
f = @(x) sin(8*pi*(x-1));
wide = [-0.5 -0.25 -0.125 0.125 0.25 0.5];
near = [-0.01 -0.005 0.005 0.01];
panels = [axes(fig) axes(fig)];
for k = 1:2
    ax = panels(k);
    if k==1
        q = wide;
        label = '粗取点都落在零点附近';
        ticks = [q(1:3) 0 q(4:6)];
        yMax = 1.25;
    else
        q = near;
        label = '在基点附近缩小间隔';
        ticks = -0.01:0.005:0.01;
        yMax = 0.375;
    end
    h = linspace(q(1),q(end),1001);
    p = plot(ax,h,f(1+h),'-',q,f(1+q),'o',LineWidth=3);
    colororder(ax,{'#1463A0','#BB5500'})
    p(2).MarkerFaceColor = p(2).Color;
    p(2).MarkerSize = 12;
    style902(ax,label,'h','f(1+h)',1.2*q([1 end]),[-yMax yMax],ticks,linspace(-0.8*yMax,0.8*yMax,5))
    ax.Position = [0.055+0.49*(k-1) 0.1 0.39 0.73];
    ax.Title.Position = [0.5 1.14 0];
    ax.Title.FontSize = 24;
    ax.FontSize = 19;
    if k==1
        % 粗取点处曲线穿过横轴，把两轴刻度文字排到图框外侧。
        ax.XTickLabel = {};
        ax.YTickLabel = {};
        yText = [-1.30 -1.30 -1.45 -1.30 -1.45 -1.30 -1.30];
        text(ax,ticks,yText,{'−0.5','−0.25','−0.125','0','0.125','0.25','0.5'}, ...
            FontSize=19,HorizontalAlignment='center',Color=ax.XColor)
        text(ax,-0.61*ones(1,4),[-1 -0.5 0.5 1],{'−1','−0.5','0.5','1'}, ...
            FontSize=19,HorizontalAlignment='right',Color=ax.YColor)
        delete(findobj(ax,'Tag','origin'))
    end
    m = (f(1+q)-f(1))./q;
    fprintf('%.6g  %.8g\n',max(abs(f(1+q))),max(abs(m)))
end
