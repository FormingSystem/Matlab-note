function logText = check_samples84(mode)
% 逐段独立执行清单，核对观测、缺测和估计点的坐标、样式与回显。
% check_samples84('write-logs') 在全部检查通过后写入随书日志。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 1
        mode = 'check';
    end
    assert(any(strcmp(mode,{'check','write-logs'})),'请选择 check 或 write-logs。')
    base = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(base,'samples84.m'),'Encoding','UTF-8');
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
    blocks = cell(1,numel(titles));
    for n = 1:numel(titles)
        preview = layers_case(n,'preview','samples84.m');
        [code,output,panels] = layers_case(n,'run','samples84.m');
        assert(strcmp(preview,code) && contains(source,code), ...
            '清单 %d 的预览与实际执行代码不一致。',n)
        assert(strcmp(output,reference(expected{n})), ...
            '清单 %d 的回显不符。',n)
        checkPlot(n,panels)
        assert(isequal(windows,findall(groot,'Type','figure')) && ...
            isequal(previous,get(groot,'CurrentFigure')) && ...
            isequaln(defaults,get(groot,'default')), ...
            '清单 %d 改变了原有图窗或图形默认值。',n)
        blocks{n} = [titles{n}{1} newline output];
    end
    header = sprintf(['8.4　观测、缺测和插值\nMATLAB R%s (%s)\n\n' ...
        '在独立函数工作区中逐段执行 samples84.m，记录原始回显。'], ...
        version('-release'),computer('arch'));
    logText = [header newline newline strjoin(blocks,[newline newline]) newline];
    if strcmp(mode,'write-logs')
        target = fullfile(base,'..','assets','samples84.txt');
        file = fopen(target,'w','n','UTF-8');
        assert(file~=-1,'无法打开日志文件。')
        closeLog = onCleanup(@() fclose(file));
        fprintf(file,'%s',logText);
    end
    fprintf('SAMPLES84_OK sections=%d\n',numel(titles))
end

function text = reference(values)
    rows = cell(size(values));
    for k = 1:numel(values)
        rows{k} = evalc('disp(values{k})');
    end
    text = regexprep([rows{:}],'[\r\n]+$','');
end

function expected = predictions()
    % 逐项列出手算结果，保留列查询和逻辑掩码各自的形状及类型。
    expected = {
        {[0 1; 2 4; 4 2],'none'}
        {[0 1; 2 4; 4 2],false}
        {[2 4 2],[2 6; 4 8]}
        {[3 NaN],logical([0 0 1 0 0]),[5 4]}
        {logical([1 1 0 1 1]),[0 2 6 8],[1 4 8 3]}
        {true(1,5),[3 0]}
        {[0 2 3 6],[0 2 6 8],[1 4 8 3]}
        {[0 1; 3 5; 8 3],'-'}
        {1/4,[3 5 6]}
        {[3 5],[3 5]}
        {[3 1],[5 7; 1 2.5; 3 5]}
        {[5 8],[6 8]}
        {[NaN 4 8 NaN],[3 4 8 9]}
        {[3 NaN 5],logical([0 0 1 0 0])}
        {[3 5 0 1; 8 3 1 0; 9 NaN 0 0]}
        {logical([0 1]),[3 10]}
        {[0 4 5 8],[2 0 3 5],4}
        {[1 3 1; 9 NaN 0]}
    };
end

function checkPlot(n,p)
    assert(isscalar(p) && p.Tile==1 && ~p.Hold,'清单 %d 的坐标轴或叠画状态不符。',n)
    bounds = [8 10];
    switch n
        case {1,2}
            bounds = [6 6];
        case 15
            bounds = [9 10];
        case 16
            bounds = [8 12];
        case 17
            bounds = [8 6];
        case 18
            bounds = [9 8];
    end
    assert(isequal(p.XLim,[0 bounds(1)]) && isequal(p.YLim,[0 bounds(2)]) && ...
        strcmp(p.XLimMode,'manual') && strcmp(p.YLimMode,'manual'), ...
        '清单 %d 的时间或电流范围不符。',n)

    % 蓝色圆圈按实际传给 plot 的数据核对。第 7 段故意让时间错位。
    x = [0 2 6 8]; y = [1 4 8 3];
    switch n
        case {1,2}
            x = [0 2 4]; y = [1 4 2];
        case {4,14,15}
            x = [0 2 3 6 8]; y = [1 4 NaN 8 3];
        case 6
            x = [0 2 3 6 8]; y = [1 4 0 8 3];
        case 7
            x = [0 2 3 6];
        case 8
            x = [0 2 3 6 8]; y = [1 NaN 5 NaN 3];
        case {9,10,13}
            x = [2 6]; y = [4 8];
        case 17
            x = [0 4 5 8]; y = [2 0 3 5];
        case 18
            x = [0 1 4 7 9]; y = [2 NaN 6 3 NaN];
    end
    style = '-';
    if ismember(n,[1 12 13 15 18])
        style = 'none';
    elseif ismember(n,9:11)
        style = '--';
    end
    hasSecond = ismember(n,[9:16 18]);
    assert(numel(p.Curves)==1+hasSecond,'清单 %d 的曲线条数不符。',n)
    checkLine(n,p.Curves(1),x,y,'o',style,[0 0 1])

    % 红色对象单独检查，防止把估计点混入原始读数。
    if hasSecond
        x = 3; y = 5; marker = 'diamond'; style = 'none';
        switch n
            case 11
                x = [5 1 3]; y = [7 2.5 5];
            case 13
                x = [1 7]; y = [3 9]; marker = 'x';
            case 15
                % 查了两笔，只能画出一枚菱形。第二笔仍保留在对象中。
                x = [3 9]; y = [5 NaN];
            case 16
                x = [2 3 6]; y = [4 10 8]; marker = 'none'; style = '--';
            case 18
                x = 1; y = 3;
        end
        checkLine(n,p.Curves(2),x,y,marker,style,[1 0 0])
    end

    switch n
        case 10
            labels = {'观测与连线','估计'};
        case 16
            labels = {'观测与连线','假设过程'};
        case 18
            labels = {'观测','估计'};
        otherwise
            assert(isempty(p.Legend) && isempty(p.LegendOrder))
            return
    end
    assert(isequal({p.Curves.DisplayName},labels) && isequal(p.Legend,labels) && ...
        isequal(p.LegendOrder,[1 2]),'清单 %d 的图例与曲线没有正确对应。',n)
end

function checkLine(n,h,x,y,marker,style,rgb)
    % 这些样例的坐标是整数或二进制可精确表示的小数，缺测还须逐位同为 NaN。
    assert(isequal(h.XData,x) && isequaln(h.YData,y), ...
        '清单 %d 的原始坐标、缺测位置或估计值不符。',n)
    assert(strcmp(h.Marker,marker) && strcmp(h.LineStyle,style) && ...
        isequal(h.Color,rgb) && h.LineWidth==0.5 && h.MarkerSize==6, ...
        '清单 %d 的标记或连线样式不符。',n)
end
