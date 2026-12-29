%% 【01】 同一直线也能再遇到曲线
fig = figure;
ax = axes(fig);
x = (-218:183)/100;
p = plot(ax,x,x.^3+2*x,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,5*x-2,'--',LineWidth=3.2);
plot(ax,1,3,'ko',MarkerSize=10,MarkerFaceColor='k')
b = plot(ax,-2,-12,'kd',MarkerSize=11,MarkerFaceColor='k');
style206(ax,'切线还在哪里与曲线相交','x','y', ...
    [-2.5 2.1],[-16 11],-2:0.5:1.5,-14:2:8)
legend(ax,[p q],{'三次曲线','切线'},Location='northwest',FontSize=19)
idx = [19 219 319];
fprintf('%g %g %g\n',[p.XData(idx);p.YData(idx);q.YData(idx)])

%% 【02】 小三角形的顶点在哪里
fig = figure;
ax = axes(fig);
x = (0:116)/100;
p = plot(ax,x,x.^3+2*x,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,5*x-2,'--',LineWidth=3);
u = 0.75;
v = u^3+2*u;
w = 5*u-2;
plot(ax,[0.4 1 1],[0 0 3],Color='#124B58',LineWidth=3)
plot(ax,[1 u 1 1],[3 v v 3],Color='#87398E',LineWidth=2.5)
plot(ax,[u u],[w v],'k:',LineWidth=2)
X = [1 1 0.4 u 1 u];
Y = [3 0 0 v v w];
plot(ax,X,Y,'ko',MarkerFaceColor='k',MarkerSize=8)
style206(ax,'曲线上的 N 和切线上的 S','x','y', ...
    [-0.13 1.45],[-0.8 4.15],[0.4 0.75 1 1.25],0.5:0.5:3.5)
names = {'M','P','T','N','R','S'};
dx = [0.025 0.025 0.012 -0.052 0.025 0.015];
dy = [0 -0.16 -0.29 0.15 0 -0.20];
text(ax,X+dx,Y+dy,names,FontSize=18,FontWeight='bold')
text(ax,1.05,1.35,'m = 3',FontSize=18)
text(ax,0.64,-0.34,'t = 0.6',FontSize=18)
legend(ax,[p q],{'曲线','切线'},Location='north',FontSize=18)
fprintf('%.2f %.6f\n',[X;Y])

%% 【03】 把允许的误差画成水平线
fig = figure;
ax = axes(fig);
u = (-450:450)/10;
h = u/1000;
E = 1000*h.^2.*(3+h);
p = plot(ax,u,E,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,[-45 45],[4.8 4.8],'--',LineWidth=3);
idx = [51 851];
r = plot(ax,u(idx),E(idx),'ko',MarkerFaceColor='k',MarkerSize=6);
style206(ax,'相反方向的位移，误差相同吗','u / μm','E / mV', ...
    [-50 50],[-1 7.5],-40:10:40,[1 2 3 4 4.8 6 7])
legend(ax,[p q],{'模型减切线','允许上限'},Location='northwest',FontSize=18)
text(ax,-35,4.29,sprintf('%.3f',E(idx(1))),FontSize=19)
text(ax,35,5.34,sprintf('%.3f',E(idx(2))), ...
    HorizontalAlignment='right',FontSize=19)
fprintf('%g %.3f\n',[r.XData;r.YData])
