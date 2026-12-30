function logText = check_graph304(folder)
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
    source = fileread(fullfile(here,'graph304.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==6)
    logText = sprintf('第二篇 3.4　链式法则\nMATLAB R%s，graph304.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,5);
    for n = 1:5
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        assert(~isempty(outputs{n}))
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:5,''),strjoin(outputs,newline)))
    fprintf('GRAPH304_OK sections=5\n')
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
            file = fullfile(folder,sprintf('graph304_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function verifyPanels(ax,n)
    assert(isscalar(ax))
    p = flipud(findobj(ax,'Type','line'));
    x = p(1).XData;
    y = p(1).YData;
    switch n
        case 1
            assert(all(y==6*cos(3*x)) && abs(y(201))<1e-13)
            assert(abs(p(4).XData-x(201))<1e-12 && p(4).YData==0)
            assert(all(abs(diff(p(2).YData)./diff(p(2).XData)+18)<1e-13))
            assert(all(abs(diff(p(3).YData)./diff(p(3).XData)+6)<1e-13))
        case 2
            assert(all(y==2*x.*cos(x.^2)) && all(p(2).YData==sin(2*x)))
            z = p(3).XData;
            assert(p(3).YData==0 && abs(2*z*cos(z^2))<1e-13 && sin(2*z)>0.5)
        case 3
            z = p(3).XData(1);
            assert(all(abs(y-((2*x+1).*(1-x.^2)).^2)<1e-13))
            assert(all(abs(p(2).YData-4*(2*x+1).*(1-x.^2).*(1-x-3*x.^2))<1e-12))
            assert(z>0 && abs(1-z-3*z^2)<1e-14 && p(3).YData(1)==0)
            assert(abs(p(3).YData(2)-((2*z+1)*(1-z^2))^2)<1e-13)
            assert(max(y)<=p(3).YData(2)+1e-14)
        case 4
            assert(all(abs(y-5*exp(-log(2)*x/4))<1e-13))
            assert(isequal(p(2).XData,[0 4]) && isequal(p(2).YData,[5 2.5]))
            assert(all(abs(diff(p(3).YData)./diff(p(3).XData)+2.5*log(2)/4)<1e-14))
            assert(p(3).XData(2)==4 && p(3).YData(2)==2.5)
        case 5
            assert(all(y==abs(x)) && all(abs(p(2).YData-x.^2)<1e-14))
            assert(abs(x(201)+0.6)<1e-13 && p(3).XData==0 && p(3).YData==0)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
