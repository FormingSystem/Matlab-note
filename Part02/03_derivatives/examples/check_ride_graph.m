function logText = check_ride_graph(folder)
% 逐节和整份运行，复查坐标、曲线、标记、图例和回显。指定新目录时导出各图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        folder (1,:) char = ''
    end
    if ~isempty(folder)
        assert(~isfile(folder) && ~isfolder(folder),'请指定尚未使用的目录。')
        [ok,msg,id] = mkdir(folder);
        assert(ok && isempty(id),'无法新建导出目录。%s',msg)
    end
    restore = derivatives301_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'ride_graph.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==4)
    logText = sprintf('第二篇 应用专题　设计过山车\nMATLAB R%s，ride_graph.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,3);
    for n = 1:3
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:3,''),strjoin(outputs,newline)))
    fprintf('RIDE_GRAPH_OK sections=3\n')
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
        assert(~isempty(ax))
        for j = 1:numel(ax)
            assert(strcmp(ax(j).XAxisLocation,'origin') && strcmp(ax(j).YAxisLocation,'origin'))
            assert(~isempty(findall(ax(j),'Tag','xArrow')) && ~isempty(findall(ax(j),'Tag','yArrow')))
            data = findobj(ax(j),'Type','line');
            assert(~isempty(data))
            for p = reshape(data,1,[])
                assert(isreal(p.XData) && isreal(p.YData) && numel(p.XData)==numel(p.YData))
                assert(any(isfinite(p.XData) & isfinite(p.YData)))
            end
            assert(~isempty(ax(j).XLabel.String) && ~isempty(ax(j).YLabel.String))
        end
        verifyPanels(fig,ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('ride_graph_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'P = (0, 0) Q = (30, -12)'
        'at 10 m: 4.0000 m at 10.5 m: 4.7667 m'
        'x = 0 m d2 = 0.00000 /m x = 3 m d2 = -0.08889 /m x = 27 m d2 = -0.08889 /m x = 30 m d2 = 0.00000 /m'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    assert(numel(ax)==1+(n==3))
    if n==3
        [~,id] = sort(arrayfun(@(a) a.Position(2),ax),'descend');
        old = flipud(findobj(ax(id(1)),'Type','line'));
        assert(numel(old)==2)
        assert(isequaln(old(1).XData,[-5 0 NaN 0 30 NaN 30 35]))
        assert(isequaln(old(1).YData,[0 0 NaN -0.08 -0.08 NaN 0 0]))
        assert(isequal(old(2).XData,[0 30 0 30]) && isequal(old(2).YData,[0 0 -0.08 -0.08]))
        assert(strcmp(old(2).Marker,'o') && isequal(old(2).MarkerFaceColor,[1 1 1]))
        fresh = flipud(findobj(ax(id(2)),'Type','line'));
        assert(numel(fresh)==2)
        assert(isequal(fresh(1).XData,[-5 0 3 27 30 35]))
        assert(isequal(fresh(1).YData,[0 0 -4/45 -4/45 0 0]))
        assert(isequal(fresh(2).XData,[0 3 27 30]) && isequal(fresh(2).YData,[0 -4/45 -4/45 0]))
        assert(isequal(fresh(2).MarkerFaceColor,fresh(1).Color))
        return
    end
    legendObj = findall(fig,'Type','legend');
    assert(isscalar(legendObj))
    p = flipud(findobj(ax,'Type','line'));
    if n==1
        assert(numel(legendObj.String)==3)
        curve = p(2);
    else
        assert(numel(legendObj.String)==5)
        curve = p(1);
    end
    x = curve.XData;
    assert(max(abs(x-(0:300)/10))<1e-12)
    assert(max(abs(curve.YData-(4-(x-10).^2/25)))<1e-12)
    if n==1
        assert(numel(p)==4)
        assert(isequal(p(1).XData,[-5 0]) && isequal(p(1).YData,[-4 0]))
        assert(isequal(p(3).XData,[30 35]) && isequal(p(3).YData,[-12 -20]))
        assert(isequal(p(4).XData,[0 30]) && isequal(p(4).YData,[0 -12]))
    else
        assert(numel(p)==5)
        assert(isequaln(p(5).XData,[-5 0 NaN 30 35]) && isequaln(p(5).YData,[-4 0 NaN -12 -20]))
        assert(isequal(p(1).Color,p(3).Color) && isequal(p(2).Color,p(4).Color))
        % 用顶点式与从右端倒推的三次式复验各点。
        z = 143/30-2/45*(x-10.5).^2;
        left = x<3;
        right = x>27;
        z(left) = 0.8*x(left)-2/405*x(left).^3;
        t = 30-x(right);
        z(right) = -12+1.6*t-2/405*t.^3;
        assert(isequal(p(2).XData,x) && max(abs(p(2).YData-z))<1e-11)
        assert(p(3).XData==10 && p(3).YData==max(p(1).YData))
        assert(p(4).XData==10.5 && abs(p(4).YData-143/30)<1e-12 && p(4).YData==max(p(2).YData))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
