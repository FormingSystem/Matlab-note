function logText = check_graph303(folder)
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
    source = fileread(fullfile(here,'graph303.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==7)
    logText = sprintf('第二篇 3.3　三角函数的导数\nMATLAB R%s，graph303.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,6);
    for n = 1:6
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:6,''),strjoin(outputs,newline)))
    fprintf('GRAPH303_OK sections=6\n')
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
            assert(n==1 || ~isempty(data))
            for p = reshape(data,1,[])
                assert(isreal(p.XData) && isreal(p.YData) && numel(p.XData)==numel(p.YData))
                assert(any(isfinite(p.XData) & isfinite(p.YData)))
            end
            assert(~isempty(ax(j).XLabel.String) && ~isempty(ax(j).YLabel.String))
        end
        verifyPanels(ax,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph303_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'slopes -1 0 1 0 -1'
        'at pi: value 0.0000 slope -3.1416'
        'tangent levels 0.70711 -0.70711'
        'first crossing 1.5708 s, velocity -6.0 mm/s'
        'twice area 0.70711 0.78540 1.00000'
        'tangent levels -0.44721 0.44721'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}),out)
end

function verifyPanels(ax,n)
    assert(isscalar(ax))
    p = flipud(findobj(ax,'Type','line'));
    x = p(1).XData;
    y = p(1).YData;
    switch n
        case 1
            assert(numel(p)==8 && isequal(sin(x),y) && isequal(cos(x),p(2).YData))
            for j = 1:5
                m = diff(p(j+2).YData)/diff(p(j+2).XData);
                assert(abs(m-cos(p(8).XData(j)))<1e-12)
            end
        case 2
            assert(max(abs(y-x.*sin(x)))<1e-12)
            assert(max(abs(p(2).YData-sin(x)-x.*cos(x)))<1e-12)
            assert(abs(p(2).YData(end)+pi)<1e-12)
        case {3,6}
            if n==3
                a = 1; b = -1; poles = [-3 1]*pi/4;
            else
                a = 2; b = 1; poles = -atan(2)+[0 1]*pi;
            end
            edges = sort([-pi poles -pi/2 pi/2 pi]);
            guides = findall(ax,'Type','constantline');
            assert(numel(p)==8 && isequal(sort([guides.Value]),poles))
            for j=1:5
                u = p(j).XData;
                assert(min(u)>=edges(j) && max(u)<=edges(j+1))
                assert(min(abs(cos(u)))>1e-6)
                assert(norm(p(j).YData.*(a*cos(u)+b*sin(u))-1,inf)<1e-12)
            end
            assert(isequal(p(6).XData,[-1 1]*pi/2))
            assert(isequal(p(6).YData,[-1 1]/b) && isequal(p(6).MarkerFaceColor,[1 1 1]))
            for j=7:8
                u = p(j).XData(2);
                assert(abs(a*sin(u)-b*cos(u))<1e-12)
                assert(norm(p(j).YData-sec(u)/(a+b*tan(u)),inf)<1e-12)
            end
        case 4
            assert(norm(p(2).YData.^2+y.^2-36,inf)<1e-12)
            assert(isequal(p(3).YData,-y))
            assert(isequal(p(4).XData,[pi/2 3*pi/2]) && isequal(p(4).YData,[-6 6]))
        case 5
            assert(norm(p(2).XData.^2+p(2).YData.^2-1,inf)<1e-12)
            assert(isequal(ax.DataAspectRatio,[1 1 1]) && abs(y(3)-1)<1e-12)
            assert(isequal(p(2).XData(end),p(3).XData(1)))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
