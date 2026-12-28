function [code,output,panels] = object_case(n,mode)
% 读取 objects81.m 的第 n 段。预览用 object_case(n,'preview')。
% 复算时每个图窗对应一个结构，x、y 每列一条线，width 为各线的线宽。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 2
        mode = 'run';
    end
    assert(any(strcmp(mode,{'preview','run'})),'请选择 preview 或 run。')
    file = fullfile(fileparts(mfilename('fullpath')),'objects81.m');
    source = strrep(fileread(file,'Encoding','UTF-8'),sprintf('\r\n'),newline);
    [labels,parts] = regexp(source,'(?m)^%% 【(\d+)】[^\n]+\n','tokens','split');
    assert(numel(labels)==10 && isempty(parts{1}),'请检查 8.1 清单分节。')
    validateattributes(n,{'numeric'},{'scalar','integer','>=',1,'<=',numel(labels)})
    assert(strcmp(labels{n}{1},sprintf('%02d',n)),'请检查 8.1 清单编号。')
    code = regexprep(parts{n+1},'\n+$','');
    output = '';
    panels = struct('x',{},'y',{},'width',{});
    if strcmp(mode,'preview')
        return
    end

    previous = get(groot,'CurrentFigure');
    visibility = 'remove';
    if isfield(get(groot,'default'),'defaultFigureVisible')
        visibility = get(groot,'DefaultFigureVisible');
    end
    fmt = format;
    restoreState = onCleanup(@() restore(previous,visibility,fmt));
    set(groot,'DefaultFigureVisible','off')
    format short
    format compact
    [output,panels] = runCase(code);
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

function restore(previous,visibility,fmt)
    format(fmt)
    set(groot,'DefaultFigureVisible',visibility)
    if isempty(previous) || isgraphics(previous,'figure')
        set(groot,'CurrentFigure',previous)
    end
end
