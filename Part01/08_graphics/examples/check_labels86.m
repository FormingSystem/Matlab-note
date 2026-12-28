function logText = check_labels86(mode)
% 对照 8.6 的原始对象、文字位置、PNG 像素和重开后的图窗。
% check_labels86('write-logs') 全部通过后更新随书日志。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 1
        mode = 'check';
    end
    assert(any(strcmp(mode,{'check','write-logs'})),'请选择 check 或 write-logs。')
    base = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(base,'labels86.m'),'Encoding','UTF-8');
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
        preview = labels_case(n,'preview');
        [code,output,p] = labels_case(n);
        assert(strcmp(preview,code) && contains(source,code), ...
            '清单 %d 的预览与实际执行代码不一致。',n)
        assert(strcmp(output,reference(expected{n})),'清单 %d 的回显不符。',n)
        checkObjects(n,p)
        assert(isequal(windows,findall(groot,'Type','figure')) && ...
            isequal(previous,get(groot,'CurrentFigure')) && ...
            isequaln(defaults,get(groot,'default')), ...
            '清单 %d 改变了原有图窗或图形默认值。',n)
        blocks{n} = [titles{n}{1} newline output];
    end
    header = sprintf(['8.6　标注与导出\nMATLAB R%s (%s)\n\n' ...
        '在独立函数工作区中逐段执行 labels86.m，记录原始回显。'], ...
        version('-release'),computer('arch'));
    logText = [header newline newline strjoin(blocks,[newline newline]) newline];
    if strcmp(mode,'write-logs')
        target = fullfile(base,'..','assets','labels86.txt');
        file = fopen(target,'w','n','UTF-8');
        assert(file~=-1,'无法打开日志文件。')
        closeLog = onCleanup(@() fclose(file));
        fprintf(file,'%s',logText);
    end
    fprintf('LABELS86_OK sections=%d\n',numel(titles))
end

function text = reference(values)
    rows = cell(size(values));
    for k = 1:numel(values)
        rows{k} = evalc('disp(values{k})');
    end
    text = regexprep([rows{:}],'[\r\n]+$','');
end

function expected = predictions()
    ms = {[0 800],[0 200 400 600 800],[0 200 600]};
    full = {[1920 1080]};
    expected = {
        {'电压 (V)','电容 (mF)',[6 6]}
        ms
        ms
        {[0 0.8],[0 0.2 0.4 0.6 0.8],[0 0.2 0.6]}
        {'manual','auto auto','auto'}
        {'data',[200 3 0]}
        {[200 5]}
        {[3 600 7]}
        {[0.5 400 5],false}
        {[0 0.2 0.6],[0.4 0.6]}
        full
        {[8 4.5]*120}
        {[8 4.5]*240}
        full
        full
        {[0 1],[1 3 7]}
        {[1 8]}
        {[7 8]}
        {[2 1 5],[3 3 6]}
        full
        full
        full
        {[3 6]}
    };
end

function checkObjects(n,p)
    a = p.Axes;
    assert(numel(a)==1+ismember(n,[14 15 20:23]))
    assert(p.Opened==ismember(n,[16:18 23]) && p.Reused==(n==17))
    assert(~isempty(p.ReopenedAxes)==ismember(n,[17 18]) && ~isempty(p.NewAxes)==(n==18))
    if ismember(n,[11:15 20:22])
        checkPixels(n,p.Pixels)
        assert(all(arrayfun(@(ax) ax.Lines.LineWidth==2,a)))
    else
        assert(isempty(p.Pixels))
    end
    if n==1
        h = a.Contour;
        assert(strcmp(a.XLabel,'电压 (V)') && strcmp(a.YLabel,'电容 (mF)') && ...
            strcmp(a.Title,'电荷量 6 mC') && isequal(h.LevelList,6))
        assert(isequal(h.XData,[1 2 4 6]) && isequal(h.YData,[1 2 3]) && ...
            isequal(h.ZData,[1 2 4 6; 2 4 8 12; 3 6 12 18]))
        xy = h.ContourMatrix(:,2:end);
        assert(any(all(xy==[6;1])) && any(all(xy==[2;3])))
        return
    end
    if n<=10
        checkLabels(n,a)
        return
    end
    assert(all(strcmp({a.XLabel},'时间 (s)')))
    if ismember(n,[14 15 23])
        assert(isequal({a.YLabel},{'甲 (mA)','乙 (mA)'}))
    else
        assert(all(strcmp({a.YLabel},'电流 (mA)')))
    end
    x = [0 2 6]; y = [1 3 7];
    switch n
        case {11,12,13}
            checkLine(a,x,y,'A')
            assert(a.FontSize==16)
            if n==11
                assert(isequal(a.Legend,{'甲路'}) && strcmp(a.LegendLocation,'northwest'))
            end
        case {14,15}
            checkLine(a(1),x,y,'A')
            checkLine(a(2),x,[7 2 4],'B')
            assert(all([a.FontSize]==15))
        case {16,17,18}
            checkLine(p.OriginalAxes,x,y,'A')
            assert(strcmp(a.Lines.Tag,'A'))
            if n==16
                checkLine(a,x,y,'A')
            else
                checkLine(a,x,[1 3 8],'A')
                if n==17
                    checkLine(p.ReopenedAxes,x,[1 3 8],'A')
                else
                    checkLine(p.ReopenedAxes,x,y,'A')
                    checkLine(p.NewAxes,x,[1 3 8],'A')
                end
            end
        case 19
            checkLine(a,[0 1 3 4],[2 5 6 4],'A')
            assert(isequal(a.YLim,[0 8]) && a.YLines.Value==5)
        case {20,21,22,23}
            x = [0 1 4];
            checkLine(a(1),x,[5 2 3],'A')
            if n==23
                checkLine(p.OriginalAxes(1),x,[5 2 3],'A')
                checkLine(p.OriginalAxes(2),x,[2 7 3],'B')
                checkLine(a(2),x,[2 7 6],'B')
                assert(strcmp(a(1).Lines.Tag,'A') && strcmp(a(2).Lines.Tag,'B'))
            else
                checkLine(a(2),x,[2 7 3],'B')
                assert(isequal({a.Title},{'甲路','乙路'}) && all([a.FontSize]==14))
            end
    end
end

function checkLine(a,x,y,id)
    h = a.Lines;
    assert(isscalar(h) && isequal(h.XData,x) && isequal(h.YData,y))
    if id=='A'
        assert(isequal(h.Color,[0 0 1]) && strcmp(h.Marker,'o'))
    else
        assert(isequal(h.Color,[1 0 0]) && strcmp(h.Marker,'square'))
    end
end

function checkLabels(n,a)
    assert(strcmp(a.YLabel,'电流 (mA)'))
    if n==4 || n==10
        checkLine(a,[0 0.2 0.6],[1 3 7],'A')
        assert(isequal(a.XLim,[0 0.8]))
    else
        checkLine(a,[0 200 600],[1 3 7],'A')
        if n~=5
            assert(isequal(a.XLim,[0 800]))
        end
    end
    if ismember(n,[3 4 10])
        assert(strcmp(a.XLabel,'时间 (s)'))
    else
        assert(strcmp(a.XLabel,'时间 (ms)'))
    end
    assert(~isempty(a.Text)==ismember(n,[6 8 9 10]))
    assert(~isempty(a.XLines)==ismember(n,[7 9 10]) && ~isempty(a.YLines)==(n>=7))
    if n>=6
        assert(isequal(a.YLim,[0 9]))
    end
    if n>=7
        assert(a.YLines.Value==5 && strcmp(a.YLines.LineStyle,'--'))
    end
    switch n
        case 2
            assert(isequal(a.YLim,[0 8]) && isequal(a.YTick,0:2:8) && isequal(a.XTick,0:200:800))
        case 3
            assert(isequal(a.XTick,0:200:800) && strcmp(a.XTickLabelMode,'manual') && ...
                isequal(a.XTickLabel(:),{'0';'0.2';'0.4';'0.6';'0.8'}))
        case 4
            assert(max(abs(a.XTick-[0 0.2 0.4 0.6 0.8]))<eps && strcmp(a.XTickLabelMode,'auto'))
        case 5
            assert(all(strcmp({a.XLimMode,a.XTickMode,a.XTickLabelMode},'auto')))
        case 6
            checkText(a.Text,[200 3 0],'3 mA')
            assert(strcmp(a.Text.VerticalAlignment,'top'))
        case 7
            assert(a.XLines.Value==200 && strcmp(a.XLines.Label,'200 ms') && strcmp(a.YLines.Label,'5 mA'))
        case 8
            checkText(a.Text,[600 7 0],'首笔超限')
            assert(strcmp(a.Text.HorizontalAlignment,'right'))
        case 9
            checkText(a.Text,[400 5 0],'估计')
            assert(a.XLines.Value==400 && ~any(a.Lines.XData==400))
        case 10
            checkText(a.Text,[0.6 7 0],'实测')
            assert(abs(a.XLines.Value-0.4)<eps)
    end
end

function checkText(t,position,label)
    assert(strcmp(t.Units,'data') && isequal(t.Position,position) && strcmp(strtrim(t.String),label))
end

function checkPixels(n,img)
    % 同为 1920×1080 也可能选错对象。找出蓝色甲路和红色乙路的实际像素。
    shape = [1080 1920 3];
    if n==12
        shape = [540 960 3];
    end
    assert(isa(img,'uint8') && isequal(size(img),shape),'清单 %d 的导出尺寸不对。',n)
    blue = img(:,:,1)<60 & img(:,:,2)<60 & img(:,:,3)>200;
    red = img(:,:,1)>200 & img(:,:,2)<60 & img(:,:,3)<60;
    assert((nnz(blue)>100)==ismember(n,[11:13 15 20 22]) && ...
        (nnz(red)>100)==ismember(n,[14 15 21 22]),'清单 %d 的导出范围不对。',n)
    if n==15 || n==22
        [rowsA,colsA] = find(blue);
        [rowsB,colsB] = find(red);
        if n==15
            assert(max(rowsA)<min(rowsB),'甲路应在乙路上方。')
        else
            assert(max(colsA)<min(colsB),'甲路应在乙路左侧。')
        end
    end
end
