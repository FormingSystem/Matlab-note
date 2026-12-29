function logText = check_graph201(folder)
% 逐节和整份运行，复查坐标、曲线、标记、图例和回显。指定新目录时导出八张图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
        [ok,msg,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',msg)
    end
    restore = limits902_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'graph201.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==9)
    logText = sprintf('第二篇 2.1　切线问题与速度问题\nMATLAB R%s，graph201.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,8);
    for n = 1:8
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:8,''),strjoin(outputs,newline)))
    fprintf('GRAPH201_OK sections=8\n')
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
        ax = findall(fig,'Type','axes');
        assert(numel(ax)==1+(n==8))
        for k = 1:numel(ax)
            checkAxes(ax(k),n)
        end
        if n==8
            checkZoom(ax)
        else
            checkPanel(ax,n)
        end
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph201_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkAxes(ax,n)
    assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    assert(strcmp(ax.XDir,'normal') && strcmp(ax.YDir,'normal'))
    xNames = ["x" "t (s)" "t (ms)" "t (s)" "t (min)" "x" "t (s)" "h"];
    yNames = ["y" "U (V)" "Q (μC)" "s (m)" "V (L)" "y" "s (m)" "f(1+h)"];
    assert(strcmp(ax.XLabel.String,xNames(n)) && strcmp(ax.YLabel.String,yNames(n)))
    assert(ax.XLabel.Rotation==0 && ax.YLabel.Rotation==0)
    arrowX = findall(ax,'Tag','xArrow');
    arrowY = findall(ax,'Tag','yArrow');
    assert(isscalar(arrowX) && isscalar(arrowY))
    assert(arrowX.XData(end)>ax.XLim(2) && arrowX.YData(end)==0)
    assert(arrowY.YData(end)>ax.YLim(2) && arrowY.XData(end)==0)
    assert(isscalar(findall(ax,'Type','text','String','0')))
end

function checkPanel(ax,n)
    h = flipud(findall(ax,'Type','line'));
    counts = [6 5 4 4 3 6 3];
    assert(numel(h)==counts(n))
    switch n
        case 1
            x = 0:0.01:3.5;
            checkLine(h(1),x,1+x.*x,'-','none')
            checkSlope(h(2),[0.6 3],2,5,3,'--')
            checkSlope(h(3),[1.1 3.2],2,5,5,'-.')
            checkSlope(h(4),[1.1 3.2],2,5,4,'-')
            checkLine(h(5),[1 3],[2 10],'none','o')
            checkLine(h(6),2,5,'none','diamond')
            checkLegend(ax,h(1:4),["抛物线" "左割线，斜率 3" "右割线，斜率 5" "切线，斜率 4"])
        case 2
            t = 0:0.01:6;
            checkLine(h(1),t,6./exp(t/3),'-','none')
            checkLine(h(2),[0 6],[6 6/exp(2)],'--','none')
            % 用另一种写法计算两侧差商的均值，再与模型的导数值核对。
            estimate = -6*sinh(0.001/3)/exp(1)/0.001;
            assert(abs(estimate+2/exp(1))<2e-8)
            checkSlope(h(3),[1 5],3,6/exp(1),estimate,'-.')
            checkLine(h(4),[0 6],[6 6/exp(2)],'none','o')
            checkLine(h(5),3,6/exp(1),'none','diamond')
            checkLegend(ax,h(1:3),["放电曲线" "六秒割线" "过 P 的估计线"])
        case 3
            checkSlope(h(1),[0.6 3.5],2,6,-2,'-')
            checkLine(h(2),[1 1 3],[8 4 4],'--','none')
            checkReadings(h(4),h(3),0:4,[12 8.4 6 4.4 3.2],[1 3],[8 4])
            for j = 1:2
                point = [h(3).XData(j) h(3).YData(j)];
                label = findall(ax,'Type','text','String',sprintf('(%g, %g)',point));
                assert(isscalar(label) && strcmp(label.HorizontalAlignment,'right'))
                gap = point-label.Position(1:2);
                assert(all(gap>0) && all(gap<[0.1 0.7]))
            end
            checkLegend(ax,h([4 1 2 3]),["模拟读数" "估计线" "读图辅助线" "线上取点"])
        case 4
            t = 0:0.01:3;
            checkLine(h(1),t,9.8*t.*t/2,'-','none')
            checkSlope(h(2),[1.2 3],2,19.6,24.5,'--')
            checkSlope(h(3),[1.2 3],2,19.6,19.6,'-.')
            checkLine(h(4),[2 3],[19.6 44.1],'none','o')
            checkLegend(ax,h(1:3),["下落距离" "割线，24.5 m/s" "切线，19.6 m/s"])
        case 5
            checkSlope(h(1),[1 7],4,42,-9.5,'-')
            checkReadings(h(2),h(3),0:2:10,[90 64 42 26 14 6],[2 6],[61 23])
            checkLegend(ax,h([2 1 3]),["模拟读数" "估计线" "线上取点"])
        case 6
            x = 0:0.005:2;
            checkLine(h(1),x,-sin(pi*(x-1)/2),'-','none')
            checkSlope(h(2),[0.1 1.9],1,0,-sqrt(2),'--')
            checkSlope(h(3),[0.1 1.9],1,0,-4*sin(3*pi/8)/3,'-.')
            % 两侧间隔 1e-5，检查数值估计与理论斜率的偏差。
            checkSlope(h(4),[0.1 1.9],1,0,-pi/2,'-',1e-9)
            checkLine(h(5),[0.5 1.75],[sqrt(2)/2 -sin(3*pi/8)],'none','o')
            checkLine(h(6),1,0,'none','diamond')
            checkLegend(ax,h(1:4),["余弦曲线" "左割线" "右割线" "估计切线"])
        case 7
            checkSlope(h(1),[1 5],3,9,5.5,'-')
            checkReadings(h(2),h(3),0:6,[0 1 4 9 15 22 32],[1 5],[-2 20])
            checkLegend(ax,h([2 1 3]),["模拟位置" "估计线" "线上取点"])
    end
end

function checkReadings(points,squares,t,y,u,v)
    checkLine(points,t,y,'none','o')
    checkLine(squares,u,v,'none','square')
    assert(isequal(points.MarkerFaceColor,points.Color))
    assert(isequal(squares.MarkerFaceColor,[1 1 1]))
    % 蓝点和方框同一时刻，纵坐标却不同，不能把线上取点误作原记录。
    assert(all(y(ismember(t,u))~=v))
end

function checkSlope(h,x,a,b,m,style,tol)
    if nargin<7
        tol = 1e-12;
    end
    assert(isequal(h.XData,x) && all(abs(h.YData-(b+m*(x-a)))<tol))
    assert(strcmp(h.LineStyle,style) && strcmp(h.Marker,'none'))
end

function checkZoom(ax)
    [~,order] = sort(arrayfun(@(a) a.Position(1),ax));
    samples = {[-0.5 -0.25 -0.125 0.125 0.25 0.5],[-0.01 -0.005 0.005 0.01]};
    for k = 1:2
        chart = ax(order(k));
        h = flipud(findall(chart,'Type','line'));
        q = samples{k};
        x = linspace(q(1),q(end),1001);
        assert(numel(h)==2 && isequal(chart.XLim,1.2*q([1 end])))
        checkLine(h(1),x,sin(8*pi*x),'-','none')
        checkLine(h(2),q,sin(8*pi*q),'none','o')
        assert(isequal(h(2).Color,h(2).MarkerFaceColor))
        m = h(2).YData./q;
        if k==1
            assert(isequal(chart.XTick,sort([q 0])))
            for j = [3 4]
                value = strrep(num2str(q(j)),'-','−');
                label = findall(chart,'Type','text','String',value);
                assert(isscalar(label) && label.Position(1)==q(j))
            end
            assert(max(abs(m))<1e-13 && max(h(1).YData)>0.99 && min(h(1).YData)<-0.99)
        else
            assert(all(m>24.8 & m<8*pi) && m(2)>m(1) && m(3)>m(4))
        end
    end
end

function checkLegend(ax,h,strings)
    assert(isequal(string(ax.Legend.String(:).'),strings))
    assert(isequal(string({h.DisplayName}),strings))
end

function checkLine(h,x,y,style,marker)
    assert(isequal(h.XData,x) && isequal(size(h.YData),size(y)))
    assert(all(abs(h.YData-y)<1e-12))
    assert(strcmp(h.LineStyle,style) && strcmp(h.Marker,marker))
end

function checkOutput(out,n)
    expected = {
        '2 5 3 5 4'
        '2.207277 -0.864665 -0.735759'
        '1 8 3 4 -2.0'
        '19.6 44.1 24.5 19.6'
        '2 61 6 23 -9.5'
        '-1.414214 -1.231839 -1.570796'
        '1 -2 5 20 5.5'
        '4.89859e-16 9.7971744e-16 0.24869 25.066647'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
