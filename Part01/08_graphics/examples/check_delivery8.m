function logText = check_delivery8()
% 第 8 章末两幅读图题和双图交付。逐节复算 readings8.m，整份复算 delivery8.m。
% SPDX-License-Identifier: Apache-2.0
    base = fileparts(mfilename('fullpath'));
    pages = fileread(fullfile(base,'readings8.m'),'Encoding','UTF-8');
    parts = regexp(pages,'(?m)^%% 【\d+】[^\n]*\n','split');
    assert(numel(parts)==3 && isempty(parts{1}),'请核对读图题的两个分节。')
    programs = {parts{2},parts{3},fileread(fullfile(base,'delivery8.m'),'Encoding','UTF-8')};
    labels = {'【读图一】','【读图二】','【双图】'};
    previous = get(groot,'CurrentFigure');
    defaults = get(groot,'default');
    fmt = format;
    restoreState = onCleanup(@() restore(previous,defaults,fmt));
    format short
    format compact
    blocks = cell(1,3);
    for n = 1:3
        text = runProgram(programs{n},n);
        blocks{n} = [labels{n} newline text];
    end
    header = sprintf('第 8 章　读图与双图导出\nMATLAB R%s (%s)',version('-release'),computer('arch'));
    logText = [header newline newline strjoin(blocks,[newline newline]) newline];
    disp('DELIVERY8_OK')
end

function reply = runProgram(code,n)
    % 两轮双图都会覆盖变量 f。给本轮新图窗单独的标签，退出时清理这组图窗。
    tag = tempname;
    set(groot,'DefaultFigureVisible','off','DefaultFigureTag',tag)
    clean = onCleanup(@() delete(findall(groot,'Type','figure','Tag',tag)));
    pic = ''; png1 = ''; png2 = ''; f = []; M = [];
    existing = dir(fullfile(tempdir,'*.png'));
    try
        reply = regexprep(evalc(code),'[\r\n]+$','');
        windows = findall(groot,'Type','figure','Tag',tag);
        assert(numel(windows)==1+(n==3) && any(windows==f),'请检查本次生成的图窗。')
        if n<3
            expected = checkReading(f,n,M,pic);
        else
            first = windows(windows~=f);
            assert(~strcmp(png1,png2),'两幅双图须保存在不同的文件中。')
            checkPair(first,1,png1)
            checkPair(f,2,png2)
            expected = {1,[1 42 2 6],[1 43 3 8],[2 44 6 2.4],[2 42 2 7],[1920 1080], ...
                        2,[1 43 3 7.25],[1 42 2 8],[2 44 6 2.4],[2 42 2 7],[1920 1080]};
        end
        rows = cell(size(expected));
        for k = 1:numel(expected)
            rows{k} = evalc('disp(expected{k})');
        end
        assert(strcmp(reply,regexprep([rows{:}],'[\r\n]+$','')),'第 %d 组回显不符。',n)
    catch problem
        removeFiles({pic,png1,png2},existing)
        rethrow(problem)
    end
    removeFiles({pic,png1,png2},existing)
end

function expected = checkReading(f,n,M,pic)
    ax = findall(f,'Type','axes');
    assert(isscalar(ax) && isscalar(ax.Children) && ax.FontSize==16 && ...
        strcmp(ax.XGrid,'on') && strcmp(ax.YGrid,'on'))
    h = ax.Children;
    if n==1
        assert(strcmp(ax.XLabel.String,'时间 (ms)') && strcmp(ax.YLabel.String,'电流 (mA)'))
        assert(isequal(ax.XLim,[0 6]) && isequal(ax.YLim,[0 10]) && ...
            isequal(ax.XTick,0:6) && isequal(ax.YTick,0:2:10))
        checkCurrent(h,[0 2 5],[4 6 8])
        expected = {[1920 1080]};
    else
        assert(strcmp(ax.XLabel.String,'电压 (V)') && strcmp(ax.YLabel.String,'电容 (mF)') && ...
            strcmp(ax.Title.String,'电荷量等高线 (4 mC)'))
        assert(isequal(ax.XTick,1:7) && isequal(ax.YTick,1:0.25:2))
        Z = [1 5 7;2 10 14];
        assert(strcmp(h.Type,'contour') && h.LineWidth==2 && isequal(h.LevelList,4) && ...
            isequal(h.XData,[1 5 7]) && isequal(h.YData,[1 2]) && isequal(h.ZData,Z))
        % 第一列给出级别和顶点数，后两列允许反向排列。中点代回模型为 4.5 mC。
        assert(isequal(M,h.ContourMatrix) && isequal(M(:,1),[4;2]) && ...
            isequal(sortrows(M(:,2:end).'),[2 2;4 1]) && prod(mean(M(:,2:end),2))==4.5)
        expected = {Z,M,[4 4.5]};
    end
    checkImage(pic,ax)
end

function checkPair(f,trial,path)
    tl = findall(f,'Type','tiledlayout');
    axesList = findall(f,'Type','axes');
    assert(isscalar(tl) && isequal(tl.GridSize,[2 1]) && numel(axesList)==2)
    t = [0 2 3 6 8];
    A = [2 NaN 8 5 9;2 8 NaN 5 9];
    data = [A(trial,:);5 7 0 NaN 4];
    gaps = [2 3]; estimates = [6 7.25];
    missing = [gaps(trial) 4]; z = [estimates(trial) 2.4];
    first = [4-trial 2]; names = {'甲路','乙路'};
    for ax = axesList(:).'
        r = ax.Layout.Tile;
        assert(ax.Parent==tl && isequal(ax.XLim,[-1 9]) && isequal(ax.YLim,[-1 11]) && ...
            isequal(ax.XTick,t) && ax.FontSize==14 && strcmp(ax.XLabel.String,'时间 (ms)') && ...
            strcmp(ax.YLabel.String,'电流 (mA)'))
        lines = flipud(findobj(ax,'Type','line'));
        assert(numel(lines)==2 && isequal(ax.Legend.String,{'观测','估计'}) && ...
            isequal({lines.DisplayName},ax.Legend.String) && strcmp(ax.Legend.Location,'eastoutside'))
        checkCurrent(lines(1),t,data(r,:))
        point = lines(2);
        assert(isequal(point.XData,t(missing(r))) && isscalar(point.YData) && ...
            abs(point.YData-z(r))<=4*eps(z(r)) && strcmp(point.Marker,'diamond') && ...
            strcmp(point.LineStyle,'none') && isequal(point.Color,[1 0 0]), ...
            '第 %d 幅双图第 %d 格的估计标记不符。',trial,r)
        limit = findobj(ax,'Type','constantline');
        assert(isscalar(limit) && strcmp(limit.InterceptAxis,'y') && ...
            limit.Value==5 && strcmp(limit.LineStyle,'--') && isequal(limit.Color,[0 0 0]))
        k = first(r);
        label = findobj(ax.Children,'flat','Type','text');
        assert(strcmp(ax.Title.String,sprintf('%s 首笔越限为第 %d 帧',names{r},40+k)) && ...
            isscalar(label) && strcmp(strtrim(label.String),'首报') && strcmp(label.Units,'data') && ...
            isequal(label.Position,[t(k) data(r,k) 0]) && strcmp(label.VerticalAlignment,'bottom'), ...
            '第 %d 幅双图第 %d 格的首报帧或标注位置不符。',trial,r)
    end
    checkImage(path,tl)
end

function checkCurrent(h,x,y)
    assert(strcmp(h.Type,'line') && isequal(h.XData,x) && isequaln(h.YData,y) && ...
        strcmp(h.LineStyle,'-') && strcmp(h.Marker,'o') && h.LineWidth==2 && ...
        isequal(h.Color,[0 0 1]),'请核对原始观测的坐标、缺测位置和样式。')
end

function checkImage(path,target)
    % 尺寸正确仍可能导错对象。用已核对的轴或整组布局独立导出再比较像素。
    image = imread(path);
    assert(isa(image,'uint8') && isequal(size(image),[1080 1920 3]))
    reference = [tempname '.png'];
    remove = onCleanup(@() removeFiles({reference},[]));
    exportgraphics(target,reference,Units='pixels',Width=1920,Height=1080)
    assert(isequal(image,imread(reference)),'导出的 PNG 与指定轴或布局不一致。')
end

function removeFiles(files,existing)
    for k = 1:numel(files)
        path = files{k};
        if isempty(path) || ~isfile(path), continue, end
        [folder,name,ext] = fileparts(path);
        if strcmp(folder,fileparts(tempname)) && strcmp(ext,'.png') && ...
                (isempty(existing) || ~any(strcmpi([name ext],{existing.name})))
            delete(path)
        end
    end
end

function restore(previous,defaults,fmt)
    format(fmt)
    for key = {'defaultFigureVisible','defaultFigureTag'}
        name = key{1};
        value = 'remove';
        if isfield(defaults,name), value = defaults.(name); end
        set(groot,name,value)
    end
    if isempty(previous) || isgraphics(previous,'figure')
        set(groot,'CurrentFigure',previous)
    end
end
