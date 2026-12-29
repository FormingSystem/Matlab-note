function logText = check_graph2ex(folder)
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
    restore = limits902_path(); %#ok<NASGU>
    here = fileparts(mfilename('fullpath'));
    source = fileread(fullfile(here,'graph2ex.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==9)
    logText = sprintf('第二篇第 2 章附加题　极限与导数\nMATLAB R%s，graph2ex.m 分节实测\n', ...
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
    fprintf('GRAPH2EX_OK sections=8\n')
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
        if ismember(n,[2 3 5])
            if n~=3
                assert(numel(findobj(ax,'Tag','axisLetter'))==2)
            end
            cells = findobj(ax,'Type','patch','-not','Tag','xArrow','-not','Tag','yArrow');
            assert(numel(cells)==4+5*(n==5))
            for cellObj = reshape(cells,1,[])
                a = cellObj.XData(:);
                b = cellObj.YData(:);
                m = min(a);
                k = min(b);
                assert(isequal(a-m,[0;1;1;0]) && isequal(b-k,[0;0;1;1]))
                assert((n==2 && m^2+k^2==2) || (n==3 && m^2-k^2==5) || (n==5 && m+k==0))
            end
        elseif n==7
            trajectory = data(arrayfun(@(line) numel(line.XData)==601,data));
            x = trajectory.XData;
            y = trajectory.YData;
            assert(x(1)==2/3 && x(end)==2 && all(y>=0))
            assert(max(abs(y.^2-3*x.^2-4*x+4))<1e-12)
        end
        if ~isempty(folder)
            file = fullfile(folder,sprintf('graph2ex_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        '0.5 0.5 0.5'
        '-1 1 1 -0.5 1.5 1 0 1 0'
        '3 -2 1 3.5 -1.5 1 4 -1.5 0'
        '-1 -1 1 1 1 1 1 2 0'
        '-1 1 1 0 1 0 0 0 1'
        '0 4 4 2 2 0 4 0 -4'
        '0.94814 1.57779'
        '106 105 0'
    };
    assert(strcmp(regexprep(out,'\s+',' '),expected{n}))
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
