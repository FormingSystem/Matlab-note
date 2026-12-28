function [code,output,p] = labels_case(n,mode)
% 读取 8.6 的第 n 段。运行时取回真实坐标轴、标注和写入 PNG 的像素。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 2
        mode = 'run';
    end
    [code,output,p] = graphics_case('labels86.m',n,mode,@runCase);
end

function [output,result] = runCase(code)
    previousFigures = findall(groot,'Type','figure');
    f = []; g = []; q = []; r = [];
    png = ''; file = ''; file2 = '';
    try
        output = regexprep(evalc(code),'[\r\n]+$','');
        result.OriginalAxes = readAxes(f);
        result.Axes = result.OriginalAxes;
        result.Opened = isscalar(g) && isgraphics(g,'figure') && ~isequal(g,f);
        if result.Opened
            result.Axes = readAxes(g);
        end
        result.ReopenedAxes = readAxes(q);
        result.NewAxes = readAxes(r);
        result.Reused = result.Opened && isequal(q,g);
        result.Pixels = [];
        if ~isempty(png)
            result.Pixels = imread(png);
        end
    catch problem
        release(previousFigures,{f,g,q,r},png,file,file2)
        rethrow(problem)
    end
    release(previousFigures,{f,g,q,r},png,file,file2)
end

function release(previous,windows,png,file,file2)
    % reuse 会交回同一图窗。只删本段新建且还存在的图窗。
    for k = 1:numel(windows)
        h = windows{k};
        if isa(h,'matlab.ui.Figure') && isscalar(h) && isgraphics(h,'figure') && ~any(h==previous)
            delete(h)
        end
    end
    removeOutput(png,'.png')
    removeOutput(file,'.fig')
    removeOutput(file2,'.fig')
end

function removeOutput(path,extension)
    % 清单为每个文件单独取 tempname，出错时文件也可能还没有写完。
    if isempty(path) || ~isfile(path)
        return
    end
    [folder,~,suffix] = fileparts(path);
    assert(strcmp(folder,fileparts(tempname)) && strcmp(suffix,extension), ...
        '请检查临时文件的目录和扩展名。')
    delete(path)
end

function axesData = readAxes(f)
    axesData = [];
    if ~isscalar(f) || ~isgraphics(f,'figure')
        return
    end
    targets = findall(f,'Type','axes');
    assert(~isempty(targets),'清单中没有坐标轴。')
    data = arrayfun(@snapshot,targets(:));
    [tiles,order] = sort([data.Tile]);
    assert(isequal(tiles,1:numel(data)),'请检查清单中的格号。')
    axesData = data(order);
end

function data = snapshot(ax)
    data.Tile = 1;
    if ~isempty(ax.Layout)
        data.Tile = ax.Layout.Tile;
    end
    data.XLabel = char(ax.XLabel.String);
    data.YLabel = char(ax.YLabel.String);
    data.Title = char(ax.Title.String);
    data.Legend = {};
    data.LegendLocation = '';
    if ~isempty(ax.Legend)
        data.Legend = ax.Legend.String;
        data.LegendLocation = ax.Legend.Location;
    end
    data.XLimMode = ax.XLimMode;
    data.XLim = ax.XLim;
    data.YLim = ax.YLim;
    data.XTick = ax.XTick;
    data.YTick = ax.YTick;
    data.XTickLabel = cellstr(ax.XTickLabel);
    data.YTickLabel = cellstr(ax.YTickLabel);
    data.XExponent = ax.XAxis.Exponent;
    data.YExponent = ax.YAxis.Exponent;
    data.XTickMode = ax.XTickMode;
    data.XTickLabelMode = ax.XTickLabelMode;
    data.FontSize = ax.FontSize;
    % 只取数据层中由程序创建的标注，轴名与标题已另存。
    children = flipud(ax.Children);
    data.Lines = arrayfun(@lineData,findobj(children,'flat','Type','line'));
    data.Text = arrayfun(@textData,findobj(children,'flat','Type','text'));
    refs = findobj(children,'flat','Type','constantline');
    data.XLines = arrayfun(@reference,findobj(refs,'flat','InterceptAxis','x'));
    data.YLines = arrayfun(@reference,findobj(refs,'flat','InterceptAxis','y'));
    data.Contour = [];
    h = findobj(children,'flat','Type','contour');
    if ~isempty(h)
        data.Contour = struct('XData',h.XData,'YData',h.YData,'ZData',h.ZData, ...
            'LevelList',h.LevelList,'ContourMatrix',h.ContourMatrix);
    end
end

function p = lineData(h)
    p.Tag = h.Tag;
    p.XData = h.XData;
    p.YData = h.YData;
    p.LineStyle = h.LineStyle;
    p.Marker = h.Marker;
    p.LineWidth = h.LineWidth;
    p.MarkerSize = h.MarkerSize;
    p.Color = h.Color;
    p.DisplayName = h.DisplayName;
end

function p = textData(h)
    p.Units = h.Units;
    p.Position = h.Position;
    p.String = char(h.String);
    p.HorizontalAlignment = h.HorizontalAlignment;
    p.VerticalAlignment = h.VerticalAlignment;
    p.FontSize = h.FontSize;
    p.Color = h.Color;
end

function p = reference(h)
    p.Value = h.Value;
    p.Label = char(h.Label);
    p.LabelHorizontalAlignment = h.LabelHorizontalAlignment;
    p.LabelVerticalAlignment = h.LabelVerticalAlignment;
    p.LabelOrientation = h.LabelOrientation;
    p.LineStyle = h.LineStyle;
    p.Color = h.Color;
    p.LineWidth = h.LineWidth;
end
