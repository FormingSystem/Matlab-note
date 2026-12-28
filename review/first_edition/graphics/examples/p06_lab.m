% 第 6 章　用一个横坐标向量和两列函数值画图，再用线对象读回。
% SPDX-License-Identifier: Apache-2.0
x = (0:2)';
Y = [x x.^2];
F = figure('Name','三行数据与两条曲线','Color','w');
ax = axes(F);
h = plot(ax,x,Y);
n = numel(h);
assert(n == 2)
second = [h(2).XData(:) h(2).YData(:)];
assert(isequal(second,[x Y(:,2)]))
fprintf('Y = %s, lines = %d\n',mat2str(Y),n)
fprintf('second (x,y) = %s\n',mat2str(second))

% 两个系列的前两点重合。大空心圆与小方块可同时看见。
blue = [0.02 0.33 0.52];
orange = [0.8 0.27 0.05];
set(h(1),'Color',blue,'LineWidth',3.2,'Marker','o','MarkerSize',20);
set(h(2),'Color',orange,'LineWidth',3.2,'LineStyle','--', ...
    'Marker','s','MarkerSize',9,'MarkerFaceColor',orange);
hold(ax,'on')
ink = [0.11 0.18 0.25];
set(ax,'XAxisLocation','origin','YAxisLocation','origin','Box','off', ...
    'XLim',[-0.25 2.55],'YLim',[-0.42 4.65],'XTick',1:2,'YTick',1:4, ...
    'FontSize',21,'LineWidth',1.3,'XColor',ink,'YColor',ink,'GridAlpha',0.13)
grid(ax,'on')
% 箭头与文字独立绘制，图例只选两个数据系列。
plot(ax,ax.XLim(2),0,'>','Color',ink,'MarkerFaceColor',ink,'MarkerSize',13,'Clipping','off')
plot(ax,0,ax.YLim(2),'^','Color',ink,'MarkerFaceColor',ink,'MarkerSize',13,'Clipping','off')
text(ax,-0.055,-0.18,'0','FontSize',21,'HorizontalAlignment','right')
text(ax,2.62,0,'x','FontSize',24,'FontAngle','italic')
text(ax,0.05,4.65,'y','FontSize',24,'FontAngle','italic')
text(ax,2.07,2,'(2, 2)','Color',blue,'FontSize',21)
text(ax,2.07,4,'(2, 4)','Color',orange,'FontSize',21)
text(ax,0.95,1.25,'(1, 1)','Color',ink,'FontSize',20,'HorizontalAlignment','right')
key = legend(ax,h,{'第 1 列   y = x','第 2 列   y = x^2'}, ...
    'FontSize',21,'Box','off','Units','normalized');
key.Position = [0.23 0.65 0.22 0.14];
ax.Position = [0.065 0.08 0.855 0.785];
title(ax,'三个横坐标，每列给出一组纵坐标','FontSize',24, ...
    'Units','normalized','Position',[0.5 1.06 0])
hold(ax,'off')

% 单独作图再叠加。用两条线的实际坐标验证两种写法。
testPlot = figure('Visible','off');
testAx = axes(testPlot);
a = plot(testAx,x,Y(:,1));
hold(testAx,'on')
b = plot(testAx,x,Y(:,2));
hold(testAx,'off')
same = isequal(a.XData,h(1).XData,b.XData,h(2).XData) && ...
    isequal(a.YData,h(1).YData) && isequal(b.YData,h(2).YData);
assert(same)
fprintf('hold matches = %d\n',same)
plot(testAx,x,Y(:,2))
assert(~isgraphics(a) && ~isgraphics(b))
fprintf('old lines after replacement = %d\n',isgraphics(a)+isgraphics(b))

% 第 6.4 节的反例。只在两个端点都是有效值时才有连接。
t = [0 1 3 4];
v = [2 NaN 5 1];
p = plot(testAx,t,v,'-o');
finite = isfinite(p.YData);
joins = finite(1:end-1) & finite(2:end);
assert(isequal(joins,logical([0 0 1])))
fprintf('finite = %s, joins = %s\n',mat2str(double(finite)),mat2str(double(joins)))
close(testPlot)

% 非中点查询、平均变化率与等高线的网格内插。
times = [0 5];
amps = [0 3];
rate = diff(amps)./diff(times);
estimates = interp1(times,amps,[1 2.5 2 3],'linear');
assert(abs(rate-0.6)<1e-12 && all(abs(estimates-[0.6 1.5 1.2 1.8])<1e-12))
fprintf('rate = %g mA/s, estimates (mA) = %s\n',rate,mat2str(estimates,6))
edges = contourc([1 2 4],[0 2 3],[0 0 0;4 2 1;9 4.5 2.25],[2 2]);
assert(edges(2,1)==size(edges,2)-1 && any(all(abs(edges(:,2:end)-[1;1])<1e-12,1)))
fprintf('contour = %s\n',mat2str(edges,6))
