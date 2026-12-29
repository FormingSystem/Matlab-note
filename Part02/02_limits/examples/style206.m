function style206(ax,titleText,xName,yName,xBox,yBox,xTicks,yTicks)
% 刻线留在轴上，读数沿网格排到图区外，避免文字遮住间断点或制造假缺口。
% SPDX-License-Identifier: Apache-2.0
    style902(ax,titleText,xName,yName,xBox,yBox,xTicks,yTicks)
    ax.Position = [1.45 0.86 13.1 6.78]./[16 9 16 9];
    ax.Title.Position = [0.5 1.10 0];
    ax.GridAlpha = 0.18;
    dx = diff(xBox)/13.1;
    dy = diff(yBox)/6.78;
    ax.YLabel.Position = [0.25*dx yBox(2)+0.15*dy 0];
    opts = {'FontSize',19,'Color',ax.XColor,'HandleVisibility','off','Clipping','off'};
    xticklabels(ax,{})
    yticklabels(ax,{})
    for x = reshape(xTicks(xTicks~=0),1,[])
        text(ax,x,yBox(1)-0.13*dy,replace(sprintf('%g',x),'-','−'), ...
            'HorizontalAlignment','center','VerticalAlignment','top', ...
            'Tag','readX',opts{:})
    end
    for y = reshape(yTicks(yTicks~=0),1,[])
        text(ax,xBox(1)-0.14*dx,y,replace(sprintf('%g',y),'-','−'), ...
            'HorizontalAlignment','right','VerticalAlignment','middle', ...
            'Tag','readY',opts{:})
    end
    zero = findall(ax,'Tag','origin');
    set(zero,'Position',[0 yBox(1)-0.13*dy 0],'HorizontalAlignment','center','FontSize',19)
end
