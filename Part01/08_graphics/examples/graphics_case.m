function [code,output,result] = graphics_case(file,n,mode,runCase)
% 预览只取随书脚本的分节。运行时由各节在自己的工作区取回图形数据。
% SPDX-License-Identifier: Apache-2.0
    switch file
        case 'objects81.m'
            count = 10;
        case 'plot82.m'
            count = 20;
        case 'layers83.m'
            count = 19;
        case 'samples84.m'
            count = 18;
        case 'grids85.m'
            count = 18;
        case 'labels86.m'
            count = 23;
        case 'review87.m'
            count = 16;
        otherwise
            error('请选择本章提供的清单。')
    end
    assert(any(strcmp(mode,{'preview','run'})),'请选择 preview 或 run。')
    path = fullfile(fileparts(mfilename('fullpath')),file);
    source = strrep(fileread(path,'Encoding','UTF-8'),sprintf('\r\n'),newline);
    [labels,parts] = regexp(source,'(?m)^%% 【(\d+)】[^\n]+\n','tokens','split');
    assert(numel(labels)==count && isempty(parts{1}),'请检查 %s 的清单分节。',file)
    validateattributes(n,{'numeric'},{'scalar','integer','>=',1,'<=',count})
    assert(strcmp(labels{n}{1},sprintf('%02d',n)),'请检查 %s 的清单编号。',file)
    code = regexprep(parts{n+1},'\n+$','');
    output = '';
    result = [];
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
    [output,result] = runCase(code);
end

function restore(previous,visibility,fmt)
    format(fmt)
    set(groot,'DefaultFigureVisible',visibility)
    if isempty(previous) || isgraphics(previous,'figure')
        set(groot,'CurrentFigure',previous)
    end
end
