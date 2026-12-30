%% 【01】 理论最短距离下的三次曲线
h = 11; v = 480; k = 1385;
L = v*sqrt(6*h/k);
x = linspace(L,0,601);
r = x/L;
y = h*r.^2.*(3-2*r);
j = [1 301 601];
ax = axes(figure);
plot(ax,x,y,'LineWidth',4)
hold(ax,'on')
plot(ax,x(j),y(j),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'取理论下界，沿曲线从右向左下降','x (km)','y (km)', ...
    [-6 113],[-1 13],0:10:110,[0:2:10 11])
quiver(ax,36,8.6,-23,0,0,'Color','#176854','LineWidth',3)
text(ax,13,9.4,'剩余距离减小','Color','#176854','FontSize',21)
text(ax,L,11.8,'开始下降','HorizontalAlignment','right','FontSize',21)
text(ax,L/2+3,5.1,'中点高度 5.5 km','FontSize',21)
text(ax,2,1.4,'着陆点','FontSize',21)
fprintf('x (km)     y (km)\n')
fprintf('%8.4f   %6.3f\n',[x(j);y(j)])

%% 【02】 竖直速度和竖直加速度
h = 11; v = 480; k = 1385;
L = v*sqrt(6*h/k);
t = linspace(0,60*L/v,601);
r = 1-v*(t/60)/L;
w = -6*h*v/L*r.*(1-r);
a = 6*h*v^2/L^2*(1-2*r);
j = [1 301 601];
fig = figure;
ax = axes(fig);
plot(ax,t,w,'LineWidth',4)
hold(ax,'on')
plot(ax,t(j),w(j),'ko','MarkerFaceColor','k','MarkerSize',9)
xline(ax,t(301),':','Color','#176854','LineWidth',2)
style301(ax,'向上为正，竖直速度在中点达到最小值','t (min)','w (km/h)', ...
    [-1 14.6],[-95 18],0:2:14,-80:20:0)
ax.Position = [0.1 0.59 0.79 0.31];
ax = axes(fig);
plot(ax,t,a,'Color','#AD481B','LineWidth',4)
hold(ax,'on')
plot(ax,t(j),a(j),'ko','MarkerFaceColor','k','MarkerSize',9)
xline(ax,t(301),':','Color','#176854','LineWidth',2)
style301(ax,'两端取下降段内的单侧加速度','t (min)','a (km/h²)', ...
    [-1 14.6],[-1770 1770],0:2:14,[-1385 -700 0 700 1385])
ax.Position = [0.1 0.10 0.79 0.31];
fprintf('t (min)   w (km/h)    a (km/h^2)\n')
fprintf('%7.3f  %9.3f  %10.2f\n',[t(j);w(j);a(j)])

%% 【03】 两组峰值与共同上限
h = [4;8]; v = [360;300]; k = 1200;
L = 50:5:80;
peak = 6*h.*v.^2./L.^2;
j = find(all(peak<=k,1),1);
ink = [22 48 74]/255;
fig = figure('WindowStyle','normal','Color','w','Position',[40 40 1280 720], ...
    'PaperUnits','inches','PaperPosition',[0 0 16 9]);
ax = axes(fig,'Position',[0.11 0.11 0.78 0.71]);
plot(ax,L,peak(1,:),'o','MarkerSize',13,'LineWidth',3)
hold(ax,'on')
plot(ax,L,peak(2,:),'s','MarkerSize',13,'LineWidth',3)
plot(ax,[48 83],[k k],'k--','LineWidth',2)
plot(ax,[L(j) L(j)],[0 k],':','Color','#176854','LineWidth',3)
text(ax,L(j)+0.7,k+120,'两组首次同时合格','Color','#176854','FontSize',20)
set(ax,'FontName','Microsoft YaHei','FontSize',20,'Box','off','LineWidth',1.5, ...
    'XLim',[48 83],'XTick',L,'YLim',[0 2100],'YTick',0:300:1800, ...
    'XColor',ink,'YColor',ink,'GridAlpha',0.18)
grid(ax,'on')
title(ax,'七个距离档的竖直加速度绝对值峰值','Color',ink,'FontSize',28, ...
    'Units','normalized','Position',[0.5 1.10 0])
patch(ax,[82.6 82.6 83.4],[-32 32 0],ink,'EdgeColor','none','Clipping','off')
patch(ax,[47.75 48.25 48],[2060 2060 2150],ink,'EdgeColor','none','Clipping','off')
xlabel(ax,'L (km)','Position',[83.7 0 0],'HorizontalAlignment','left', ...
    'VerticalAlignment','middle','FontWeight','bold')
ylabel(ax,'峰值 (km/h²)','Position',[48.7 2120 0],'Rotation',0, ...
    'HorizontalAlignment','left','FontWeight','bold')
legend(ax,{'第 1 组','第 2 组','共同上限'},'Location','northeast', ...
    'Orientation','horizontal','FontSize',20)
fprintf('L = %g km    peaks = %.0f, %.0f km/h^2\n',L(j),peak(:,j))
