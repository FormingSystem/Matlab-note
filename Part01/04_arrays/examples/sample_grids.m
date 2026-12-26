function sample_grids
% 第 4 章　用同一条时间轴比较三种取点方式。时刻和间隔均以 ms 计。
% 仅需基础 MATLAB。运行后保留图窗，同时更新本章 assets 中的配图。
% SPDX-License-Identifier: Apache-2.0

t = 0:3:10;
u = linspace(0,10,4);
v = linspace(0,10,5);

% 按各时刻的理论值和相邻两点的间隔复核。第二排用分数标出循环小数。
assert(isequal(t,[0 3 6 9]) && all(diff(t) == 3))
assert(all(abs(u-[0 10/3 20/3 10]) < 1e-12) && all(abs(diff(u)-10/3) < 1e-12))
assert(isequal(v,[0 2.5 5 7.5 10]) && all(diff(v) == 2.5))
fprintf('t = %s ms    step = %g ms\n',mat2str(t),t(2)-t(1))
fprintf('u (rounded) = %s ms    step = 10/3 ms\n',mat2str(u,8))
fprintf('v = %s ms    step = %g ms\n',mat2str(v),v(2)-v(1))

% 横坐标直接使用时刻，纵向位置只用来分开三排标记。
F = figure('Name','步长、点数与取样时刻','Color','w', ...
    'Units','normalized','Position',[0.04 0.08 0.92 0.84]);
ax = axes(F,'Position',[0 0 1 1],'XLim',[-5.35 12.4],'YLim',[0 10],'Visible','off');
hold(ax,'on')
ink = [0.11 0.18 0.26];
blue = [0.02 0.34 0.68];
orange = [0.75 0.25 0.04];
green = [0.00 0.43 0.39];
guide = [0.50 0.57 0.65];
text(ax,mean(ax.XLim),9.32,'从 0 ms 到 10 ms，给定步长和给定点数有什么不同？', ...
    'HorizontalAlignment','center','FontSize',26,'Color',ink)

% 两条竖向虚线标出区间的端点。第一排只走到 9 ms。
for x = [0 10]
    plot(ax,[x x],[1.2 7.85],'--','Color',guide,'LineWidth',1.6)
end
times = {t,u,v};
code = {'t = 0:3:10','u = linspace(0,10,4)','v = linspace(0,10,5)'};
spacing = {'3','10/3','2.5'};
colors = [orange;blue;green];
heights = [7.62 5.28 2.94];
for k = 1:3
    x = times{k};
    y = heights(k);
    color = colors(k,:);
    text(ax,-4.96,y+0.31,code{k},'Color',color,'FontName','Consolas','FontSize',23)
    text(ax,-4.96,y-0.34,sprintf('%d 个点，间隔 %s ms',numel(x),spacing{k}), ...
        'Color',ink,'FontSize',20)
    plot(ax,x,y*ones(size(x)),'-o','Color',color,'MarkerFaceColor','w', ...
        'MarkerSize',15,'LineWidth',3.3)
    for j = 1:numel(x)
        label = sprintf('%g',x(j));
        if k == 2 && (j == 2 || j == 3)
            label = sprintf('%d/3',10*(j-1));
        end
        text(ax,x(j),y+0.54,label,'HorizontalAlignment','center', ...
            'BackgroundColor','w','Margin',1,'Color',color,'FontSize',22)
    end
end
text(ax,10.26,heights(1),'还差 1 ms','Color',orange,'FontSize',20)

% 三排共用下方的毫秒刻度。
plot(ax,[0 10.53],[1.2 1.2],'-','Color',ink,'LineWidth',1.6)
plot(ax,10.53,1.2,'>','Color',ink,'MarkerFaceColor',ink,'MarkerSize',13)
text(ax,10.76,1.2,'时间 (ms)','Color',ink,'FontSize',21)
for tick = 0:10
    plot(ax,[tick tick],[1.2 1.05],'-','Color',ink,'LineWidth',1.5)
    text(ax,tick,0.64,sprintf('%d',tick),'HorizontalAlignment','center','Color',ink,'FontSize',20)
end
hold(ax,'off')

out = fullfile(fileparts(mfilename('fullpath')),'..','assets','sample_grids.png');
set(F,'PaperUnits','inches','PaperSize',[16 9],'PaperPosition',[0 0 16 9])
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(info.Width == 1920 && info.Height == 1080)
end
