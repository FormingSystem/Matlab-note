function logText = check_graph305(folder)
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
    source = fileread(fullfile(here,'graph305.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==8)
    logText = sprintf('第二篇 3.5　隐函数求导法\nMATLAB R%s，graph305.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,7);
    for n = 1:7
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        assert(~isempty(outputs{n}))
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:7,''),strjoin(outputs,newline)))
    fprintf('GRAPH305_OK sections=7\n')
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
            file = fullfile(folder,sprintf('graph305_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function verifyPanels(ax,n)
    assert(isscalar(ax) && isequal(ax.DataAspectRatio,[1 1 1]))
    p = flipud(findobj(ax,'Type','line'));
    lg = findobj(ancestor(ax,'figure'),'Type','legend');
    assert(isscalar(lg) && numel(lg.String)==4-(n==7))
    if n>=3
        c = findobj(ax,'Type','contour');
        assert(isscalar(c) && all(c.LevelList==0))
        Z = c.ZData;
        assert(min(Z,[],'all')<0 && max(Z,[],'all')>0)
        assert(~isempty(c.ContourMatrix))
    end
    switch n
        case 1
            assert(norm(p(1).YData+p(2).YData,Inf)<1e-12)
            assert(isequal(p(4).YData,[4 -4]) && abs(p(1).XData(961)-3)<1e-12)
        case 2
            assert(max(abs(p(1).XData.^2+p(1).YData.^2-25))<1e-11)
            for j = 2:3
                assert(all(abs(3*p(j).XData+(-1)^j*4*p(j).YData-25)<1e-11))
            end
        case 3
            a = p(2).XData; b = p(2).YData;
            assert(abs(a^3+b^3-9*a*b)<1e-10 && abs(a^2-3*b)<1e-12)
            assert(all(p(1).YData==b) && p(3).XData==0 && p(3).YData==0)
        case 4
            assert(abs(diff(p(1).YData)/diff(p(1).XData)-(pi^2/16-1)/2)<1e-12)
            assert(abs(diff(p(2).YData)/diff(p(2).XData)+0.5)<1e-12)
        case 5
            assert(max(abs(p(1).XData+4*p(1).YData-5))<1e-12)
            assert(max(abs(p(2).YData-4*p(2).XData+3))<1e-12)
        case 6
            assert(abs(min(Z,[],'all')+0.04)<1e-11)
            assert(all((p(2).XData-0.5).^2+(p(2).YData-0.5).^2==0.5))
        case 7
            assert(isequal(p(1).XData,p(2).XData) && isequal(p(1).YData,-p(2).YData))
            assert(all(abs(p(1).XData.^4+p(1).YData.^4-17)<1e-11))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
