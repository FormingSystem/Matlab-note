function logText = check_graph105(folder)
% 逐节和整份运行，核对图线、坐标轴与回显。指定新目录时导出八张图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
        [ok,msg,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',msg)
    end
    restore = domain901_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'graph105.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==9)
    logText = sprintf('第二篇 1.5　反函数与对数函数\nMATLAB R%s，graph105.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,8);
    for j = 1:8
        lines = splitlines(strtrim(parts{j+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',j)))
        outputs{j} = replay(strjoin(lines(2:end),newline),j,folder);
        checkOutput(outputs{j},j)
        logText = [logText newline lines{1} newline outputs{j} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:8,''),strjoin(outputs,newline)))
    fprintf('GRAPH105_OK sections=8\n')
end

function out = replay(source,sections,folder)
    entry = findall(groot,'Type','figure');
    previous = get(groot,'DefaultFigureVisible');
    restore = onCleanup(@() finish(entry,previous));
    set(groot,'DefaultFigureVisible','off')
    out = run_record_block(source);
    created = setdiff(findall(groot,'Type','figure'),entry);
    assert(numel(created)==numel(sections))
    [~,order] = sort([created.Number]);
    for i = 1:numel(sections)
        fig = created(order(i));
        n = sections(i);
        panels = findall(fig,'Type','axes');
        assert(numel(panels)==1+ismember(n,[1 3 6]))
        assert(numel(findall(fig,'Type','legend'))==numel(panels))
        [~,index] = sort(arrayfun(@(ax) ax.Position(1),panels));
        for j = 1:numel(panels)
            ax = panels(index(j));
            checkAxes(ax,n)
            checkPanel(ax,n,j)
        end
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph105_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkAxes(ax,n)
    assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    assert(strcmp(ax.XDir,'normal') && strcmp(ax.YDir,'normal'))
    assert(strcmp(ax.XLabel.String,'x') && strcmp(ax.YLabel.String,'y'))
    assert(ax.XLabel.Rotation==0 && ax.YLabel.Rotation==0)
    arrowX = findall(ax,'Tag','xArrow');
    arrowY = findall(ax,'Tag','yArrow');
    assert(isscalar(arrowX) && isscalar(arrowY) && isscalar(findall(ax,'Tag','origin')))
    assert(arrowX.XData(end)>ax.XLim(2) && arrowX.YData(end)==0)
    assert(arrowY.YData(end)>ax.YLim(2) && arrowY.XData(end)==0)
    if ismember(n,[2 3 7])
        assert(strcmp(ax.DataAspectRatioMode,'manual') && isequal(ax.DataAspectRatio,[1 1 1]))
        assert(isequal(ax.XLim,ax.YLim) && isequal(ax.XTick,ax.YTick))
    end
end

function checkPanel(ax,n,j)
    % 按画线顺序查原对象。每条数据线及其标记都应在显示范围内。
    h = flipud(findall(ax,'Type','line'));
    counts = [3 5 3 4 5 2 5 3];
    assert(numel(h)==counts(n))
    for line = h(:).'
        assert(all(line.XData>=ax.XLim(1) & line.XData<=ax.XLim(2)))
        assert(all(line.YData>=ax.YLim(1) & line.YData<=ax.YLim(2)))
    end
    switch n
        case 1
            x = -1.5:0.01:1.5;
            if j==1
                checkLine(h(1),x,x.*x.*x,'-')
                checkPoints(h(3),1,1)
            else
                checkLine(h(1),x,x.*x,'-')
                checkPoints(h(3),[-1 1],[1 1])
            end
            checkLine(h(2),[-1.5 1.5],[1 1],'--')
            assert(isequal(x(h(1).YData==1),h(3).XData))
        case 2
            x = -2:0.001:2;
            checkLine(h(1),x,sqrt(x+2),'-')
            checkReflection(h,[-2.4 2.4])
            u = h(2).XData;
            assert(all(u>=0) && u(1)==0 && u(end)==2)
            checkLine(h(2),u,u.^2-2,'-')
            checkPoints(h(4),-1,1)
            checkPoints(h(5),1,-1)
        case 3
            assert(isequal(ax.XLim,[-2.4 4.6]) && isequal(ax.XTick,-2:2:4))
            x = -2:0.01:2;
            signs = [1 -1];
            direction = signs(j);
            checkLine(h(1),x,2.^(direction*x),'-')
            checkReflection(h,[-2.2 4.2])
            u = h(2).XData;
            assert(all(u>0) && all(direction*diff(u)>0))
            checkLine(h(2),u,direction*log2(u),'-')
        case 4
            x = 1/16:1/128:8;
            checkLine(h(1),x,log(x)/log(2),'-')
            checkLine(h(2),x,log(x)/log(10),'--')
            checkLine(h(3),x,log(x)/log(0.5),'-.')
            checkPoints(h(4),1,0)
            for k = 1:3
                assert(isequal(x(h(k).YData==0),1))
            end
        case 5
            x = 0.05:0.01:6;
            u = x+1;
            checkLine(h(1),x,log(x),'-')
            checkLine(h(2),u,log(u-1)+1,'-')
            checkLine(h(3),[1 1],[-3.3 3.4],'--')
            assert(all(h(2).XData>1))
            checkPoints(h(4),1,0)
            checkPoints(h(5),2,1)
        case 6
            right = [4 100];
            x = 1:0.01:right(j);
            checkLine(h(1),x,log(x),'-')
            checkLine(h(2),x,x.^0.5,'-')
            assert(all(h(1).YData<h(2).YData))
        case 7
            x = linspace(-pi/2,pi/2,601);
            checkLine(h(1),x,sin(x),'-')
            checkReflection(h,[-1.8 1.8])
            u = h(2).XData;
            assert(all(abs(u)<=1) && all(diff(u)>0))
            checkLine(h(2),u,asin(u),'-')
            checkPoints(h(4),[-pi/2 pi/2],[-1 1])
            checkPoints(h(5),[-1 1],[-pi/2 pi/2])
        case 8
            x = -8:0.01:8;
            checkLine(h(1),x,atan2(x,ones(size(x))),'-')
            checkLine(h(2),[-8 8],[pi/2 pi/2],'--')
            checkLine(h(3),[-8 8],[-pi/2 -pi/2],'--')
            assert(all(diff(h(1).YData)>0) && all(abs(h(1).YData)<pi/2))
    end
end

function checkReflection(h,range)
    checkLine(h(2),h(1).YData,h(1).XData,'-')
    checkLine(h(3),range,range,'--')
end

function checkPoints(h,x,y)
    checkLine(h,x,y,'none')
    assert(strcmp(h.Marker,'o') && isnumeric(h.MarkerFaceColor))
    assert(~isequal(h.MarkerFaceColor,[1 1 1]))
end

function checkLine(h,x,y,style)
    assert(isequal(h.XData,x) && isequal(size(h.YData),size(y)))
    assert(all(abs(h.YData-y)<1e-12) && strcmp(h.LineStyle,style))
end

function checkOutput(out,n)
    % 需舍入的数至少显示四位小数。只显示一至两位小数的各列都能精确表示。
    switch n
        case 1
            expected = [-1 0 1;-1 0 1;1 0 1];
        case 2
            expected = [-2 -1 0 2;0 1 sqrt(2) 2;0 1 sqrt(2) 2;-2 -1 0 2];
        case 3
            q = repmat(-2:2,1,2);
            v = [0.25 0.5 1 2 4 4 2 1 0.5 0.25];
            expected = [repelem([2 0.5],5);q;v;v;q];
        case 4
            k = -2:3;
            expected = [2.^k;k;k*log10(2);-k];
        case 5
            q = [0.25 1 2 4 6];
            expected = [q;log(q);q+1;log(q)+1];
        case 6
            q = [1 4 10 100];
            expected = [q;log(q);1 2 sqrt(10) 10];
        case 7
            q = [-3 -1 0 1 3]*pi/6;
            expected = [q;(-2:2)/2;q];
        case 8
            a = atan(1/8);
            expected = [-8 -1 0 1 8;a-pi/2 -pi/4 0 pi/4 pi/2-a;a pi/4 pi/2 pi/4 a];
    end
    rows = splitlines(out);
    assert(numel(rows)==size(expected,2))
    for i = 1:numel(rows)
        values = sscanf(rows{i},'%f');
        assert(numel(values)==size(expected,1) && all(abs(values-expected(:,i))<5.01e-5))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
