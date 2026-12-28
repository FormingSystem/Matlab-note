function [code,output,curves] = plot_case(n,mode)
% plot_case(n,'preview') 只读清单。运行后按 plot 返回的句柄顺序记录每条线。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 2
        mode = 'run';
    end
    [code,output,curves] = graphics_case('plot82.m',n,mode,@runCase);
end

function [output,curves] = runCase(code)
    f = []; ax = []; h = [];
    try
        output = regexprep(evalc(code),'[\r\n]+$','');
        curves = snapshot(f,ax,h);
    catch problem
        if ~isempty(f) && isgraphics(f,'figure')
            delete(f)
        end
        rethrow(problem)
    end
    delete(f)
end

function curves = snapshot(f,ax,h)
    assert(isgraphics(ax,'axes') && ax.Parent==f)
    assert(numel(findobj(ax,'Type','line'))==numel(h))
    % 【03】的 plot 调用失败，没有曲线，返回空结构数组。
    sample = struct('XData',[],'YData',[],'LineStyle','','Marker','', ...
        'Color',[],'LineWidth',[],'MarkerSize',[]);
    curves = repmat(sample,numel(h),1);
    keys = fieldnames(sample);
    for line = 1:numel(h)
        assert(isgraphics(h(line),'line') && h(line).Parent==ax)
        for j = 1:numel(keys)
            key = keys{j};
            curves(line).(key) = h(line).(key);
        end
    end
end
