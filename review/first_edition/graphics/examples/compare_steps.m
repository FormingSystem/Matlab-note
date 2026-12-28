% 同一函数在两种步长下的折线。在 x = 0.5 比较折线与函数值。
% SPDX-License-Identifier: Apache-2.0
coarse_x = -2:2;
fine_x = -2:0.1:2;
coarse_y = coarse_x.^2;
fine_y = fine_x.^2;
mid_x = 0.5;
line_y = interp1(coarse_x,coarse_y,mid_x);
true_y = mid_x^2;

F = figure('Name','取点间距与折线','Color','w', ...
    'Units','normalized','Position',[0.05 0.1 0.9 0.8]);
ax = axes(F);
% 先画青线，再画五个原始点，避免空心圆被青线穿过。
p2 = plot(ax,fine_x,fine_y,'Color',[0 0.40 0.46],'LineWidth',2.6);
hold(ax,'on')
p1 = plot(ax,coarse_x,coarse_y,'o-','Color',[0.78 0.27 0.09], ...
    'LineWidth',2.6,'MarkerSize',12,'MarkerFaceColor','w');

% 让两轴在 (0,0) 相交。正方向多留一段，给箭头和轴名腾出空间。
ink = [0.13 0.19 0.25];
set(ax,'XAxisLocation','origin','YAxisLocation','origin','Box','off', ...
    'XLim',[-2.3 2.3],'YLim',[-0.36 4.42],'XTick',-2:0.5:2,'YTick',1:4, ...
    'XColor',ink,'YColor',ink,'FontSize',19,'LineWidth',1.35, ...
    'TickLength',[0.006 0.006],'GridAlpha',0.12)
grid(ax,'on')
% XLim(2) 和 YLim(2) 是两个方向的上限。三角形标在轴端，允许尖端伸出绘图区。
xHead = plot(ax,ax.XLim(2),0,'>','Color',ink,'MarkerFaceColor',ink, ...
    'MarkerSize',13,'Clipping','off');
yHead = plot(ax,0,ax.YLim(2),'^','Color',ink,'MarkerFaceColor',ink, ...
    'MarkerSize',13,'Clipping','off');
xlabel(ax,'x','Position',[ax.XLim(2)+0.11 0 0],'Rotation',0, ...
    'FontAngle','italic','FontSize',24,'HorizontalAlignment','center','VerticalAlignment','middle')
ylabel(ax,'y','Position',[0.12 ax.YLim(2) 0],'Rotation',0, ...
    'FontAngle','italic','FontSize',24,'HorizontalAlignment','center','VerticalAlignment','middle')
% 将共享的零刻度写在原点左下方，避开空心圆。
text(ax,-0.06,-0.18,'0','Color',ink,'HorizontalAlignment','right','FontSize',19)

% 同一个横坐标处，黑色虚线只连接要比较的两个纵坐标。
gap = plot(ax,[mid_x mid_x],[line_y true_y],':k','LineWidth',2);
plot(ax,[mid_x 0.32],[line_y 1.18],'-','Color',p1.Color,'LineWidth',1.4)
plot(ax,[mid_x 0.93],[true_y 0.36],'-','Color',p2.Color,'LineWidth',1.4)
plot(ax,mid_x,line_y,'o','MarkerFaceColor',p1.Color,'Color',p1.Color,'MarkerSize',10)
plot(ax,mid_x,true_y,'o','MarkerFaceColor',p2.Color,'Color',p2.Color,'MarkerSize',10)
text(ax,0.14,1.37,sprintf('折线高度  %g',line_y),'Color',p1.Color,'FontSize',20,'BackgroundColor','w')
text(ax,0.97,0.36,sprintf('函数值  %g',true_y),'Color',p2.Color,'FontSize',20,'BackgroundColor','w')
hold(ax,'off')
% 给纵轴箭头和标题分别留出空间。
title(ax,'同一个平方函数，两种取点间距','FontSize',23, ...
    'Units','normalized','Position',[0.5 1.075 0])
legend(ax,[p1 p2],{'步长 1（5 个点）　','步长 0.1（41 个点）'}, ...
    'Location','southoutside','Orientation','horizontal','Box','off','FontSize',19)
ax.Position = [0.075 0.11 0.85 0.75];
