function [code,output,panels] = layers_case(n,mode,file)
% 读取 8.3、8.4 或第 8 章末的第 n 段，按格号返回各轴。没有曲线的格也保留。
% layers_case(n,'run','samples84.m') 读取观测与插值清单。
% layers_case(n,'run','review87.m') 读取章末复习与练习清单。
% layers_case(n,'preview') 只读取清单，不创建图窗。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 2
        mode = 'run';
    end
    if nargin < 3
        file = 'layers83.m';
    end
    assert(any(strcmp(file,{'layers83.m','samples84.m','review87.m'})), ...
        '请选择 8.3、8.4 或第 8 章末的清单。')
    [code,output,panels] = graphics_case(file,n,mode,@runCase);
end

function [output,panels] = runCase(code)
    f = [];
    try
        output = regexprep(evalc(code),'[\r\n]+$','');
        assert(isscalar(f) && isgraphics(f,'figure'))
        targets = findall(f,'Type','axes');
        assert(~isempty(targets),'清单中没有坐标轴。')
        panels = arrayfun(@snapshot,targets(:));
        [tiles,order] = sort([panels.Tile]);
        assert(isequal(tiles,1:numel(panels)),'请检查清单中的格号。')
        panels = panels(order);
    catch problem
        if isscalar(f) && isgraphics(f,'figure')
            delete(f)
        end
        rethrow(problem)
    end
    delete(f)
end

function panel = snapshot(ax)
    panel.Tile = 1;
    if ~isempty(ax.Layout)
        panel.Tile = ax.Layout.Tile;
    end
    panel.XLim = ax.XLim;
    panel.YLim = ax.YLim;
    panel.XLimMode = ax.XLimMode;
    panel.YLimMode = ax.YLimMode;
    panel.XLabel = char(ax.XLabel.String);
    panel.YLabel = char(ax.YLabel.String);
    panel.Title = char(ax.Title.String);
    panel.Hold = ishold(ax);
    % 本节各例只画普通折线，且没有重排层次。先还原创建顺序。
    lines = flipud(findobj(ax,'Type','line'));
    panel.Curves = arrayfun(@lineData,lines(:));
    panel.Legend = {};
    panel.LegendOrder = [];
    panel.LegendLocation = '';
    panel.LegendAutoUpdate = '';
    if ~isempty(ax.Legend)
        panel.Legend = ax.Legend.String;
        panel.LegendLocation = ax.Legend.Location;
        panel.LegendAutoUpdate = char(ax.Legend.AutoUpdate);
        % 本节用互不相同的图例名。先按实际名称配对，再按图例顺序重画。
        names = {panel.Curves.DisplayName};
        for k = 1:numel(panel.Legend)
            match = find(strcmp(names,panel.Legend{k}));
            assert(isscalar(match),'图例名称必须能唯一找到一条线。')
            panel.LegendOrder(k) = match;
        end
    end
end

function curve = lineData(h)
    curve.XData = h.XData;
    curve.YData = h.YData;
    curve.LineStyle = h.LineStyle;
    curve.Marker = h.Marker;
    curve.Color = h.Color;
    curve.LineWidth = h.LineWidth;
    curve.MarkerSize = h.MarkerSize;
    curve.DisplayName = h.DisplayName;
end
