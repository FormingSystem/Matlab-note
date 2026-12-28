function [delta,out] = single_spacing
% 复算电子计时器的五个时刻。用 [delta,out] = single_spacing 查看偏移和新图路径。
% SPDX-License-Identifier: Apache-2.0
tick = 2^24;
offset = [0 1 2 3 4];
delta = double(single(tick+offset))-tick;
step = double(eps(single(tick)));
assert(step == 2 && isequal(delta,[0 0 2 4 4]))
levels = unique(delta);
assert(isequal(levels,[0 2 4]))

% 两条数轴共用比例尺。横坐标表示相对 tick 的毫秒数，纵向只分隔两个阶段。
ink = [0.09 0.19 0.29];
blue = [0.00 0.41 0.45];
red = [0.75 0.23 0.06];
grey = [0.32 0.42 0.50];
F = figure('Visible','off','Color','w','Units','pixels','Position',[50 50 1280 720]);
finish = onCleanup(@() close(F));
ax = axes(F,'Position',[0 0 1 1],'XLim',[0 1920],'YLim',[0 1080],'Visible','off');
hold(ax,'on')
style = {'FontName','Microsoft YaHei','Interpreter','none','HorizontalAlignment','center'};
text(ax,960,992,'时间戳转成 single 时，哪些时刻会重合？',style{:}, ...
    'Color',ink,'FontWeight','bold','FontSize',32)
note = sprintf('以 %d ms 为基准，图中只标出相对基准的偏移量',tick);
text(ax,960,897,note,style{:},'Color',grey,'FontSize',23)

upper = 698;
lower = 349;
pos = @(ms) 388 + 310*ms;
for y = [upper lower]
    plot(ax,[290 1772],[y y],'-','LineWidth',2.4,'Color',ink)
    plot(ax,1772,y,'>','MarkerFaceColor',ink,'Color',ink,'MarkerSize',14)
    text(ax,1845,y,'ms',style{:},'Color',ink,'FontSize',23)
end
text(ax,155,upper,'转换前',style{:},'Color',ink,'FontSize',25,'FontWeight','bold')
text(ax,155,lower,'转换后',style{:},'Color',ink,'FontSize',25,'FontWeight','bold')

% 直虚线表示时刻不变，斜箭头从中点指向实际选中的格子。
for k = 1:numel(offset)
    x = pos(offset(k));
    xEnd = pos(delta(k));
    if x == xEnd
        color = blue;
        plot(ax,[x x],[lower upper],'--','LineWidth',2,'Color',color)
    else
        color = red;
        direction = sign(xEnd-x);
        annotation(F,'arrow',([x xEnd]+[13 -20]*direction)/1920, ...
            [upper-20 lower+22]/1080,'Color',red,'LineWidth',3, ...
            'HeadLength',16,'HeadWidth',16)
    end
    plot(ax,x,upper,'o','MarkerFaceColor',color,'Color',color,'MarkerSize',16)
    text(ax,x,upper+73,num2str(offset(k)),style{:},'Color',color, ...
        'FontSize',28,'FontWeight','bold')
end
for value = levels
    x = pos(value);
    plot(ax,x,lower,'o','MarkerFaceColor',blue,'Color',blue,'MarkerSize',16)
    text(ax,x,lower-68,num2str(value),style{:},'Color',blue,'FontSize',28,'FontWeight','bold')
    text(ax,x,lower-139,sprintf('格号 %d',value/step),style{:},'Color',grey,'FontSize',22)
end
text(ax,960,80,sprintf('相邻两格相距 %d ms。恰在中点时，选格号为偶数的那一格。',step), ...
    style{:},'Color',ink,'FontSize',24,'FontWeight','bold')

% 每次导出到新文件，不改写教材中的图。函数返回时仅关闭本次绘图窗口。
out = [tempname '.png'];
F.PaperUnits = 'inches';
F.PaperPosition = [0 0 16 9];
F.PaperSize = [16 9];
print(F,out,'-dpng','-r120')
info = imfinfo(out);
assert(isequal([info.Width info.Height],[1920 1080]))
end
