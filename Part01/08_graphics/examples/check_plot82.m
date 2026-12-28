function logText = check_plot82(mode)
% 逐段核对命令窗口回显和每条线的实际坐标、线型与标记。
% check_plot82('write-logs') 通过后更新随书日志。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 1
        mode = 'check';
    end
    assert(any(strcmp(mode,{'check','write-logs'})),'请选择 check 或 write-logs。')
    base = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(base,'plot82.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    titles = regexp(source,'(?m)^%% (【\d+】[^\n]+)','tokens');
    [expected,points] = predictions();
    assert(numel(titles)==numel(expected) && numel(titles)==numel(points))
    previous = get(groot,'CurrentFigure');
    windows = findall(groot,'Type','figure');
    defaults = get(groot,'default');
    oldFormat = format;
    restoreFormat = onCleanup(@() format(oldFormat));
    format short
    format compact
    blocks = cell(1,numel(titles));
    for n = 1:numel(titles)
        preview = plot_case(n,'preview');
        [code,output,curves] = plot_case(n);
        assert(strcmp(preview,code) && contains(source,code), ...
            '清单 %d 的预览与实际执行代码不一致。',n)
        assert(strcmp(output,reference(expected{n})),'清单 %d 的回显不符。',n)
        assert(numel(curves)==size(points{n},1),'清单 %d 的曲线数不符。',n)
        for k = 1:numel(curves)
            checkCurve(n,k,curves(k),points{n}{k,1},points{n}{k,2})
        end
        assert(isequal(windows,findall(groot,'Type','figure')) && ...
            isequal(previous,get(groot,'CurrentFigure')) && ...
            isequaln(defaults,get(groot,'default')), ...
            '清单 %d 改变了原有图窗或图形默认值。',n)
        blocks{n} = [titles{n}{1} newline output];
    end
    checkBoundaries()
    assert(isequal(windows,findall(groot,'Type','figure')) && ...
        isequal(previous,get(groot,'CurrentFigure')))
    header = sprintf(['8.2　plot 的调用形式\nMATLAB R%s (%s)\n\n' ...
        '在独立函数工作区中逐段执行 plot82.m。【03】显示本次捕获的错误标识。'], ...
        version('-release'),computer('arch'));
    logText = [header newline newline strjoin(blocks,[newline newline]) newline];
    if strcmp(mode,'write-logs')
        target = fullfile(base,'..','assets','plot82.txt');
        file = fopen(target,'w','n','UTF-8');
        assert(file~=-1,'无法打开日志文件。')
        closeLog = onCleanup(@() fclose(file));
        fprintf(file,'%s',logText);
    end
    fprintf('PLOT82_OK sections=%d\n',numel(titles))
end

function [expected,points] = predictions()
    % 每段预期的各次 disp。逻辑值、数字和文本分别交给 MATLAB 排版。
    expected = {
        {[1 3; 2 1; 3 5]}
        {[0 3; 1 1; 4 5]}
        {'MATLAB:samelen'}
        {[2 3],[1 2 3],[2 4 1],[3 1 5]}
        {[3 2],[2 3],[4 1],[1 5]}
        {[2 3],[0 1 4],[2 4 1],[3 1 5]}
        {[2 3],[0 1 4],[2 4 1],[3 1 5]}
        {[3 3],[3 1 5],[4 1 8]}
        {[3 0; 1 1; 5 4]}
        {[0 3; 2 1; 5 5]}
        {[0 4 1],'-','none'}
        {[0 4 1],'none','o'}
        {[0 4 1],'--','o',[1 0 0]}
        {[4 5],'-','none'}
        {[4 5],'none','o'}
        {'-','o',2}
        {'-','o',2}
        {[2 2],[6 6],[6 10]}
        {[2 11],false,[0.5 0.25 0.25]}
        {[2 4],[0 7 1 8],[0 7 6 3]}
    };
    % 每段一个元胞数组，每行一条曲线，每列分别列出完整的横、纵坐标。
    t = [0 1 4]; a = [2 4 1]; b = [3 1 5];
    back = {[0 4 1],[3 5 1]};
    points = {
        {1:3,b}
        {t,b}
        {}
        {1:3,a; 1:3,b}
        {1:2,[2 3]; 1:2,[4 1]; 1:2,[1 5]}
        {t,a; t,b}
        {t,a; t,b}
        {t,a; t,b; t,[7 8 9]}
        {a,t; b,t}
        {t,a; [0 2 5],b}
        back
        back
        back
        {4,5}
        {4,5}
        back
        back
        {t,b; [0 3],[2 4]}
        {[0 1],[0 1]; (0:10)/10,[0 1 4 9 16 25 36 49 64 81 100]/100}
        {[0 2 3 7],[1 4 2 8]; [0 2 3 7],[6 2 5 3]}
    };
end

function text = reference(values)
    rows = cell(size(values));
    for k = 1:numel(values)
        rows{k} = evalc('disp(values{k})');
    end
    text = regexprep([rows{:}],'[\r\n]+$','');
end

function checkCurve(n,k,c,x,y)
    % 【19】用整数平方后除以 100 独立验算，允许步进与平方的舍入差。
    tolerance = 0;
    if n==19
        tolerance = 4*eps(1);
    end
    assert(isequal(size(c.XData),size(x)) && isequal(size(c.YData),size(y)) && ...
        all(abs(c.XData-x)<=tolerance) && all(abs(c.YData-y)<=tolerance), ...
        '清单 %d 第 %d 条线的坐标不符。',n,k)
    style = '-'; marker = 'o';
    switch n
        case {11,14}
            marker = 'none';
        case {12,15}
            style = 'none';
        case 13
            style = '--';
            assert(isequal(c.Color,[1 0 0]))
        case 18
            if k==1
                assert(isequal(c.Color,[0 0 1]) && c.MarkerSize==6)
            else
                style = '--'; marker = 'square';
                assert(isequal(c.Color,[1 0 0]) && c.MarkerSize==10)
            end
        case 19
            if k==1
                style = '--';
            else
                marker = 'square';
            end
    end
    if n>=16 && n<=19
        assert(c.LineWidth==2,'清单 %d 第 %d 条线的线宽不符。',n,k)
    end
    assert(strcmp(c.LineStyle,style) && strcmp(c.Marker,marker), ...
        '清单 %d 第 %d 条线的线型或标记不符。',n,k)
end

function checkBoundaries()
% 正文中的短对照不占清单号。直接读取对象，避免只凭图形猜测输入。
    previous = get(groot,'CurrentFigure');
    f = figure('Visible','off');
    cleanup = onCleanup(@() restoreFigure(f,previous));
    ax = axes(f);
    h = plot(ax,0,[1 6],'-o');
    assert(numel(h)==2 && isequal([h.XData],[0 0]) && isequal([h.YData],[1 6]))
    h = plot(ax,[0 2],[1 6],'-o');
    assert(isscalar(h) && isequal(h.XData,[0 2]) && isequal(h.YData,[1 6]))
    h = plot(ax,[0 4 1],[3 5 1],'.-');
    assert(strcmp(h.LineStyle,'-') && strcmp(h.Marker,'.'))
    h = plot(ax,[0 4 1],[3 5 1],'-.');
    assert(strcmp(h.LineStyle,'-.') && strcmp(h.Marker,'none'))
    T = [0 0; 1 2; 4 5];
    U = [2 3; 4 1; 1 5];
    h = plot(ax,T,U,[0 3],[2 4],'rs');
    assert(numel(h)==3 && isequal(h(3).YData,[2 4]) && ...
        strcmp(h(3).LineStyle,'none') && strcmp(h(3).Marker,'square'))
end

function restoreFigure(f,previous)
    if isgraphics(f), delete(f), end
    if isempty(previous) || isgraphics(previous)
        set(groot,'CurrentFigure',previous)
    end
end
