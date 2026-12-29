function logText = check_graph1rev(folder)
% 逐节和整份运行，复查坐标、曲线、标记、图例和回显。指定新目录时导出五张图。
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
    source = fileread(fullfile(here,'graph1rev.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==6)
    logText = sprintf('第二篇 第 1 章复习　函数与模型\nMATLAB R%s，graph1rev.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,5);
    for n = 1:5
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:5,''),strjoin(outputs,newline)))
    fprintf('GRAPH1REV_OK sections=5\n')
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
        counts = [4 1 1 2 1];
        assert(numel(panels)==counts(n))
        assert(numel(findall(fig,'Type','legend'))==(n>=3))
        % 从上到下、从左到右查 A～D。带局部放大图时按横向位置区分。
        xy = vertcat(panels.Position);
        if n==1
            [~,index] = sortrows(xy,[-2 1]);
        else
            [~,index] = sort(xy(:,1));
        end
        for j = 1:numel(panels)
            ax = panels(index(j));
            if n~=4 || j==1
                checkAxes(ax,n)
            end
            checkPanel(ax,n,j)
        end
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph1rev_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkAxes(ax,n)
    assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    assert(strcmp(ax.XDir,'normal') && strcmp(ax.YDir,'normal'))
    xNames = ["x" "x" "x" "t (s)" "t (s)"];
    yNames = ["y" "f(x)" "y" "电压 (V)" "电压 (V)"];
    assert(strcmp(ax.XLabel.String,xNames(n)) && strcmp(ax.YLabel.String,yNames(n)))
    assert(ax.XLabel.Rotation==0 && ax.YLabel.Rotation==0)
    arrowX = findall(ax,'Tag','xArrow');
    arrowY = findall(ax,'Tag','yArrow');
    assert(isscalar(arrowX) && isscalar(arrowY) && isscalar(findall(ax,'Tag','origin')))
    assert(arrowX.XData(end)>ax.XLim(2) && arrowX.YData(end)==0)
    assert(arrowY.YData(end)>ax.YLim(2) && arrowY.XData(end)==0)
end

function checkPanel(ax,n,j)
    h = flipud(findall(ax,'Type','line'));
    x = [-3 -1 1 3];
    y = [1 3 -1 1];
    switch n
        case 1
            names = ["A" "B" "C" "D"];
            assert(isscalar(h) && strcmp(ax.Title.String,names(j)))
            u = -2:0.005:2;
            if j==4
                assert(isnan(h.YData(u==0)) && all(isfinite(h.YData(u~=0))))
                assert(all(abs(h.YData(u~=0).*u(u~=0)-1)<1e-12))
                assert(isequal(h.XData,u))
            else
                formulas = [exp(log(2)*u); u.*u; u+u+1];
                checkLine(h,u,formulas(j,:),'-','none')
            end
        case 2
            assert(isscalar(h) && ismember(2,ax.YTick))
            checkLine(h,x,y,'-','o')
            assert(isnumeric(h.MarkerFaceColor))
        case 3
            assert(numel(h)==2)
            checkLine(h(1),x,y,'--','o')
            checkLine(h(2),[-2 0 2 4],[1 -1 3 1],'-','square')
            assert(all(arrayfun(@(p) isnumeric(p.MarkerFaceColor),h)))
            assert(isequal(h(2).XData-1,h(1).XData))
            assert(isequal(h(2).YData+h(1).YData,2*ones(size(x))))
            checkLegend(ax,["原折线 f(x)" "变换后 g(x)"])
        case 4
            t = 0:0.01:4;
            v = 3+8*exp(-log(2)*t/2);
            if j==1
                assert(numel(h)==4)
                checkLine(h(1),t,11-2*t,'--','none')
                checkLine(h(2),t,v,'-','none')
                checkLine(h(3),[0 2],[11 7],'none','o')
                checkLine(h(4),4,5.2,'none','diamond')
                checkLegend(ax,["直线" "指数" "拟合点" "留出读数"])
            else
                assert(numel(h)==2)
                checkLine(h(1),t,v,'-','none')
                checkLine(h(2),4,5.2,'none','diamond')
                assert(ax.XLim(1)<4 && ax.XLim(2)>4 && ax.YLim(1)<5 && ax.YLim(2)>5.2)
            end
        case 5
            assert(numel(h)==5)
            t = 0:0.01:5;
            v = 12./(1+exp(log(2)*(2-t)));
            checkLine(h(1),t,v,'-','none')
            checkLine(h(2),[0 5],[8 8],'--','none')
            checkLine(h(3),[0 5],[12 12],':','none')
            checkLine(h(4),t(1:50:end),v(1:50:end),'none','o')
            checkLine(h(5),3.5,12/(1+sqrt(2)/4),'none','square')
            assert(all(diff(v)>0) && v(end)<12)
            assert(h(4).YData(7)==8 && find(h(4).YData>8,1)==8)
            checkLegend(ax,["连续模型" "采样" "门限" "上界" "首超采样"])
    end
end

function checkLegend(ax,strings)
    assert(isequal(string(ax.Legend.String(:).'),strings))
end

function checkLine(h,x,y,style,marker)
    assert(isequal(h.XData,x) && isequal(size(h.YData),size(y)))
    assert(all(abs(h.YData-y)<1e-12))
    assert(strcmp(h.LineStyle,style) && strcmp(h.Marker,marker))
end

function checkOutput(out,n)
    switch n
        case 1
            expected = [-2 0.25 4 -3 -0.5;-1 0.5 1 -1 -1;1 2 1 3 1;2 4 4 5 0.5];
        case 2
            expected = [-3 1;-1 3;1 -1;3 1];
        case 3
            expected = [-3 1 -2 1;-1 3 0 -1;1 -1 2 3;3 1 4 1];
        case 4
            expected = [0 11 11 11;2 7 7 7;4 3 5 5.2];
        case 5
            expected = [7 3 8 0;8 3.5 12/(1+sqrt(2)/4) 1];
    end
    rows = splitlines(out);
    assert(numel(rows)==size(expected,1))
    for i = 1:numel(rows)
        values = sscanf(rows{i},'%f');
        assert(numel(values)==size(expected,2) && all(abs(values-expected(i,:).')<=5e-7))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
