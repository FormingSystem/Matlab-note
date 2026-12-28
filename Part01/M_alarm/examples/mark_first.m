% 在同一时间轴上比较丙和甲。第 1 秒有无有效读数，决定首报圈是否出现。
% SPDX-License-Identifier: Apache-2.0
t = (0:2).';
X = [2.5 2.5;2.5 NaN;3 3];
names = ["丙　中间一点恰好达标","甲　中间一帧故障"];
F = figure('Color','w','Position',[30 40 1280 720]);
tiles = tiledlayout(F,1,2);
for k = 1:2
    x = X(:,k);
    first = firstLevel(x);
    ax = nexttile(tiles);
    plot(ax,t,x,'-o','LineWidth',3,'MarkerSize',10)
    hold(ax,'on')
    yline(ax,2.5,'--','LineWidth',1.8)
    if ~isnan(first)
        plot(ax,first,x(t == first),'ro', ...
            'MarkerSize',24,'LineWidth',3)
    end
    hold(ax,'off')
    axis(ax,[-0.2 2.2 2.2 3.2])
    xticks(ax,0:2)
    yticks(ax,2.25:0.25:3)
    ax.FontSize = 20;
    xlabel(ax,'时间（s）')
    ylabel(ax,'电流（mA）')
    title(ax,names(k),'FontSize',21)
    fprintf('%d  %g\n',k,first)
end
