function [code,output,panel] = grids_case(n,mode)
% 读取 8.5 的第 n 段。预览只取源码，运行另取回显及表格或原图数据。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 2
        mode = 'run';
    end
    [code,output,panel] = graphics_case('grids85.m',n,mode,@runCase);
end

function [output,panel] = runCase(code)
    f = [];
    try
        output = regexprep(evalc(code),'[\r\n]+$','');
        if isempty(f)
            % 纯数组清单没有图窗，不能通过 gca 补建坐标轴。
            if ~exist('Z','var')
                Z = [];
            end
            panel = struct('Type','table','XData',X,'YData',Y,'ZData',Z);
            return
        end
        assert(isscalar(f) && isgraphics(f,'figure'))
        ax = findall(f,'Type','axes');
        assert(isscalar(ax) && isscalar(ax.Children),'清单应只画一幅曲面或等高线图。')
        panel = snapshot(ax,ax.Children);
    catch problem
        if isscalar(f) && isgraphics(f,'figure')
            delete(f)
        end
        rethrow(problem)
    end
    delete(f)
end

function p = snapshot(ax,h)
    p.Type = h.Type;
    % 按对象保存的形状回读，保留坐标向量与完整网格之间的区别。
    p.XData = h.XData;
    p.YData = h.YData;
    p.ZData = h.ZData;
    p.XLim = ax.XLim;
    p.YLim = ax.YLim;
    p.ZLim = ax.ZLim;
    switch h.Type
        case 'surface'
            p.CData = h.CData;
            p.FaceColor = h.FaceColor;
            p.EdgeColor = h.EdgeColor;
        case 'contour'
            p.LevelList = h.LevelList;
            p.ContourMatrix = h.ContourMatrix;
        otherwise
            error('请检查清单画出的对象类型。')
    end
end
