function [code,output,panels] = object_case(n,mode)
% 读取 objects81.m 的第 n 段。预览用 object_case(n,'preview')。
% 复算时每个图窗对应一个结构，x、y 每列一条线，width 为各线的线宽。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 2
        mode = 'run';
    end
    [code,output,panels] = graphics_case('objects81.m',n,mode,@runCase);
    if strcmp(mode,'preview')
        panels = struct('x',{},'y',{},'width',{});
    end
end

function [output,panels] = runCase(code)
    % 单独的函数工作区允许清单创建、复制和清除自己的句柄变量。
    f = []; f2 = []; ax = []; ax2 = [];
    try
        output = regexprep(evalc(code),'[\r\n]+$','');
        panels = [snapshot(f,ax),snapshot(f2,ax2)];
    catch problem
        discard(f,f2)
        rethrow(problem)
    end
    discard(f,f2)
end

function panel = snapshot(fig,axisHandle)
    panel = struct('x',{},'y',{},'width',{});
    if isempty(fig) || ~isgraphics(fig,'figure')
        return
    end
    assert(isgraphics(axisHandle,'axes') && axisHandle.Parent == fig)
    panel = struct('x',[],'y',[],'width',[]);
    lines = flipud(findobj(axisHandle,'Type','line'));
    for j = 1:numel(lines)
        panel.x(:,j) = lines(j).XData(:);
        panel.y(:,j) = lines(j).YData(:);
        panel.width(j) = lines(j).LineWidth;
    end
end

function discard(f,f2)
    % 只处理清单自己创建的图窗，清单【07】已经关闭了 f。
    if ~isempty(f2) && isgraphics(f2,'figure')
        delete(f2)
    end
    if ~isempty(f) && isgraphics(f,'figure')
        delete(f)
    end
end
