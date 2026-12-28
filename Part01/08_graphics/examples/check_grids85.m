function logText = check_grids85(mode)
% 逐段核对 8.5 的回显、坐标表、原曲面和等高线记录。
% check_grids85('write-logs') 通过后更新随书日志。
% SPDX-License-Identifier: Apache-2.0
    if nargin < 1
        mode = 'check';
    end
    assert(any(strcmp(mode,{'check','write-logs'})),'请选择 check 或 write-logs。')
    base = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(base,'grids85.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    titles = regexp(source,'(?m)^%% (【\d+】[^\n]+)','tokens');
    % 手算的功率表，行依次为 4、8、16 欧姆，列依次为 2、4、6、8 伏。
    watts = [1 4 9 16; 0.5 2 4.5 8; 0.25 1 2.25 4];
    expected = predictions(watts);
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
        preview = grids_case(n,'preview');
        [code,output,p] = grids_case(n);
        assert(strcmp(preview,code) && contains(source,code), ...
            '清单 %d 的预览与实际执行代码不一致。',n)
        checkPanel(n,p,watts)
        values = expected{n};
        % 两段记录可能交换顺序，按本次第一段的点数核对回显。
        if n==14 && p.ContourMatrix(2,1)==5
            values = {[1 2 5 1 5],[7 2 3 7 7]};
        end
        assert(strcmp(output,reference(values)),'清单 %d 的回显不符。',n)
        assert(isequal(windows,findall(groot,'Type','figure')) && ...
            isequal(previous,get(groot,'CurrentFigure')) && ...
            isequaln(defaults,get(groot,'default')), ...
            '清单 %d 改变了原有图窗或图形默认值。',n)
        blocks{n} = [titles{n}{1} newline output];
    end
    header = sprintf(['8.5　网格、曲面和等高线\nMATLAB R%s (%s)\n\n' ...
        '在独立函数工作区中逐段执行 grids85.m，记录原始回显。'], ...
        version('-release'),computer('arch'));
    logText = [header newline newline strjoin(blocks,[newline newline]) newline];
    if strcmp(mode,'write-logs')
        target = fullfile(base,'..','assets','grids85.txt');
        file = fopen(target,'w','n','UTF-8');
        assert(file~=-1,'无法打开日志文件。')
        closeLog = onCleanup(@() fclose(file));
        fprintf(file,'%s',logText);
    end
    fprintf('GRIDS85_OK sections=%d\n',numel(titles))
end

function text = reference(values)
    rows = cell(size(values));
    for k = 1:numel(values)
        rows{k} = evalc('disp(values{k})');
    end
    text = regexprep([rows{:}],'[\r\n]+$','');
end

function expected = predictions(watts)
    expected = {
        {[2 3],[7 5 32]}
        {[3 4],[2 4 6 8],[4 8 16],[6 8]}
        {[3 3],[5 2],[2 5]}
        {[1 2 2.25],watts(:,1:3)}
        {watts,[6 8 4.5]}
        {'surface','flat',[6 8 4.5]}
        {'surface','flat',[6 8 4.5]}
        {[1 4],[1 3],[3 4],[6 8 4.5]}
        {1:4,1:3,[3 2 4.5]}
        {8,[2 16]}
        {[5.5 10.75],[2 8]}
        {[2 4 6],[4 4]}
        {[4;5],[5.6 3.92]}
        {[1 2 3 7 7],[5 2 5 1 5]}
        {16,20,true}
        {[2 4],[4 4]}
        {[3 3],[3 3],[1 4.5 4.5]}
        {[3 4],6,[6 6],false}
    };
end

function checkPanel(n,p,watts)
    x = [2 4 6 8]; y = [4 8 16]; z = watts;
    switch n
        case 1
            x = [0 3 7]; y = [0 5]; z = [21 23 26; 25 28 32];
        case 2
            z = [];
        case 3
            x = [0 2 5]; y = x; z = [];
        case {4,17}
            x = x(1:3); z = watts(:,1:3);
        case {9,16}
            x = 1:4; y = 1:3;
        case 14
            x = [0 3 6 9]; y = [0 3 6]; z = [0 0 0 6; 0 6 0 6; 0 0 0 6];
        case 18
            x = [1 2 4 6]; y = [1 2 3]; z = [1 2 4 6; 2 4 8 12; 3 6 12 18];
    end
    % 坐标矩阵、显式向量、默认下标在原图形对象里保存的形状不同。
    X = x; Y = y;
    if n<=7 || n==10
        X = repmat(x,numel(y),1);
        Y = repmat(y.',1,numel(x));
    elseif n==9
        Y = y.';
    end
    assert(isequal(p.XData,X) && isequal(p.YData,Y) && isequal(p.ZData,z), ...
        '清单 %d 的坐标、形状或数据不符。',n)
    if n<=5
        assert(strcmp(p.Type,'table'))
        return
    end
    assert(p.XLim(1)<=x(1) && p.XLim(2)>=x(end) && ...
        p.YLim(1)<=y(1) && p.YLim(2)>=y(end), ...
        '清单 %d 的坐标轴未覆盖完整网格。',n)
    if ismember(n,[6:9 17])
        assert(strcmp(p.Type,'surface') && isequal(p.CData,z))
        assert(p.ZLim(1)<=min(z(:)) && p.ZLim(2)>=max(z(:)), ...
            '清单 %d 的曲面高度超出了可见范围。',n)
        if n==6
            assert(strcmp(p.EdgeColor,'flat') && isnumeric(p.FaceColor))
        else
            assert(strcmp(p.FaceColor,'flat') && isnumeric(p.EdgeColor))
        end
    else
        checkContour(n,p,x,y,z)
    end
end

function checkContour(n,p,x,y,z)
    assert(strcmp(p.Type,'contour'))
    switch n
        case 10
            levels = 2:2:16;
        case 11
            levels = [5.5 10.75];
        case 12
            levels = [2 4 6];
        case {13,16}
            levels = 4;
        case 14
            levels = 2;
        case 15
            levels = 20;
        case 18
            levels = 6;
    end
    M = p.ContourMatrix;
    assert(isequal(p.LevelList,levels),'清单 %d 的等高线高度不符。',n)
    if n==15
        assert(isempty(M),'高度 20 超过表中最大值，不能产生线段。')
        return
    end
    if n==14
        % 一条开线和一条闭合线。返回的先后与闭合线的起点均可改变。
        assert(isequal(size(M),[2 10]))
        k = 1;
        for j = 1:2
            count = M(2,k);
            assert(M(1,k)==2 && ismember(count,[3 5]))
            points = M(:,k+1:k+count);
            if count==3
                assert(all(points(1,:)==7) && isequal(sort(points(2,:)),y))
            else
                assert(isequal(points(:,1),points(:,end)))
                assert(isequal(sortrows(points(:,1:4).'),[1 3; 3 1; 3 5; 5 3]))
            end
            k = k+count+1;
        end
        assert(k==11)
        return
    end
    % 其余各例每个高度只有一段。用网格上的插值核对顶点，不能直接代回功率公式。
    assert(size(M,1)==2)
    heights = zeros(size(levels));
    k = 1;
    for j = 1:numel(levels)
        assert(k<=size(M,2))
        heights(j) = M(1,k);
        count = M(2,k);
        assert(count>=2 && count==fix(count) && k+count<=size(M,2))
        points = M(:,k+1:k+count);
        u = points(1,:); v = points(2,:);
        assert(all(ismember(u,x) | ismember(v,y)))
        % 每条边只插值一次，留出坐标舍入及乘加的末位误差。
        assert(all(abs(interp2(x,y,z,u,v)-heights(j))<=32*eps(max(z(:)))), ...
            '清单 %d 的等高线顶点与高度不符。',n)
        k = k+count+1;
    end
    assert(k==size(M,2)+1 && isequal(sort(heights),levels))
end
