function logText = check_graph307(folder)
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
    source = fileread(fullfile(here,'graph307.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==10)
    logText = sprintf('第二篇第 3 章　3.7 自然科学和社会科学中的变化率\nMATLAB R%s，graph307.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,9);
    for n = 1:9
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        assert(~isempty(outputs{n}))
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:9,''),strjoin(outputs,newline)))
    fprintf('GRAPH307_OK sections=9\n')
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
        verifyPanels(fig,n)
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph307_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function verifyPanels(fig,n)
    ax = findall(fig,'Type','axes');
    xNames = 'tttttrktt';
    yNames = {'s','s','v','a','N','v','ΔC','T','U'};
    assert(isscalar(ax) && strcmp(ax.YLabel.String,yNames{n}))
    assert(strcmp(ax.XLabel.String,xNames(n)))
    assert(strcmp(ax.XAxisLocation,'origin') && strcmp(ax.YAxisLocation,'origin'))
    assert(isscalar(findall(ax,'Tag','xArrow')) && isscalar(findall(ax,'Tag','yArrow')))
    lg = findall(fig,'Type','legend');
    ln = flipud(findobj(ax,'Type','line'));
    count = [3 2 2 2 2 3 2 3 3];
    assert(numel(ln)==count(n))
    if ismember(n,2:4)
        assert(isempty(lg))
    else
        assert(isscalar(lg) && numel(lg.String)==count(n))
    end
    x = ln(1).XData; a = ln(1).YData; b = ln(2).YData;
    assert(all(diff(x)>0) && all(isfinite(a)))
    switch n
        case 1
            assert(isequal(b,[1 15]) && a(x==3)==15)
            assert(abs(diff(ln(3).YData([1 end]))/2-11)<1e-12)
        case 2
            assert(isequal(b,[20 16]) && abs(sum(abs(diff(a)))-44)<1e-11)
        case 3
            assert(isequal(b,[0 -3 0]) && isequal(x(a==0),[2 4]))
        case 4
            assert(b==0 && x(a==0)==3 && all(diff(a)>0))
        case 5
            assert(isequal(b,[20 29 47 66 103]) && a(x==3)==67.5)
        case 6
            assert(a(x==1)==6 && a(end)==0 && ln(3).YData==6)
            assert(abs(diff(b)/diff(ln(2).XData)+4)<1e-13)
        case 7
            assert(max(abs(a-b-0.02*x.^2))<1e-12 && strcmp(ln(1).LineStyle,'none'))
        case 8
            assert(abs(a(x==3)-28.25)<1e-10 && ln(3).YData==28.4)
            assert(~ismember(3,ln(2).XData) && isequal(b,[19.8 25.4 32 40.6 52.2]))
        case 9
            assert(all(b==9) && ln(3).XData==1 && max(a)==9 && a(end)==5)
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
