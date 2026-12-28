function logText = check_layers83(mode)
% 逐段独立执行清单，检查原图窗中保留了哪条线、图例和坐标轴。
% check_layers83('write-logs') 在全部检查通过后写入随书日志。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 1
        mode = 'check';
    end
    assert(any(strcmp(mode,{'check','write-logs'})),'请选择 check 或 write-logs。')
    base = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(base,'layers83.m'),'Encoding','UTF-8');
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
        preview = layers_case(n,'preview');
        [code,output,panels] = layers_case(n);
        assert(strcmp(preview,code) && contains(source,code), ...
            '清单 %d 的预览与实际执行代码不一致。',n)
        assert(strcmp(output,reference(expected{n})), ...
            '清单 %d 的回显不符。',n)
        checkPanels(n,panels)
        assert(isequal(windows,findall(groot,'Type','figure')) && ...
            isequal(previous,get(groot,'CurrentFigure')) && ...
            isequaln(defaults,get(groot,'default')), ...
            '清单 %d 改变了原有图窗或图形默认值。',n)
        blocks{n} = [titles{n}{1} newline output];
    end
    header = sprintf(['8.3　多曲线、图例、布局与修改\nMATLAB R%s (%s)\n\n' ...
        '在独立函数工作区中逐段执行 layers83.m，记录原始回显。'], ...
        version('-release'),computer('arch'));
    logText = [header newline newline strjoin(blocks,[newline newline]) newline];
    if strcmp(mode,'write-logs')
        target = fullfile(base,'..','assets','layers83.txt');
        file = fopen(target,'w','n','UTF-8');
        assert(file~=-1,'无法打开日志文件。')
        closeLog = onCleanup(@() fclose(file));
        fprintf(file,'%s',logText);
    end
    fprintf('LAYERS83_OK sections=%d\n',numel(titles))
end

function text = reference(values)
    rows = cell(size(values));
    for k = 1:numel(values)
        rows{k} = evalc('disp(values{k})');
    end
    text = regexprep([rows{:}],'[\r\n]+$','');
end

function expected = predictions()
    % 每段每次 disp 的实参。逻辑数组与数值数组的显示间距不同。
    expected = {
        {[2 0],[5 4]}
        {logical([1 0]),logical([0 1 0])}
        {logical([1 1 1]),logical([1 1 0])}
        {logical([1 1]),logical([0 0 1])}
        {'乙 甲'}
        {'甲 乙','乙 甲',[5 4]}
        {'甲 乙','甲 乙',[5 4]}
        {[3 1]}
        {[2 1]}
        {logical([1 1 1]),[0 4 0 3]}
        {[0 4 0 4],[0 6 0 6]}
        {logical([1 0 1])}
        {[3 4 5],[3 1 5]}
        {logical([1 1]),[3 4 5],'-o'}
        {logical([0 1]),[3 4 5],'-o'}
        {[3 3],[5 1 0 4]}
        {[3 3],[5 1 0 5]}
        {'甲 乙',[2 5 0]}
        {[4 2 3],[6 3 4]}
    };
end

function checkPanels(n,panels)
    % 每个元胞对应一格。字母按这一格中的创建顺序表示甲、乙、基准。
    layout = {
        {'AB'}, {'B'}, {'AB'}, {'C'}, {'BA'}, {'BA'}, {'BA'}, {'ABC'}, {'ABC'}, ...
        {'A','B'}, {'A','B'}, {'AC','B'}, {'A'}, {'A'}, {'A'}, {'B'}, {'B'}, ...
        {'BA'}, {'A','B'}
    };
    tiles = layout{n};
    assert(isequal([panels.Tile],1:numel(tiles)) && ~any([panels.Hold]), ...
        '清单 %d 的布局或最终叠画状态不符。',n)
    for k = 1:numel(tiles)
        p = panels(k);
        channels = tiles{k};
        assert(numel(p.Curves)==numel(channels))
        for j = 1:numel(channels)
            checkLine(n,channels(j),p.Curves(j))
        end
        % 手动上限恰好等于末值时，也要能分辨坐标轴的自动模式。
        assert(strcmp(p.XLimMode,'manual')==ismember(n,[11 16 19]))
        assert(strcmp(p.YLimMode,'manual')==ismember(n,[11 16 17 19]))
        checkLegend(n,p)
    end
    switch n
        case 10
            assert(isequal([panels.XLim],[0 4 0 3]))
        case 11
            assert(isequal([panels.XLim],[0 4 0 4]) && isequal([panels.YLim],[0 6 0 6]))
        case {16,17}
            assert(isequal(panels.YLim,[0 6]))
            % 两份坐标相同，只有【16】的最后一笔超出了横轴范围。
            assert((panels.Curves.XData(end)>panels.XLim(2))==(n==16))
        case 19
            assert(isequal([panels.XLim],[0 6 0 6]) && isequal([panels.YLim],[0 8 0 8]))
    end
end

function checkLine(n,id,h)
    switch id
        case 'A'
            x = [0 1 4]; y = [3 1 5];
            rgb = [0 0 1]; style = '-'; marker = 'o';
            if n==14 || n==15
                y = [3 4 5];
            elseif n>=18
                x = [0 2 4]; y = [1 4 2];
            end
        case 'B'
            x = [0 3]; y = [2 4];
            rgb = [1 0 0]; style = '--'; marker = 'square';
            if n==16 || n==17
                x = [0 3 5]; y = [2 4 1];
            elseif n==18
                x = [0 2 4]; y = [6 2 5];
            elseif n==19
                x = [0 2 4 6]; y = [6 2 5 3];
            end
        case 'C'
            x = [0 4]; y = [3 3];
            rgb = [0 0 0]; style = '-'; marker = 'none';
    end
    assert(isequal(h.XData,x) && isequal(h.YData,y) && isequal(h.Color,rgb) && ...
        strcmp(h.LineStyle,style) && strcmp(h.Marker,marker) && ...
        h.LineWidth==0.5 && h.MarkerSize==6, ...
        '清单 %d 的曲线 %s 坐标或样式不符。',n,id)
end

function checkLegend(n,p)
    % 【06】和【07】显示的文字相同，必须核对文字对应的原曲线。
    switch n
        case 5
            names = {'乙','甲'}; order = [1 2];
        case 6
            names = {'甲','乙'}; order = [1 2];
        case {7,18}
            names = {'乙','甲'}; order = [2 1];
        case 8
            names = {'甲','乙','基准'}; order = [1 2 3];
        case 9
            names = {'甲','乙','基准'}; order = [1 2];
        otherwise
            assert(isempty(p.Legend) && isempty(p.LegendOrder))
            return
    end
    assert(isequal({p.Curves.DisplayName},names) && ...
        isequal(p.Legend,names(order)) && isequal(p.LegendOrder,order), ...
        '清单 %d 的图例名称或顺序不符。',n)
    assert(strcmp(p.LegendAutoUpdate,'off')==(n==9))
    if n==7
        assert(strcmp(p.LegendLocation,'northwest'))
    end
end
