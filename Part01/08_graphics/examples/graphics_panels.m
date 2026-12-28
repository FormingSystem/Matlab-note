function state = graphics_panels(view,panels,yname,label)
% 教学图窗右栏。保留各轴显示范围、原始坐标、曲线样式和图例顺序。
% SPDX-License-Identifier: Apache-2.0
    for p = panels(:).'
        count = numel(p.Curves);
        if isscalar(panels)
            view.titleBox([982 642 557 49],label)
            region = [118 98 444 396];
            if ~isempty(p.Legend)
                region(4) = 349;
            end
        else
            % 格号决定上下位置，不能按创建坐标轴的先后顺序排列。
            offset = 284*(2-p.Tile);
            if iscell(label)
                row = label{p.Tile};
            else
                row = sprintf('第 %d 格　　 横轴　时间 (ms)　　 %d 条线',p.Tile,count);
            end
            view.titleBox([982 363+offset 557 44],row)
            region = [118 66+offset 444 166];
        end
        a = axes(view.graph,'Units','pixels','Position',view.box(region), ...
            'FontUnits','pixels','FontName',view.ui,'FontSize',25*view.scale, ...
            'Tag','result','UserData',p.Tile,'LineWidth',1.2,'Box','on');
        a.Toolbar.Visible = 'off';
        h = gobjects(count,1);
        for j = 1:count
            c = p.Curves(j);
            % 只调整教学图窗的缩印尺寸，保留清单的颜色、虚实和标记类型。
            if c.LineWidth==0.5, c.LineWidth = 1.8; end
            if c.MarkerSize==6, c.MarkerSize = 10; end
            h(j) = line(a,c.XData,c.YData,'Color',c.Color,'LineStyle',c.LineStyle, ...
                'LineWidth',c.LineWidth,'Marker',c.Marker,'MarkerSize',c.MarkerSize, ...
                'DisplayName',c.DisplayName,'Tag','sample','UserData',j);
        end
        xlim(a,p.XLim)
        ylim(a,p.YLim)
        if diff(p.XLim)<=10
            xticks(a,p.XLim(1):p.XLim(2))
        end
        step = 1;
        if (~isscalar(panels) && diff(p.YLim)>=4) || diff(p.YLim)>10
            step = 2;
        end
        yticks(a,p.YLim(1):step:p.YLim(2))
        grid(a,'on')
        a.GridAlpha = 0.08;
        ylabel(a,yname)
        if isscalar(panels)
            % 保留原轴名，包括章末故意标错单位的例子。
            xname = p.XLabel;
            if isempty(xname), xname = '时间 (ms)'; end
            xlabel(a,xname)
        end
        if ~isempty(p.Legend)
            % 只移动图例，不追加或重排图例项。
            legend(a,h(p.LegendOrder),p.Legend,'Location','northoutside', ...
                'Orientation','horizontal','Box','off','FontName',view.ui, ...
                'FontSize',20*view.scale,'AutoUpdate',p.LegendAutoUpdate);
            a.Position = view.box(region);
        end
    end
    state = '已运行';
end
