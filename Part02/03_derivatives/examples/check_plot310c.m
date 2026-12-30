function logText = check_plot310c(folder)
% 逐节和整份运行，复查坐标、曲线、标记和回显。指定新目录时导出各图。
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
    source = fileread(fullfile(here,'plot310c.m'),'Encoding','UTF-8');
    source = strrep(source,sprintf('\r\n'),newline);
    parts = regexp(source,'(?m)^%% ','split');
    assert(isempty(parts{1}) && numel(parts)==3)
    logText = sprintf('第二篇 3.10　线性近似与微分　练习 U50～U51 绘图\nMATLAB R%s，plot310c.m 分节实测\n', ...
        version('-release'));
    outputs = cell(1,2);
    for n = 1:2
        lines = splitlines(strtrim(parts{n+1}));
        assert(startsWith(lines{1},sprintf('【%02d】',n)))
        outputs{n} = replay(strjoin(lines(2:end),newline),n,folder);
        checkOutput(outputs{n},n)
        logText = [logText newline lines{1} newline outputs{n} newline]; %#ok<AGROW>
    end
    assert(strcmp(replay(source,1:2,''),strjoin(outputs,newline)))
    fprintf('PLOT310C_OK sections=2\n')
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
            file = fullfile(folder,sprintf('plot310c_%02d.png',n));
            print(fig,file,'-dpng','-r120')
            info = imfinfo(file);
            assert(info.Width==1920 && info.Height==1080)
        end
    end
end

function checkOutput(out,n)
    expected = {
        'U50 left = -13.985710 deg right = 13.985710 deg'
        'U51 end values = 4 2'
    };
    assert(strcmp(regexprep(strtrim(out),'\s+',' '),expected{n}))
end

function verifyPanels(fig,ax,n)
    assert(isscalar(ax) && isempty(findall(fig,'Type','legend')))
    p = flipud(findobj(ax,'Type','line'));
    x = p(1).XData;
    y = p(1).YData;
    assert(numel(findall(ax,'Tag','origin'))==1)
    if n==1
        assert(isequal(x([1 end]),[-30 30]) && numel(p)==4)
        mask = x~=0;
        assert(nnz(~mask)==1 && isequal(isnan(y),~mask))
        t = x(mask)*pi/180;
        ref = 100*abs((t-sin(t))./sin(t));
        assert(max(abs(y(mask)-ref))<1e-11 && all(diff(y(x>0))>0))
        assert(isequal(p(2).YData,[1 1]) && isequal(p(2).XData,[-30 30]))
        edge = p(3).XData;
        assert(max(abs(edge-[-1 1]*13.985710456337))<1e-9 && isequal(p(3).YData,[1 1]))
        assert(p(4).XData==0 && p(4).YData==0 && isequal(p(4).MarkerFaceColor,[1 1 1]))
    else
        assert(isequal(x([1 end]),[1 3]) && numel(p)==2)
        assert(all(diff(y)<0) && all(abs(y+x-5)<1e-12))
        assert(isequal(p(2).XData,[1 2 3]) && isequal(p(2).YData,[4 3 2]))
    end
end

function finish(entry,previous)
    set(groot,'DefaultFigureVisible',previous)
    delete(setdiff(findall(groot,'Type','figure'),entry))
end
