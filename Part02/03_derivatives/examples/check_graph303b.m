function logText = check_graph303b(folder)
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
    source = fileread(fullfile(here,'graph303b.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==8)
    logText = sprintf('第二篇 3.3　振动、几何与三角极限\nMATLAB R%s，graph303b.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,7);
    for n = 1:7
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:7,''),strjoin(outputs,newline)))
    fprintf('GRAPH303B_OK sections=7\n')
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
            if ismember(n,[1 5 6])
                assert(strcmp(ax(j).Visible,'off') && isequal(ax(j).DataAspectRatio,[1 1 1]))
                continue
            end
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
            file = fullfile(folder,sprintf('graph303b_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'x = 0 at equilibrium; positive to the right'
        't = 0 v = 4 a = 3'
        'min on grid: angle = 0.644026 P = 9.6000013'
        'nearest |x| = 0.005 at x = 30: 2.9950025'
        'PQ = 8 cm RM = 6.92820 cm'
        'radius = 6 cm angle = 1.570796 rad'
        'at x = 1e-6: -1.06066017 at x = -1e-6: 1.06066017'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    assert(numel(ax)==1+ismember(n,[2 4]))
    [~,order] = sort(arrayfun(@(a) a.Position(1),ax));
    ax = ax(order);
    p = flipud(findobj(ax(1),'Type','line'));
    if numel(ax)==2
        q = flipud(findobj(ax(2),'Type','line'));
    end
    switch n
        case 1
            a = findobj(ax,'Type','quiver');
            assert(a.UData>0 && a.VData==0 && p(3).XData(1)==0)
            assert(p(2).XData(end)==1 && p(2).XData(1)==-9)
        case 2
            t = p.XData;
            assert(isequal(t,q.XData) && abs(t(end)-2*pi)<1e-12)
            assert(max(abs(p.YData-5*cos(t-atan(3/4))))<1e-12)
            assert(max(abs(q.YData+5*sin(t-atan(3/4))))<1e-12)
        case 3
            t = p(1).XData;
            assert(max(abs(p(1).YData-9.6./cos(t-atan(0.75))))<1e-12)
            assert(p(3).XData==atan(0.75) && p(3).YData==9.6)
            assert(min(p(1).YData)>p(3).YData && all(t~=p(3).XData))
        case 4
            assert(all(p(1).XData<0) && all(p(2).XData>0))
            assert(isequal(p(1).YData,p(2).YData))
            assert(all(abs(p(2).YData)<=p(2).XData))
            assert(all(p(3).YData==-p(4).YData))
            assert(p(5).XData==0 && p(5).YData==0 && all(p(5).MarkerFaceColor==1))
            assert(max(q(1).YData)<3 && all(q(2).YData==3))
        case 5
            shapes = findobj(ax,'Type','patch');
            assert(numel(shapes)==2)
            for s = reshape(shapes,1,[])
                assert(max(abs(s.XData))>3.99)
                if numel(s.XData)==3
                    assert(max(abs(hypot(s.XData(1:2),s.YData(1:2))-8))<1e-12)
                else
                    assert(max(abs(hypot(s.XData,s.YData-4*sqrt(3))-4))<1e-12)
                end
            end
        case 6
            assert(max(abs(hypot(p(2).XData,p(2).YData)-6))<1e-12)
            assert(max(abs(p(2).XData([1 end])-p(3).XData))<1e-12)
            assert(max(abs(p(2).YData([1 end])-p(3).YData))<1e-12)
        case 7
            assert(contains(ax.Title.String,'不跨 x = 0 连线'))
            assert(strcmp(p(3).LineStyle,'none') && isequal(p(3).XData,[0 0]))
            assert(all(p(1).XData<0) && all(p(2).XData>0))
            assert(isequal(p(1).YData,-p(2).YData))
            assert(all(p(3).XData==0) && all(p(3).MarkerFaceColor==1))
            assert(abs(p(3).YData(1)-3*sqrt(2)/4)<1e-12)
            assert(isscalar(findobj(fig,'Type','legend')))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
