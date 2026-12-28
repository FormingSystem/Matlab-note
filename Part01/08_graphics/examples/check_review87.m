function logText = check_review87(mode)
% 逐题复算第 8 章末清单，按原帧核对读数、缺口、估计与首次越限标记。
% check_review87('write-logs') 在检查通过后更新随书日志。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 1
        mode = 'check';
    end
    assert(any(strcmp(mode,{'check','write-logs'})),'请选择 check 或 write-logs。')
    base = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(base,'review87.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    titles = regexp(source,'(?m)^%% (【\d+】[^\n]+)','tokens');
    expected = predictions();
    assert(numel(titles)==numel(expected))
    previous = get(groot,'CurrentFigure');
    windows = findall(groot,'Type','figure');
    defaults = get(groot,'default');
    oldFormat = format;
    restoreFormat = onCleanup(@() format(oldFormat));
    format short
    format compact
    blocks = cell(size(expected));
    for n = 1:numel(titles)
        preview = layers_case(n,'preview','review87.m');
        [code,output,panels] = layers_case(n,'run','review87.m');
        assert(strcmp(preview,code) && contains(source,code), ...
            '清单 %d 的预览与实际执行代码不一致。',n)
        assert(strcmp(output,reference(expected{n})),'清单 %d 的回显不符。',n)
        checkPanels(n,panels)
        assert(isequal(windows,findall(groot,'Type','figure')) && ...
            isequal(previous,get(groot,'CurrentFigure')) && ...
            isequaln(defaults,get(groot,'default')), ...
            '清单 %d 改变了原有图窗或图形默认值。',n)
        blocks{n} = [titles{n}{1} newline output];
    end
    header = sprintf(['第 8 章　章末复习与编程练习\nMATLAB R%s (%s)\n\n' ...
        '在独立函数工作区中逐段执行 review87.m，记录原始回显。'], ...
        version('-release'),computer('arch'));
    logText = [header newline newline strjoin(blocks,[newline newline]) newline];
    if strcmp(mode,'write-logs')
        target = fullfile(base,'..','assets','review87.txt');
        file = fopen(target,'w','n','UTF-8');
        assert(file~=-1,'无法打开日志文件。')
        closeLog = onCleanup(@() fclose(file));
        fprintf(file,'%s',logText);
    end
    fprintf('REVIEW87_OK sections=%d\n',numel(titles))
end

function text = reference(values)
    rows = cell(size(values));
    for k = 1:numel(values)
        rows{k} = evalc('disp(values{k})');
    end
    text = regexprep([rows{:}],'[\r\n]+$','');
end

function expected = predictions()
    % 每段按 disp 顺序手算，图形对象另验，不能只检查格式化后的回显。
    expected = {
        {[3 33 4 3],[2 32 1 7]}
        {[0 2 5],[4 6 8]}
        {[1 6;7 3]}
        {[1 9],logical([0 1])}
        {false(1,2)}
        {true(1,2)}
        {[2 6 3]}
        {[2 5 3]}
        {[0 3 6],[2 8 5]}
        {[0 2 3 6],[2 NaN 8 5]}
        {'时间 (s)',[0 2 5]}
        {'时间 (ms)',[0 2 5]}
        {[41 43 44 45],[41 42 43 45]}
        {[2 6 6 2.4]}
        {[43 3 8],[42 2 7]}
        {[42 2 8 7.25 2.4]}
    };
end

function checkPanels(n,p)
    % 按格号逐格数线，保留【05】的空轴，防止把落在下格的线当成上格。
    counts = {2,1,2,1,[0 1],[1 1],1,1,1,1,1,1,[1 1],[2 2],[2 2],[2 2]};
    assert(isequal([p.Tile],1:numel(counts{n})) && ...
        isequal(arrayfun(@(a) numel(a.Curves),p(:).'),counts{n}), ...
        '清单 %d 的格号或各格线数不符。',n)
    xmax = [5 6 5 6 6 6 6 6 7 7 6 6 8 8 8 8];
    ymax = [8 10 8 10 10 10 8 8 10 10 10 10 10 10 10 10];
    xname = '时间 (ms)'; yname = '电流 (mA)';
    if ~isscalar(p)
        xname = ''; yname = '';
    elseif n==1 || n==11
        % 【01】输入用秒，【11】故意把毫秒标成秒。
        xname = '时间 (s)';
    end
    for a = p(:).'
        assert(~a.Hold && isempty(a.Legend) && ...
            strcmp(a.XLimMode,'manual') && strcmp(a.YLimMode,'manual') && ...
            isequal(a.XLim,[0 xmax(n)]) && isequal(a.YLim,[0 ymax(n)]) && ...
            strcmp(a.XLabel,xname) && strcmp(a.YLabel,yname), ...
            '清单 %d 第 %d 格的范围、轴名或叠画状态不符。',n,a.Tile)
    end
    blue = [0 0 1]; red = [1 0 0]; black = [0 0 0];
    h = p(1).Curves;
    t = [0 2 5];
    switch n
        case 1
            checkLine(n,h(1),[0 1 4],[5 NaN 3],'none','o',blue)
            checkLine(n,h(2),[0 1 4],[2 7 3],'none','x',red)
        case {2,11,12}
            checkLine(n,h,t,[4 6 8],'-','o',blue)
        case 3
            % 保留 MATLAB 的自动配色，检查两条线是否各取一列。
            checkLine(n,h(1),[0 4],[1 6],'-','o',[])
            checkLine(n,h(2),[0 4],[7 3],'-','o',[])
            assert(~isequal(h(1).Color,h(2).Color))
        case {4,8}
            checkLine(n,h,t,[1 5 3],'-','square',red)
        case 5
            checkLine(n,p(2).Curves,t,[4 6 8],'-','o',blue)
        case 6
            checkLine(n,h,t,[4 6 8],'-','o',blue)
            checkLine(n,p(2).Curves,t,[1 5 3],'-','square',red)
        case 7
            checkLine(n,h,t,[4 6 3],'-','square',red)
        case 9
            checkLine(n,h,[0 3 6],[2 8 5],'-','o',blue)
        case 10
            checkLine(n,h,[0 2 3 6],[2 NaN 8 5],'-','o',blue)
        case {13,14,15,16}
            t = [0 2 3 6 8]; a = [2 NaN 8 5 9]; b = [5 7 0 NaN 4];
            if n==16
                a = [2 8 NaN 5 9];
            end
            checkLine(n,h(1),t,a,'-','o',blue)
            checkLine(n,p(2).Curves(1),t,b,'-','square',red)
            % 缺口保留在原线上，菱形是估计值，叉号只能标在有记录的原帧上。
            if n==14 || n==16
                if n==14
                    checkLine(n,h(2),2,6,'none','diamond',black)
                else
                    checkLine(n,h(2),3,7.25,'none','diamond',black)
                end
                checkLine(n,p(2).Curves(2),6,2.4,'none','diamond',black)
            elseif n==15
                checkLine(n,h(2),3,8,'none','x',black)
                checkLine(n,p(2).Curves(2),2,7,'none','x',black)
            end
    end
end

function checkLine(n,h,x,y,style,marker,rgb)
    width = 0.5;
    if n==2, width = 2; end
    assert(isequal(h.XData,x) && isequaln(h.YData,y), ...
        '清单 %d 的原始坐标、缺测位置或标记位置不符。',n)
    assert(strcmp(h.LineStyle,style) && strcmp(h.Marker,marker) && ...
        h.LineWidth==width && h.MarkerSize==6 && (isempty(rgb) || isequal(h.Color,rgb)), ...
        '清单 %d 的曲线样式不符。',n)
end
