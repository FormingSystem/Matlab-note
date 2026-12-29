function style901(ax,titleText,xName,yName,xBox,yBox,xTicks,yTicks)
% 排版单轴函数图。两轴范围须包含原点，范围相同时让横纵单位等长。
% SPDX-License-Identifier: Apache-2.0
    fig = ancestor(ax,'figure');
    ink = [22 48 74]/255;
    set(fig,'WindowStyle','normal','Color','w','Units','pixels', ...
        'Position',[40 40 1280 720],'PaperUnits','inches', ...
        'PaperPosition',[0 0 16 9])

    % 按 16 英寸 × 9 英寸纸面排版，给轴端和标题留白。
    frame = [1 0.55 13.3 7.1];
    sameScale = isequal(xBox,yBox);
    if sameScale
        frame = [(16-frame(4))/2 frame(2) frame(4) frame(4)];
    end
    set(ax,'Units','normalized','Position',frame./[16 9 16 9], ...
        'Color','w','Box','off','XAxisLocation','origin','YAxisLocation','origin', ...
        'XColor',ink,'YColor',ink,'FontName','Microsoft YaHei','FontSize',20, ...
        'LineWidth',1.5,'TickLength',[0.007 0.007],'TickDir','out', ...
        'XLim',xBox,'YLim',yBox,'XTick',xTicks,'YTick',yTicks, ...
        'XGrid','on','YGrid','on','GridAlpha',0.065)
    if sameScale
        ax.DataAspectRatio = [1 1 1];
    end
    center = (8-frame(1))/frame(3);
    title(ax,titleText,'Units','normalized','Position',[center 1.10 0], ...
        'Color',ink,'FontSize',28,'FontWeight','bold','Interpreter','none', ...
        'VerticalAlignment','middle')

    % dx、dy 是纸面上每英寸对应的数据跨度。两个箭头用面片，避开图例。
    dx = diff(xBox)/frame(3);
    dy = diff(yBox)/frame(4);
    patch('Parent',ax,'XData',xBox(2)+[-0.12 -0.12 0.14]*dx, ...
        'YData',[-0.095 0.095 0]*dy,'FaceColor',ink,'EdgeColor','none', ...
        'Clipping','off','HandleVisibility','off','Tag','xArrow')
    patch('Parent',ax,'XData',[-0.095 0.095 0]*dx, ...
        'YData',yBox(2)+[-0.12 -0.12 0.14]*dy,'FaceColor',ink,'EdgeColor','none', ...
        'Clipping','off','HandleVisibility','off','Tag','yArrow')
    labelStyle = {'Rotation',0,'FontSize',23,'FontWeight','bold','Color',ink, ...
        'HorizontalAlignment','left','VerticalAlignment','middle','Interpreter','none'};
    xlabel(ax,xName,'Position',[xBox(2)+0.26*dx 0 0],labelStyle{:})
    ylabel(ax,yName,'Position',[0.18*dx yBox(2) 0],labelStyle{:})

    % 两轴共用一个零，移到左下方，给原点处的图线或标记留出位置。
    xticklabels(ax,tickText(xTicks))
    yticklabels(ax,tickText(yTicks))
    text(ax,-0.13*dx,-0.23*dy,'0','HorizontalAlignment','right', ...
        'VerticalAlignment','top','FontSize',20,'Color',ink,'Tag','origin')
end

function labels = tickText(ticks)
    labels = replace(compose("%g",ticks),'-','−');
    labels(ticks == 0) = "";
end
